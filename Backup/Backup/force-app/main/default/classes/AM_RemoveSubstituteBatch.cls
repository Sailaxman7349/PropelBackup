global class AM_RemoveSubstituteBatch implements Database.Batchable<SObject>, Database.Stateful, Schedulable {

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id FROM Leaves__c WHERE End_Date__c = :Date.today()]);
    }

    global void execute(Database.BatchableContext bc, List<SObject> scope) {
        AM_LeavesEndManagementController controller = new AM_LeavesEndManagementController();
        controller.removeSubstitutesForEndingLeaves();
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('End Leave Batch Processing completed.');
    }

    global void execute(SchedulableContext context) {
        AM_RemoveSubstituteBatch batchJob = new AM_RemoveSubstituteBatch();
        Database.executeBatch(batchJob, 200); 
    }

    public static void scheduleBatch() {
        // 11:55 pm
        String cronExpression = '0 55 23 * * ?';
        System.schedule('Remove Substitute Batch Job', cronExpression, new AM_RemoveSubstituteBatch());
    }
}