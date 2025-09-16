global class AM_SAPCalloutRetryBatchNewScheduler implements System.Schedulable {
    global void execute(SchedulableContext SC) {
        AM_SAPCalloutRetryBatchNew batch = new AM_SAPCalloutRetryBatchNew();
        Database.executeBatch(batch, 50); // The batch size can be adjusted as needed
    }
}