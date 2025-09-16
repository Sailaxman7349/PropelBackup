global class AM_SAPOrderCancellationCalloutBatch  implements Database.Batchable<sObject>,Database.Stateful, Database.AllowsCallouts {
    public List<Order> orderRecsToUpdate {get;set;}
    public List<AM_SAP_Callout_Log__c> logs { get;set; }
    public Map<Integer,SAP_Endpoint_End_URL__mdt> endPointMap {get;set;}
    public Map<String, String> configValuesMap {get;set;}
    public Set<Id> orderIds {get;set;}
    public AM_SAPOrderCancellationCalloutBatch(Set<Id> orderIdsParam) {
        this.orderIds = orderIdsParam;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([ SELECT Id,Product_Vertical__c,Sold_To_Party__c,Ship_To_Party__c,Customer_Segregation__c,Customer_Segment__c,Customer_Category__c,Plant_Category__c,Plant_Size__c,Billing_Date__c,Created_By__c,Validity_From__c,Validity_To__c,Payment_Terms__c,Inco_Location1__c,Customer_Reference_Date__c,SAP_Order_Callout_Incoterms__c,SAP_Sale_Order_No__c,(SELECT Id, Product2Id, IsDeleted, OrderId, PricebookEntryId, OriginalOrderItemId, QuoteLineItemId, AvailableQuantity, Quantity, CurrencyIsoCode, UnitPrice, ListPrice, TotalPrice, ServiceDate, EndDate, Description, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, OrderItemNumber, Item_Category__c, Discount__c, Overall_Total__c, Grand_Total__c, ForceUpdate__c FROM OrderItems) , OwnerId, ContractId, SAP_Order_Callout_Retry_Count__c,AccountId, Pricebook2Id, OriginalOrderId, EffectiveDate, EndDate, IsReductionOrder, Status, Description, CustomerAuthorizedById, CompanyAuthorizedById, Type, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, BillingLatitude, BillingLongitude, BillingGeocodeAccuracy, BillingAddress, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, ShippingCountry, ShippingLatitude, ShippingLongitude, ShippingGeocodeAccuracy, ShippingAddress, ActivatedDate, ActivatedById, StatusCode, CurrencyIsoCode, OrderNumber, TotalAmount, CreatedDate, CreatedById, IsDeleted, SystemModstamp,SAP_Order_Callout_Sales_Unit__c, SAP_Order_Callout_Partner_Function__c, SAP_Order_Callout_Order_Quantity__c, SAP_OrderCalloutFailed__c  FROM Order
            Where Id=:orderIds]);
    }

    private void loadConfigValuesMap() {
        configValuesMap = AM_SAPCustomerCalloutHelper.getConfigValuesMap('SAP Callout Order');
    }
    global void execute(Database.BatchableContext BC, List<Order> orderRecs) {
        try {
            orderRecsToUpdate = orderRecsToUpdate == NULL ? new List<Order>() : orderRecsToUpdate;
            logs = logs == NULL ? new List<AM_SAP_Callout_Log__c>() : logs;

            if(configValuesMap == NULL) {
                loadConfigValuesMap();
            }
            if(endPointMap == NULL) {
                loadEndPointMap();
            }
            for(Order orderRec : orderRecs) {
                processOrderLost(orderRec);
                orderRecsToUpdate.add(orderRec);
            }
        } catch(Exception e) {
            AM_SAP_Callout_Log__c log = new AM_SAP_Callout_Log__c();
            log.Callout_Time__c = System.now();
            log.Name = 'SAP Order Lost Callout Failed : '+System.now();
            log.Generic_Exception__c = e.getMessage() + '\n' +
                    e.getStackTraceString() + '\n' +
                    e.getMessage();
            log.Error_Message__c = e.getMessage();
            logs.add(log);
        }
    }

    public void processOrderLost(Order orderRec) {
        AM_SAP_Callout_Log__c log = new AM_SAP_Callout_Log__c();
        log.Name = 'SAP Order Lost Callout Failed : '+System.now();
        log.Callout_Time__c = System.now();
        log.Order__c = orderRec.Id;
        try {

            AM_SAPOrderCancellationCalloutHandler handler = new AM_SAPOrderCancellationCalloutHandler( logs,orderRec,endPointMap );
            handler.execute();

        }Catch(Exception e) {
            log.Generic_Exception__c = e.getMessage() + '\n' +
                    e.getStackTraceString() + '\n' +
                    e.getMessage();
            log.Error_Message__c = e.getMessage();
            logs.add(log);
        }
    }

    private void loadEndPointMap() {
        String environment = System.Label.SAP_Environment;
        endPointMap = AM_SAPCustomerCalloutHelper.getEndpointMap('OrderLost', environment);
    }

    global void finish(Database.BatchableContext BC) {
        if(orderRecsToUpdate!= NULL && !orderRecsToUpdate.isEmpty()) {
            update orderRecsToUpdate;
        }
        if(logs!= NULL && !logs.isEmpty()) {
            insert logs;
        }
    }
}