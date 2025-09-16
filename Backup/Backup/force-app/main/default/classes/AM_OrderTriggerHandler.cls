public without sharing  class AM_OrderTriggerHandler {
    public List<Order> newOrders {get;set;}
    public Map<Id, Order> oldOrdersMap {get;set;}
    private static AM_TriggerRecursionHandler recursionHandler = new AM_TriggerRecursionHandler();

    public AM_OrderTriggerHandler(List<Order> newOrdersParam,
                                  Map<Id, Order> oldOrdersMapParam)   {
        this.newOrders = newOrdersParam;
        this.oldOrdersMap = oldOrdersMapParam;
    }
    public void afterInsert() {
        if (recursionHandler.getIsExecuting('afterInsert')) {
            return;
        }
        recursionHandler.setIsExecuting('afterInsert');
    }
    public void beforeUpdate() {
        if (recursionHandler.getIsExecuting('beforeUpdate')) {
            return;
        }
        recursionHandler.setIsExecuting('beforeUpdate');
        for(Order ord : newOrders) {
           if(String.isEmpty(ord.SAP_Order_Doc_Number__c)) {
                ord.SAP_Order_Doc_Number__c = String.valueOf(Integer.valueof((Math.random() * 100000)));
            }
            if(canMakeACallout(ord)) {
                ord.SAP_Order_Callout_Retry_Count__c = 0;
            }

            if(ord.SAP_Sale_Order_No__c != null && ((ord.Sales_Order_Status__c != 'Order Cancelled') && (ord.Sales_Order_Status__c != 'Stagnate')) && (ord.Total_Invoices_Balance__c == 0) &&(ord.Grand_Total__c != ord.Total_Invoices_Balance__c)){              
                ord.Sales_Order_Status__c = 'Open';
            }else if(ord.Total_Invoices_Balance__c  > 0 && ((ord.Sales_Order_Status__c == 'Open') && (ord.Sales_Order_Status__c != 'Order Cancelled') && (ord.Sales_Order_Status__c != 'Stagnate'))&&(ord.Grand_Total__c != ord.Total_Invoices_Balance__c)){
                    ord.Sales_Order_Status__c = 'On-Going';
            }else if(ord.Grand_Total__c > 0 && ord.Grand_Total__c == ord.Total_Invoices_Balance__c && ord.Sales_Order_Status__c != 'Order Cancelled'){
                ord.Sales_Order_Status__c = 'Completed';
            }
        }
    }
    public void afterUpdate() {
        if (recursionHandler.getIsExecuting('afterUpdate')) {
            return;
        }
        recursionHandler.setIsExecuting('afterUpdate');
        Set<Id> ordIds = new Set<Id>();
        Set<Id> accountIds = new Set<Id>();
        Set<Id> actIdsNotSentToSAP = new Set<Id>();
        for(Order ord : (new Map<Id, Order>(newOrders).Values())) {
            accountIds.add(ord.AccountId);
        }
        Map<Id, Account> actsMap = getAccountsMap(accountIds);
        List<Account> updatedAccounts = new List<Account>();
        Set<Id> ordersLostIds = new Set<Id>();
        for(Order ord : (new Map<Id, Order>(newOrders).Values())) {
            Account act = actsMap.get(ord.AccountId);
            Order oldOrder = oldOrdersMap.get(ord.Id);
            if(ord.Sales_Order_Status__c != oldOrder.Sales_Order_Status__c && ord.Sales_Order_Status__c == 'Order Cancelled') {
                ordersLostIds.add(ord.Id);
            }

            if(ord.Status != oldOrder.Status && ord.Status == 'Activated') {
                ordIds.add(ord.Id);
                if(act.SAP_Customer_Number__c == NULL) {
                    actIdsNotSentToSAP.add(act.Id);
                    updatedAccounts.add(act);
                }
            }
        }
        if(!ordersLostIds.isEmpty()) {
            Database.executeBatch(new AM_SAPOrderCancellationCalloutBatch(ordersLostIds));
        }
        if(!updatedAccounts.isEmpty()) {
            update updatedAccounts;
            Database.executeBatch(new AM_SAPCustomerCalloutBatch(actIdsNotSentToSAP, false, true, ordIds,null, true));
        } else if(!ordIds.isEmpty()){
             Database.executeBatch(new AM_SAPOrderCalloutBatch2(ordIds));
        }
    }

    private Boolean canMakeACallout(order ord) {
        Order oldOrder = oldOrdersMap.get(ord.Id);
        if(ord.Status == 'Activated') {
            return true;
        }
        return false;
    }

    public Map<Id, Account> getAccountsMap(Set<Id> actIds) {
        return new Map<Id,Account>([SELECT Id,
                                           SAP_Customer_Number__c
                                    FROM Account
                                    WHERE Id IN: actIds]);
    }
}