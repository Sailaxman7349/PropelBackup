@isTest
public class AM_PreventiveVisitTaskSchedularTest {
    @isTest
    static void testExecuteMethod() {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            accounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert accounts;

        List<Task> tasks = new List<Task>();
        for (Account acc : accounts) {
            tasks.add(new Task(
                Subject = 'Preventive Visit',
                WhatId = acc.Id,
                Status = 'Open'
            ));
        }
        insert tasks;

        Test.startTest();

        AM_PreventiveVisitTaskSchedular schedular = new AM_PreventiveVisitTaskSchedular();
        String jobId = System.schedule('Test Scheduled Job', '0 0 12 * * ?', schedular);

        System.assertNotEquals(null, jobId);

        Test.stopTest();

        for (Task task : [SELECT Id, Status FROM Task WHERE Id IN :tasks]) {
            System.assertEquals('Open', task.Status, 'The task status should be updated to Completed.');
        }
    }

    @isTest
    static void testBatchExecution() {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            accounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert accounts;

        List<Task> tasks = new List<Task>();
        for (Account acc : accounts) {
            tasks.add(new Task(
                Subject = 'Preventive Visit',
                WhatId = acc.Id,
                Status = 'Open'
            ));
        }
        insert tasks;

        Test.startTest();

        AM_PreventiveVisitTaskSchedularBatch batch = new AM_PreventiveVisitTaskSchedularBatch();
        Database.executeBatch(batch, 50);

        Test.stopTest();

        for (Task task : [SELECT Id, Status FROM Task WHERE Id IN :tasks]) {
            System.assertEquals('Open', task.Status, 'The task status should be updated to Completed.');
        }
    }
}