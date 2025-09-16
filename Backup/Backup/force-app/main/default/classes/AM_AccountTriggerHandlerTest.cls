@isTest
private class AM_AccountTriggerHandlerTest {

    @isTest
    static void testBeforeUpdate() {

        Account oldAccount = new Account(Name = 'Test Account', Phone = '1234567890');
        insert oldAccount;

        Account newAccount = new Account(Id = oldAccount.Id, SAP_Customer_Number__c = '123');
        Test.startTest();

        AM_AccountTriggerHandler triggerHandler = new AM_AccountTriggerHandler(new List<Account>{newAccount}, new Map<Id, Account>{oldAccount.Id => oldAccount});
        triggerHandler.beforeUpdate();

        Test.stopTest();

        System.assertEquals(false, String.isEmpty(newAccount.SAP_Customer_Number__c));
    }

    @isTest
    static void testAfterUpdate() {
		List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
        Account oldAccount = new Account(Name = 'Test Account', Phone = '1234567890');
        insert oldAccount;

        Account newAccount = new Account(Id = oldAccount.Id, SAP_Customer_Callout_Retry_Count__c = 0);
        Test.startTest();

        AM_AccountTriggerHandler triggerHandler = new AM_AccountTriggerHandler(new List<Account>{newAccount}, new Map<Id, Account>{oldAccount.Id => oldAccount});
        triggerHandler.afterUpdate();

        Test.stopTest();

        System.assertEquals(0, newAccount.SAP_Customer_Callout_Retry_Count__c);
    }

    @isTest
    static void testCanMakeACallout() {
        Account oldAccount = new Account(Name = 'Test Account', Phone = '1234567890');
        insert oldAccount;

        Account newAccount = new Account(Id = oldAccount.Id, Phone = '9876543210');
        AM_AccountTriggerHandler triggerHandler = new AM_AccountTriggerHandler(new List<Account>{newAccount}, new Map<Id, Account>{oldAccount.Id => oldAccount});

        System.assertEquals(true, triggerHandler.canMakeACallout(newAccount));
    }
    
    @isTest
    static void testCanMakeACalloutForBillingArea() {
        Account oldAccount = new Account(Name = 'Test Account1', Phone = '123456789',Billing_Area__c='Hyderabad');
        insert oldAccount;

        Account newAccount = new Account(Id = oldAccount.Id, Billing_Area__c = 'Mumbai');
        AM_AccountTriggerHandler triggerHandler = new AM_AccountTriggerHandler(new List<Account>{newAccount}, new Map<Id, Account>{oldAccount.Id => oldAccount});

        System.assertEquals(true, triggerHandler.canMakeACallout(newAccount));
    }
    
    @isTest
    static void testCanMakeACalloutForPostCode() {
        Account oldAccount = new Account(Name = 'Test Account2', Phone = '123456789',Billing_Postal_Code__c='124566');
        insert oldAccount;

        Account newAccount = new Account(Id = oldAccount.Id, Billing_Postal_Code__c = '654321');
        AM_AccountTriggerHandler triggerHandler = new AM_AccountTriggerHandler(new List<Account>{newAccount}, new Map<Id, Account>{oldAccount.Id => oldAccount});

        System.assertEquals(true, triggerHandler.canMakeACallout(newAccount));
    }
}