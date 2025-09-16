@IsTest
public class AM_CaseTriggerTest {
	@TestSetup
    static void setup() {
        
        Account testAccount = TestDataFactory.buildAccount('Test Account');
        insert testAccount;
        
    }
    
    @IsTest
    static void testAfterInsert() {
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
       Test.startTest(); 
       Case testCase = new Case(
           	Activity_Description__c = 'Campaign',
            Campaign_Start_Date__c = system.today(),
            Campaign_End_Date__c = system.today().addDays(2),
            AccountId = testAccount.Id,
            Subject = 'Test Case',
            Status = 'New'
            
        );
        insert testCase;
        Test.stopTest();
        
        Event createdEvent = [SELECT Id, StartDateTime, EndDateTime, Subject, OwnerId, Description, WhatId 
                              FROM Event 
                              WHERE WhatId = :testCase.Id LIMIT 1];
         System.assertNotEquals(null, createdEvent, 'Event should be created');
    }
}