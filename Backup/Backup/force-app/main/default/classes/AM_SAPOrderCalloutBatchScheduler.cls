global class AM_SAPOrderCalloutBatchScheduler {
    global void execute(SchedulableContext SC) {
        Set<Id> orderIds = getOrderIds();
        
        AM_SAPOrderCalloutBatch2 batchJob = new AM_SAPOrderCalloutBatch2(orderIds);
        
        Database.executeBatch(batchJob,50);
    }
    
    private Set<Id> getOrderIds() {
        Set<Id> orderIds = new Set<Id>();
        
        List<Order> orders = [SELECT Id FROM Order WHERE Is_Insert_Processed_For_SAP__c = false LIMIT 100];
        
        for (Order order : orders) {
            orderIds.add(order.Id);
        }
        
        return orderIds;
    }
}