@isTest
private class AM_OrderTriggerTest {

    @isTest
    static void testAfterInsert() {
		List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
        Account testAcc = new Account(Name = 'Test Account');
        insert testAcc;
        List<Order> testOrders = new List<Order>{
            new Order(Name = 'TestOrder1', AccountId = testAcc.Id, EffectiveDate = Date.valueOf('2024-01-16'), Status = 'Draft'),
            new Order(Name = 'TestOrder2', AccountId = testAcc.Id, EffectiveDate = Date.valueOf('2024-01-17'), Status = 'Draft')
        };

        Test.startTest();

        insert testOrders;

        Test.stopTest();
    }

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
        Account testAcc = new Account(Name = 'Test Account');
        insert testAcc;
        List<Order> testOrders = new List<Order>{
            new Order(Name = 'TestOrder1', AccountId = testAcc.Id, EffectiveDate = Date.valueOf('2024-01-17'), Status = 'Draft'),
            new Order(Name = 'TestOrder2', AccountId = testAcc.Id, EffectiveDate = Date.valueOf('2024-01-17'), Status = 'Draft')
        };

        Test.startTest();

        insert testOrders;

        for (Order ord : testOrders) {
            ord.SAP_Order_Doc_Number__c = '';
        }
        update testOrders;

        Test.stopTest();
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
        Account testAcc = new Account(Name = 'Test Account');
        insert testAcc;
        List<Order> testOrders = new List<Order>{
            new Order(Name = 'TestOrder1', AccountId = testAcc.Id, EffectiveDate = Date.valueOf('2024-01-17'), Status = 'Draft'),
            new Order(Name = 'TestOrder2', AccountId = testAcc.Id, EffectiveDate = Date.valueOf('2024-01-17'), Status = 'Draft')
        };

        Test.startTest();

        insert testOrders;

        for (Order ord : testOrders) {
            ord.SAP_Order_Callout_Retry_Count__c = 0;
        }
        update testOrders;

        Test.stopTest();

        List<Order> updatedOrders = [SELECT Id, SAP_Order_Callout_Retry_Count__c FROM Order WHERE Id IN :testOrders];
        for (Order updatedOrder : updatedOrders) {
            System.assertEquals(0, updatedOrder.SAP_Order_Callout_Retry_Count__c, 'SAP_Order_Callout_Retry_Count__c should be reset to 0');
        }
    }
}