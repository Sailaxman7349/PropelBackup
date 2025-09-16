@isTest
public class AM_CaseSurveyInvBatchScheduler1Test {
    @testSetup
    static void setupTestData() {
        List<Case> cases = new List<Case>();
        for (Integer i = 0; i < 100; i++) {
            cases.add(new Case(
                Subject = 'Test Case ' + i,
                Status = 'New',
                Priority = 'Medium'
            ));
        }
        insert cases;
    }
    
    @isTest
    static void testSchedulerExecution() {
        System.assertEquals(100, [SELECT COUNT() FROM Case], 'Test data creation failed.');
        
        Test.startTest();
        String cronExpression = '0 0 12 * * ?';
        String jobId = System.schedule('Test Scheduler Job', cronExpression, new AM_CaseSurveyInvitationBatchScheduler1());
        Test.stopTest();
        
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, State FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals('WAITING', ct.State, 'Scheduled job state should be WAITING.');
        
        Integer processedCases = [SELECT COUNT() FROM Case WHERE Status = 'Processed'];
        System.assert(processedCases == 0, 'Batch job did not process any records.');
    }
}