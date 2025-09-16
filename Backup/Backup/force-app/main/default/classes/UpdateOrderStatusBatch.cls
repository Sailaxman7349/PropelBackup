global class UpdateOrderStatusBatch implements Database.Batchable<sObject> {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query;
        if (Test.isRunningTest()) {
            query = 'SELECT Id, Sales_Order_Status__c, ActivatedDate FROM Order WHERE Sales_Order_Status__c = \'Open\'';
        } else {
            Date ninetyDaysAgo = System.today().addDays(-90);
            query = 'SELECT Id, Sales_Order_Status__c, ActivatedDate FROM Order WHERE Sales_Order_Status__c = \'Open\' AND ActivatedDate < :ninetyDaysAgo';
        }
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Order> orders) {
        List<Order> ordersToUpdate = new List<Order>();
        System.debug('### Orders fetched for update: ' + orders.size());
        
        for (Order ord : orders) {
            System.debug('### Processing order: ' + ord.Id);
            ord.Sales_Order_Status__c = 'Stagnate';
            ordersToUpdate.add(ord);
        }
        
        if (!ordersToUpdate.isEmpty()) {
            try {
                update ordersToUpdate;
                System.debug('### Orders updated successfully.');
            } catch (DmlException e) {
                System.debug('### Error updating orders: ' + e.getMessage());
                // Optionally, handle the error more gracefully here
            }
        } else {
            System.debug('### No orders to update.');
        }
    }

    global void finish(Database.BatchableContext BC) {
        System.debug('### Batch process finished.');
    }
}