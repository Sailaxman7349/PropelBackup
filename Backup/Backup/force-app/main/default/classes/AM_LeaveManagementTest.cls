@isTest
public with sharing class AM_LeaveManagementTest {

    @TestSetup
    static void setupTestData() { 
        
        String uniqueSuffix = String.valueOf(DateTime.now().getTime());

        User testSubsUser = new User(
            FirstName = 'Substitute',
            LastName = 'RM',
            Email = 'subs@example.com',
            Username = 'testsubs1234'+uniqueSuffix +'@propelservice.com',
            Alias = 'subsUser',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'SUBS123'+uniqueSuffix,
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Regional Manager'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testSubsUser;
        
        User testRM = new User(
            FirstName = 'Regional',
            LastName = 'Manager',
            Email = 'propelrm@example.com',
            Username = 'propelrm'+uniqueSuffix+'@propelservice.com',
            Alias = 'rm',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'RM123'+uniqueSuffix,
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Regional Manager'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testRM;

        Service_Territory_User_Mapping__c stum1 = new Service_Territory_User_Mapping__c(
            Regional_Manager__c = testRM.Id,
            Substitute_RM__c = testSubsUser.Id
        );
        insert stum1;

        Leaves__c leave1 = new Leaves__c(
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(10),
            Service_Engineer__c = stum1.Regional_Manager__c
        );

        insert leave1;
        
        Account acc = new Account(
            Name = 'AM Leave Management',
            SAP_Customer_Number__c = '12345', 
            BillingCountry__c = 'India', 
            BillingState__c = 'Tamil Nadu', 
            Billing_City__c = 'Coimbatore'
        );
        insert acc;

        Case case1 = new Case(
            RecordTypeId = UtilDAR.getRecordTypeIdByName('Case','Complaint'),
            OwnerId = stum1.Regional_Manager__c,
            Status = 'Open',
            AccountId = acc.Id
        );
        Case case2 = new Case(
            RecordTypeId = UtilDAR.getRecordTypeIdByName('Case','Activity'),
            OwnerId = stum1.Regional_Manager__c,
            Status = 'New',
            AccountId = acc.Id
        );

        insert new List<Case>{ case1, case2 };

        Task task1 = new Task(
            OwnerId = stum1.Regional_Manager__c,
            Status = 'Not Started',
            Subject = 'Follow-up',
            WhatId = acc.Id
        );
        Task task2 = new Task(
            OwnerId = stum1.Regional_Manager__c,
            Status = 'In Progress',
            Subject = 'Call',
            WhatId = acc.Id
        );

        insert new List<Task>{ task1, task2 };
    }

    @IsTest
    static void testProcessLeaves() {

        User subsUser = [SELECT Id FROM User WHERE Email = 'subs@example.com' LIMIT 1];
        Test.startTest();
        AM_LeaveManagementController leaveController = new AM_LeaveManagementController();
        leaveController.processLeaves();
        Test.stopTest();
        
        Account acc = [SELECT Id,Name FROM Account WHERE Name = 'AM Leave Management' LIMIT 1]; 

        List<Case> updatedCases = [SELECT Id, OwnerId FROM Case WHERE AccountId = :acc.Id];
        List<Task> updatedTasks = [SELECT Id, OwnerId FROM Task WHERE WhatId = :acc.Id];

        for (Case caseRecord : updatedCases) {
            Assert.areEqual(subsUser.Id, caseRecord.OwnerId, 'Case Owner should be the Substitute User'); 
        }

        for (Task taskRecord : updatedTasks) {
            Assert.areEqual(subsUser.Id, taskRecord.OwnerId, 'Task Owner should be the Substitute User');
        }
    }
    
    @IsTest
    static void testSubstituteNotFound() {
        User testRM1  = new User(
            FirstName = 'Regional1',
            LastName = 'Manager',
            Email = 'propelrm1@example.com',
            Username = 'testRM11' + DateTime.now().getTime() + '@propelservice.com',
            Alias = 'rm1',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'RM123',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Regional Manager'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testRM1;
    
        Service_Territory_User_Mapping__c stum = new Service_Territory_User_Mapping__c(
            Regional_Manager__c = testRM1.Id
        );
        insert stum;
    
        Leaves__c leave1 = new Leaves__c(
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(5),
            Service_Engineer__c = testRM1.Id
        );
        insert leave1;
    
        Test.startTest();
        AM_LeaveManagementController leaveController = new AM_LeaveManagementController();
        leaveController.processLeaves();
        Test.stopTest();
    
        List<Case> cases = [SELECT Id, OwnerId FROM Case WHERE OwnerId = :testRM1.Id];
        List<Task> tasks = [SELECT Id, OwnerId FROM Task WHERE OwnerId = :testRM1.Id];
    
        System.assertEquals(0, cases.size(), 'No cases should be updated when Substitute RM is not found');
        System.assertEquals(0, tasks.size(), 'No tasks should be updated when Substitute RM is not found');
    }

    @isTest
    static void testDailyLeaveBatchProcessor() {

        User subsUser = [SELECT Id FROM User WHERE Email = 'subs@example.com' LIMIT 1];
        Test.startTest();
        AM_DailyLeaveBatchProcessor batchJob = new AM_DailyLeaveBatchProcessor();
        Database.executeBatch(batchJob,200);
        Test.stopTest();
        
        Account acc = [SELECT Id,Name FROM Account WHERE Name = 'AM Leave Management' LIMIT 1];

        List<Case> updatedCases = [SELECT Id, OwnerId FROM Case WHERE AccountId = :acc.Id];
        List<Task> updatedTasks = [SELECT Id, OwnerId FROM Task WHERE WhatId = :acc.Id];

        for (Case caseRecord : updatedCases) {
            Assert.areEqual(subsUser.Id, caseRecord.OwnerId, 'Case Owner should be the Substitute User'); 
        }

        for (Task taskRecord : updatedTasks) {
            Assert.areEqual(subsUser.Id, taskRecord.OwnerId, 'Task Owner should be the Substitute User'); 
        }
    }

    @isTest
    static void testDailyLeaveBatchScheduler() {

        Test.startTest();
        String cronExpression = '0 0 1 * * ?'; 
        System.schedule('Daily Leave Batch Processor Job Test', cronExpression, new AM_DailyLeaveBatchProcessor());
        Test.stopTest();

        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE CronJobDetail.Name = 'Daily Leave Batch Processor Job Test' LIMIT 1];
        Assert.areEqual(cronExpression, ct.CronExpression, 'Cron Expression should match the scheduled job');
        Assert.areEqual(0, ct.TimesTriggered, 'The job should not have been triggered yet');
        Assert.areNotEqual(null, ct.NextFireTime, 'Next fire time should not be null');
    }
    
    @isTest
    static void testScheduleBatch() {

        List<CronTrigger> existingTriggers = [
            SELECT Id FROM CronTrigger 
            WHERE CronJobDetail.Name = 'Daily Leave Batch Processor'
        ];       

        for (CronTrigger ct : existingTriggers) {
            System.abortJob(ct.Id);
        }        

        Test.startTest();

        AM_DailyLeaveBatchProcessor.scheduleBatch();

        CronTrigger newTrigger = [SELECT Id, CronExpression, TimesTriggered, NextFireTime 
                                  FROM CronTrigger 
                                  WHERE CronJobDetail.Name = 'Daily Leave Batch Processor' 
                                  LIMIT 1];
        
        System.assertEquals('0 0 1 * * ?', newTrigger.CronExpression, 'Cron expression does not match');
        System.assertEquals(0, newTrigger.TimesTriggered, 'Job should not have been triggered yet');
        System.assertNotEquals(null, newTrigger.NextFireTime, 'Next fire time should not be null');

        Test.stopTest();
    }
    
    @isTest
    static void testExecuteMethod() {
        List<Leaves__c> leaves = new List<Leaves__c>();
        for (Integer i = 0; i < 5; i++) {
            leaves.add(new Leaves__c(Start_Date__c = Date.today(), End_Date__c = Date.today()));
        }
        insert leaves;

        Test.startTest();

        String jobId = System.schedule('Test Daily Leave Batch Processor', '0 0 1 * * ?', new AM_DailyLeaveBatchProcessor());

        Database.executeBatch(new AM_DailyLeaveBatchProcessor(), 200);
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'BatchApex' AND Status = 'Completed']);
    }
}