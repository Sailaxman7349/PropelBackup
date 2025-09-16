@isTest
public class AM_PreventiveVisitTaskSchedularBatchTest {
    
    @isTest
    static void testBatchClass() {        
        Preventive_Visit_Plan_Configuration__c plan = new Preventive_Visit_Plan_Configuration__c(
            No_Of_Visits__c = '1',
            Visit_Frequency_In_Months__c = '2',
            PV_Plan_Status__c = 'Active',
            User_Type__c = 'OEM',
            Status_Of_Warranty__c = 'Warranty'
        );
        insert plan;
        
        Account acc = new Account(
            Name = 'Test Account'
        );
        insert acc;
        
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

        Plant__c plant = new Plant__c(
            Name = 'Plant123',
            LastPrevVisitEndDate__c = null,
            Customer__c = acc.Id,
            User_Type__c = 'OEM',
            Status_Of_Warranty__c = 'Warranty',
            Plant_State__c = 'Tamil Nadu',
            Plant_District__c = 'Dharmapuri',
            Regional_Manager__c = testRMUser.Id
        );
        insert plant;
        
        
        
        Service_Territory_User_Mapping__c userMapping = new Service_Territory_User_Mapping__c(
            State__c = 'Tamil Nadu',
            City__c = 'Dharmapuri',
            Regional_Manager__c = testRMUser.Id
        );
        insert userMapping;
        
        Test.startTest();
        
        AM_PreventiveVisitTaskSchedularBatch batch = new AM_PreventiveVisitTaskSchedularBatch();
        Database.executeBatch(batch);
        
        Test.stopTest();

        List<Task> tasks = [SELECT Id, Subject, OwnerId, WhatId, ActivityDate, Description FROM Task WHERE WhatId = :plant.Id];
        System.assertEquals(1, tasks.size(), 'Expected 2 tasks to be created');
        for (Task task : tasks) {
            System.assertEquals(AM_Constants.PREVENTIVE_TASK_SUBJECT, task.Subject, 'Task subject should be correct');
            System.assertEquals(testRMUser.Id, task.OwnerId, 'Task owner should be the regional manager');
            System.assertEquals(plant.Id, task.WhatId, 'Task WhatId should match the plant');
            System.assertEquals(AM_Constants.PREVENTIVE_TASK_DESCRIPTION, task.Description, 'Task description should be correct');
        }
        
        Plant__c updatedPlant = [SELECT LastPrevVisitEndDate__c FROM Plant__c WHERE Id = :plant.Id];
        Date expectedEndDate = Date.today().addMonths(2);
        System.assertEquals(expectedEndDate, updatedPlant.LastPrevVisitEndDate__c, 'Plant LastPrevVisitEndDate should be updated correctly');
    }
    
    @isTest
    static void testAssignSubstituteRM() {        
        Preventive_Visit_Plan_Configuration__c plan = new Preventive_Visit_Plan_Configuration__c(
            No_Of_Visits__c = '1',
            Visit_Frequency_In_Months__c = '2',
            PV_Plan_Status__c = 'Active',
            User_Type__c = 'OEM',
            Status_Of_Warranty__c = 'Warranty'
        );
        insert plan;
        
        Account acc = new Account(
            Name = 'Test Account'
        );
        insert acc;
        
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
        
        Leaves__c Leaves = new Leaves__c(
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(1),
            Service_Engineer__c = testRMUser.Id
        );
        insert Leaves;

        Plant__c plant = new Plant__c(
            Name = 'Plant123',
            LastPrevVisitEndDate__c = null,
            Customer__c = acc.Id,
            User_Type__c = 'OEM',
            Status_Of_Warranty__c = 'Warranty',
            Plant_State__c = 'Tamil Nadu',
            Plant_District__c = 'Dharmapuri',
            Regional_Manager__c = testRMUser.Id
        );
        insert plant;
        
        Service_Territory_User_Mapping__c userMapping = new Service_Territory_User_Mapping__c(
            State__c = 'Tamil Nadu',
            City__c = 'Dharmapuri',
            Regional_Manager__c = testRMUser.Id,
            Substitute_RM__c = testSubsUser.Id
        );
        insert userMapping;
        
        Test.startTest();
        
        AM_PreventiveVisitTaskSchedularBatch batch = new AM_PreventiveVisitTaskSchedularBatch();
        Database.executeBatch(batch);
        
        Test.stopTest();

        List<Task> tasks = [SELECT Id, Subject, OwnerId, WhatId, ActivityDate, Description FROM Task WHERE WhatId = :plant.Id];
        System.assertEquals(1, tasks.size(), 'Expected 2 tasks to be created');
        for (Task task : tasks) {
            System.assertEquals(AM_Constants.PREVENTIVE_TASK_SUBJECT, task.Subject, 'Task subject should be correct');
            System.assertEquals(testSubsUser.Id, task.OwnerId, 'Task owner should be the Substitute RM');
            System.assertEquals(plant.Id, task.WhatId, 'Task WhatId should match the plant');
            System.assertEquals(AM_Constants.PREVENTIVE_TASK_DESCRIPTION, task.Description, 'Task description should be correct');
        }
        
        Plant__c updatedPlant = [SELECT LastPrevVisitEndDate__c FROM Plant__c WHERE Id = :plant.Id];
        Date expectedEndDate = Date.today().addMonths(2);
        System.assertEquals(expectedEndDate, updatedPlant.LastPrevVisitEndDate__c, 'Plant LastPrevVisitEndDate should be updated correctly');
    }
}