global class AM_CaseSurveyInvitationBatchScheduler1 implements Schedulable {
    global void execute(SchedulableContext SC) {
        AM_CaseSurveyInvitationBatch1 batch = new AM_CaseSurveyInvitationBatch1();
        Database.executeBatch(batch, 1); // The batch size can be adjusted as needed
    }
}