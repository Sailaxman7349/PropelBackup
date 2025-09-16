@IsTest
private class AM_ProformaExtensionTest {

    @testSetup
    static void setupTestData() {
        List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
        
        String accName = 'Test Account';
        String conFirstName = 'Test Contact FirstName';
        String conLastName = 'Test Contact LastName';
        String email = 'Test@gmail.com';
        String oppName = 'Test Opportunity';
        Date oppCloseDate = System.Today() + 5;
        String oppStageName = 'New';
        String quoteName = 'Test Quote';
        String productName = 'Test Product';
        Integer hsnCode = 1800;
        String category = 'Equipment';

        Account acc = TestDataFactory.buildAccount(accName);
        insert acc;

        Contact con = TestDataFactory.buildContact(conFirstName, conLastName, email, acc.Id);
        Insert con;

        PriceBook2 pb = TestDataFactory.buildPriceBook();

        Opportunity opp = TestDataFactory.buildOpportunity(oppName, oppCloseDate, acc.Id, oppStageName);
        opp.Country__c='India';
        opp.Product_Group__c='Combination';
        insert opp;

        Quote qu = TestDataFactory.buildQuoteWithPriceBook(quoteName, opp.Id, pb.Id);
        insert qu;

        Order testOrder = TestDataFactory.buildOrderWithPricebook(acc.Id, opp.Id, qu.Id, system.Today(), 'Draft', pb.Id);
        insert testOrder;

        Product2 pr = TestDataFactory.buildProduct(productName, hsnCode, category);
        insert pr;

        PriceBookEntry pbEntry = TestDataFactory.buildPriceBookEntry(pr.Id, pb.Id);
        insert pbEntry;

        OrderItem orderProduct = TestDataFactory.buildOrderItem(testOrder.Id, 1000, 1, pr.Id, pbEntry.Id);
        insert orderProduct;
    }

    @IsTest
    static void testOrderItemsExtension() {
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];
        Test.setCurrentPageReference(new PageReference('/apex/AM_ProformaPDF'));
        ApexPages.currentPage().getParameters().put('id', orderList[0].Id);

        Test.startTest();
        AM_ProformaExtension controller = new AM_ProformaExtension();
        controller.serialNo = 5;
        Integer nextSerial = controller.getNextSerialNumber();
        String grandTotalInWords = controller.getTotalAmountInWords();
        Test.stopTest();

        Assert.AreEqual(orderList[0].Id,controller.currentOrder.Id);
        Assert.AreEqual(5, nextSerial);
        Assert.AreEqual('One Thousand Rupees Only', grandTotalInWords.trim());
    }
}