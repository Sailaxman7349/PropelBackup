@isTest
private class AM_SAPOrderCalloutBatchTest {
    @TestSetup
    static void setupTestData() {
        List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
        Account acc = TestDataFactory.buildAccount('Test Account');
        acc.SAP_Customer_Number__c = '1234' ;
        insert acc;

        Contact con = TestDataFactory.buildContact('Test Contact FirstName', 'Test Contact LastName', 'Test@gmail.com', acc.Id);
        insert con;

        PriceBook2 pb = TestDataFactory.buildPriceBook();

        Opportunity opp = TestDataFactory.buildOpportunity('Test Opportunity', System.today().addDays(5), acc.Id, 'New');
        opp.Country__c='India';
        opp.Product_Group__c='Combination';
        insert opp;

        Quote qu = TestDataFactory.buildQuoteWithPriceBook('Test Quote', opp.Id, pb.Id);
        insert qu;

        Order testOrder = TestDataFactory.buildOrderWithPricebook(acc.Id, opp.Id, qu.Id, System.Today(), 'Draft', pb.Id);
        insert testOrder;

        Product2 pr = TestDataFactory.buildProduct('Test Product', 1800, 'Equipment');
        insert pr;

        Product2 pr2 = TestDataFactory.buildProduct('Test Product2', 1800, 'Electrical');
        insert pr2;

        PriceBookEntry pbEntry = TestDataFactory.buildPriceBookEntry(pr.Id, pb.Id);
        insert pbEntry;

        PriceBookEntry pbEntry2 = TestDataFactory.buildPriceBookEntry(pr2.Id, pb.Id);
        insert pbEntry2;

        OrderItem orderProduct = TestDataFactory.buildOrderItem(testOrder.Id, 12000, 1, pr.Id, pbEntry.Id);
        insert orderProduct;

        OrderItem orderProduct2 = TestDataFactory.buildOrderItem(testOrder.Id, 10000, 1, pr2.Id, pbEntry2.Id);
        insert orderProduct2;
    }
    @IsTest
    private static void testExcecute() {

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new AM_OrderCalloutMock());
        Order ord1 = [SELECT  Id, Status,Is_Insert_Processed_For_SAP__c, SAP_OrderCalloutFailed__c FROM Order].get(0);
        List<AM_SAP_Callout_Log__c> logs = [SELECT Id FROM AM_SAP_Callout_Log__c];
        System.assertEquals(0, logs.size());
		ord1.Advance_Amount__c = 300000;
        ord1.Status = 'Activated';
        update ord1;
        Test.stopTest();
        Order updatedord = [SELECT  Id, Status,Is_Insert_Processed_For_SAP__c, SAP_OrderCalloutFailed__c FROM Order].get(0);
        logs = [SELECT Id FROM AM_SAP_Callout_Log__c];
        logs = [SELECT Id FROM AM_SAP_Callout_Log__c];
        System.assertEquals(1, logs.size());
    }

    @IsTest
    private static void testExcecuteForExceptions() {

        Test.startTest();
        Order ord1 = [SELECT  Id, Status,Is_Insert_Processed_For_SAP__c, SAP_OrderCalloutFailed__c FROM Order].get(0);
        List<AM_SAP_Callout_Log__c> logs = [SELECT Id FROM AM_SAP_Callout_Log__c];
        System.assertEquals(0, logs.size());
        ord1.Advance_Amount__c = 300000;
        ord1.Status = 'Activated';
        update ord1;
        Test.stopTest();
        Order updatedord = [SELECT  Id, Status,Is_Insert_Processed_For_SAP__c, SAP_OrderCalloutFailed__c FROM Order].get(0);
        logs = [SELECT Id FROM AM_SAP_Callout_Log__c];
        logs = [SELECT Id FROM AM_SAP_Callout_Log__c];
        System.assertEquals(1, logs.size());
    }

}