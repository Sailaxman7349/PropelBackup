global class AM_DailyLeaveBatchProcessor implements Database.Batchable<SObject>, Database.Stateful, Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id FROM Leaves__c WHERE Start_Date__c = :Date.today()]);
    }

    global void execute(Database.BatchableContext bc, List<SObject> scope) {
        AM_LeaveManagementController leaveController = new AM_LeaveManagementController();
        leaveController.processLeaves();
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('Daily Leave Batch Processing completed.');
    }

    global void execute(SchedulableContext context) {
        AM_DailyLeaveBatchProcessor batchJob = new AM_DailyLeaveBatchProcessor();
        Database.executeBatch(batchJob, 200); 
    }

    public static void scheduleBatch() {
        // 1:00 am
        String cronExpression = '0 0 1 * * ?';
        System.schedule('Daily Leave Batch Processor', cronExpression, new AM_DailyLeaveBatchProcessor());
    }


}