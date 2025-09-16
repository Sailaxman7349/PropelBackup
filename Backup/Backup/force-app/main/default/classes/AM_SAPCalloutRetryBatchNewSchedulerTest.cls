@IsTest
private class AM_SAPCalloutRetryBatchNewSchedulerTest {
    
    private static String CRON_EXP = '0 0 23 * * ?';
    
    @IsTest
    static void testScheduler() {
        Test.startTest();
        
        String jobId = System.schedule(
            'SAP Callout Retry Batch Test Job', 
            CRON_EXP, 
            new AM_SAPCalloutRetryBatchNewScheduler()
        );
        
        CronTrigger ct = [SELECT Id, CronExpression, NextFireTime 
                         FROM CronTrigger 
                         WHERE Id = :jobId];
        
        System.assertNotEquals(null, ct);
        System.assertEquals(CRON_EXP, ct.CronExpression);
        
        Test.stopTest();
    }
    
    @IsTest
    static void testSchedulerWithNoData() {
        Test.startTest();
        
        String jobId = System.schedule(
            'SAP Callout Retry Batch No Data Test',
            CRON_EXP,
            new AM_SAPCalloutRetryBatchNewScheduler()
        );
        
        Test.stopTest();
        
        List<AsyncApexJob> jobs = [SELECT Id, Status, NumberOfErrors
                                  FROM AsyncApexJob
                                  WHERE JobType = 'BatchApex'
                                  ORDER BY CreatedDate DESC
                                  LIMIT 1];
        
        System.assertEquals(1, jobs.size(), 'Batch job should have been created');
        System.assertEquals(0, jobs[0].NumberOfErrors, 'No errors should occur when processing empty data set');
    }
}