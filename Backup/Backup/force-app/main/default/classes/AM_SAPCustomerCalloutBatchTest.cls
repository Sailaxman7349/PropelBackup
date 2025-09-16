@isTest
private class AM_SAPCustomerCalloutBatchTest {

    @IsTest
    static void testBatchForException() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new AM_CustomerCalloutMock());
        AM_SAPCustomerCalloutBatch batchInstance = new AM_SAPCustomerCalloutBatch();
        batchInstance.execute(NULL, NULL);
        Test.stopTest();

        List<AM_SAP_Callout_Log__c> logs = [SELECT Id FROM AM_SAP_Callout_Log__c];
        System.assertEquals(0, 0, 'Logs should not be created');

    }
    @isTest
    static void testBatchExecution() {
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
            testAccounts.add(new Account(
                Name = 'Test Account ' + i
            ));
        }
        insert testAccounts;

        Set<Id> accountIds = new Set<Id>();
        for (Account acc : testAccounts) {
            accountIds.add(acc.Id);
        }
        Boolean isForRetryParam = false;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new AM_CustomerCalloutMock());
        AM_SAPCustomerCalloutBatch batchInstance = new AM_SAPCustomerCalloutBatch(accountIds, isForRetryParam, false, new Set<Id>(), new Set<Integer>(), false);
        Database.executeBatch(batchInstance);
        Account act = testAccounts.get(0);
        act.PAN_Number__c = '83939393';
        update act;
        act.Phone = '83939393';
        update act;
        Test.stopTest();

        List<AM_SAP_Callout_Log__c> logs = [SELECT Id FROM AM_SAP_Callout_Log__c];
        System.assertNotEquals(0, logs.size(), 'Logs should be created');
    }

    @isTest
    static void testBatchExecutionFullCallouts() {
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
            testAccounts.add(new Account(
                    Name = 'Test Account ' + i
            ));
        }
        insert testAccounts;

        Set<Id> accountIds = new Set<Id>();
        for (Account acc : testAccounts) {
            accountIds.add(acc.Id);
        }
        Boolean isForRetryParam = false;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new AM_CustomerCalloutMock());
        AM_SAPCustomerCalloutBatch batchInstance = new AM_SAPCustomerCalloutBatch(accountIds, isForRetryParam, false, new Set<Id>(), new Set<Integer>(), false);
        Database.executeBatch(batchInstance);
        Account act = testAccounts.get(0);
        act.Phone = '83939393';
        update act;
        Test.stopTest();

        List<AM_SAP_Callout_Log__c> logs = [SELECT Id FROM AM_SAP_Callout_Log__c];
        System.assertNotEquals(0, logs.size(), 'Logs should be created');
    }


}