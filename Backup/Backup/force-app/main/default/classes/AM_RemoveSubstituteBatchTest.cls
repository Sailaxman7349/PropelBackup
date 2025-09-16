@isTest
public class AM_RemoveSubstituteBatchTest {


    @isTest
    static void testPositiveScenario() {

        User testSubsUser = new User(
            FirstName = 'Substitute',
            LastName = 'RM',
            Email = 'subs@example.com',
            Username = 'testsubs1234@propelservice.com',
            Alias = 'subsUser',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'SUBS123',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Regional Manager'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testSubsUser;
        
        User testRMUser = new User(
            FirstName = 'Regional',
            LastName = 'Manager',
            Email = 'rmregionalmanager@example.com',
            Username = 'rm1234@propelservice.com',
            Alias = 'rmUser',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'RM123',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Regional Manager'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testRMUser;


        Service_Territory_User_Mapping__c stum = new Service_Territory_User_Mapping__c(
            Regional_Manager__c = testRMUser.Id, 
            Substitute_RM__c = testSubsUser.Id 
        );
        insert stum;

        Leaves__c leave = new Leaves__c(
            Start_Date__c = Date.today(),
            End_Date__c = Date.today(),
            Service_Engineer__c = testRMUser.Id
        );
        insert leave;

        Test.startTest();

        AM_RemoveSubstituteBatch batch = new AM_RemoveSubstituteBatch();
        Database.executeBatch(batch, 200);
        
        Test.stopTest();

        stum = [SELECT Substitute_RM__c FROM Service_Territory_User_Mapping__c WHERE Id = :stum.Id];
        System.assertEquals(null, stum.Substitute_RM__c, 'The Substitute_RM__c field should be null.');
    }

    @isTest
    static void testNoLeavesRecords() {

        User testSubsUser = new User(
            FirstName = 'Substitute',
            LastName = 'RM',
            Email = 'subs@example.com',
            Username = 'testsubs1234@propelservice.com',
            Alias = 'subsUser',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'SUBS123',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Regional Manager'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testSubsUser;
        
        User testRMUser = new User(
            FirstName = 'Regional',
            LastName = 'Manager',
            Email = 'rmregionalmanager@example.com',
            Username = 'rm1234@propelservice.com',
            Alias = 'rmUser',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'RM123',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Regional Manager'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testRMUser;

        Service_Territory_User_Mapping__c stum = new Service_Territory_User_Mapping__c(
            Regional_Manager__c = testRMUser.Id, 
            Substitute_RM__c = testSubsUser.Id
        );
        insert stum;
        
        Test.startTest();

        AM_RemoveSubstituteBatch batch = new AM_RemoveSubstituteBatch();
        Database.executeBatch(batch, 200);
        
        Test.stopTest();

        stum = [SELECT Substitute_RM__c FROM Service_Territory_User_Mapping__c WHERE Id = :stum.Id];
        System.assertNotEquals(null, stum.Substitute_RM__c, 'The Substitute_RM__c field should not be null.');
    }

    @isTest
    static void testNoStumRecords() {
        
        User testRMUser = new User(
            FirstName = 'Regional',
            LastName = 'Manager',
            Email = 'rmregionalmanager@example.com',
            Username = 'rm1234@propelservice.com',
            Alias = 'rmUser',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'RM123',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Regional Manager'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testRMUser;
        
        Leaves__c leave = new Leaves__c(
            Start_Date__c = Date.today(),
            End_Date__c = Date.today(),
            Service_Engineer__c = testRMUser.Id
        );
        insert leave;

        Test.startTest();

        AM_RemoveSubstituteBatch batch = new AM_RemoveSubstituteBatch();
        Database.executeBatch(batch, 200);
        
        Test.stopTest();
    }

    @isTest
    static void testNoSubstituteRM() {
        
        User testRMUser = new User(
            FirstName = 'Regional',
            LastName = 'Manager',
            Email = 'rmregionalmanager@example.com',
            Username = 'rm1234@propelservice.com',
            Alias = 'rmUser',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'RM123',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Regional Manager'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testRMUser;

        Service_Territory_User_Mapping__c stum = new Service_Territory_User_Mapping__c(
            Regional_Manager__c = testRMUser.Id, 
            Substitute_RM__c = null  
        );
        insert stum;

        Leaves__c leave = new Leaves__c(
            Start_Date__c = Date.today(),
            End_Date__c = Date.today(),
            Service_Engineer__c = testRMUser.Id
        );
        insert leave;

        Test.startTest();

        AM_RemoveSubstituteBatch batch = new AM_RemoveSubstituteBatch();
        Database.executeBatch(batch, 200);
        
        Test.stopTest();

        stum = [SELECT Substitute_RM__c FROM Service_Territory_User_Mapping__c WHERE Id = :stum.Id];
        System.assertEquals(null, stum.Substitute_RM__c, 'The Substitute_RM__c field should still be null.');
    }
    
    @isTest
    static void testDailyLeaveBatchScheduler() {

        Test.startTest();
        String cronExpression = '0 55 23 * * ?'; 
        System.schedule('Remove Substitute Batch Job Test', cronExpression, new AM_RemoveSubstituteBatch());
        Test.stopTest();

        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE CronJobDetail.Name = 'Remove Substitute Batch Job Test' LIMIT 1];
        Assert.areEqual(cronExpression, ct.CronExpression, 'Cron Expression should match the scheduled job');
        Assert.areEqual(0, ct.TimesTriggered, 'The job should not have been triggered yet');
        Assert.areNotEqual(null, ct.NextFireTime, 'Next fire time should not be null');
    }
    
    
    @isTest
    static void testScheduleBatch() {

        List<CronTrigger> existingTriggers = [
            SELECT Id FROM CronTrigger 
            WHERE CronJobDetail.Name = 'Remove Substitute Batch Job'
        ];       

        for (CronTrigger ct : existingTriggers) {
            System.abortJob(ct.Id);
        }        

        Test.startTest();

        AM_RemoveSubstituteBatch.scheduleBatch();

        CronTrigger newTrigger = [SELECT Id, CronExpression, TimesTriggered, NextFireTime 
                                  FROM CronTrigger 
                                  WHERE CronJobDetail.Name = 'Remove Substitute Batch Job' 
                                  LIMIT 1];
        
        System.assertEquals('0 55 23 * * ?', newTrigger.CronExpression, 'Cron expression does not match');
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

        String jobId = System.schedule('Test Remove Substitute Batch Job', '0 55 23 * * ?', new AM_RemoveSubstituteBatch());

        Database.executeBatch(new AM_RemoveSubstituteBatch(), 200);
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'BatchApex' AND Status = 'Completed']);
    }
}