@isTest
private class AM_AccountTriggerTest {

    @isTest
    static void testBeforeUpdate() {
		List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            Account acc = new Account(
                Name = 'Test Account ' + i,
                SAP_Customer_Number__c = '',
                SAP_Customer_Callout_Address_Number__c = ''
            );
            testAccounts.add(acc);
        }
        insert testAccounts;

        test.startTest();
        List<Account> updatedAccounts = new List<Account>();
        for (Account acc : [SELECT Id, SAP_Customer_Number__c, SAP_Customer_Callout_Address_Number__c,SAP_Customer_Callout_Retry_Count__c FROM Account WHERE Id IN :testAccounts]) {
            acc.SAP_Customer_Number__c = '';
            acc.SAP_Customer_Callout_Address_Number__c = '';
            updatedAccounts.add(acc);
        }
        update updatedAccounts;
        test.stopTest();

        for (Account acc : updatedAccounts) {
            System.assertEquals(true, String.isBlank(acc.SAP_Customer_Callout_Address_Number__c));
            System.assertEquals(0, acc.SAP_Customer_Callout_Retry_Count__c);
        }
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
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            Account acc = new Account(
                Name = 'Test Account ' + i,
                SAP_Customer_Number__c = '',
                SAP_Customer_Callout_Address_Number__c = ''
            );
            testAccounts.add(acc);
        }
        insert testAccounts;

        test.startTest();
        List<Account> updatedAccounts = new List<Account>();
        for (Account acc : [SELECT Id, SAP_Customer_Number__c, SAP_Customer_Callout_Address_Number__c FROM Account WHERE Id IN :testAccounts]) {
            acc.SAP_Customer_Number__c = '';
            acc.SAP_Customer_Callout_Address_Number__c = '';
            updatedAccounts.add(acc);
        }
        update updatedAccounts;
        test.stopTest();

        for (Account acc : updatedAccounts) {
            System.assertEquals(true, String.isBlank(acc.SAP_Customer_Callout_Address_Number__c));
        }
    }
}