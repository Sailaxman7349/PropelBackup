@isTest
private class AM_PriceBookEntryProceBatchSchedulerTest {

    @testSetup
    static void setupData() {
        Product2 testProduct = new Product2(
            Name = 'Test Product',
            IsActive = false,
            Category__c = 'Equipment'
        );
        insert testProduct;

        PriceBook2 pb = TestDataFactory.buildPriceBook();

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = pb.Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100,
            IsActive = false,
            UseStandardPrice = false,
            CurrencyIsoCode = 'USD',
            New_Start_Date__c = Date.today().addDays(-1),
            New_Price__c = 150,
            New_End_Date__c = Date.today().addDays(10)
        );
        insert pbe;
    }

    @isTest
    static void testScheduler() {
        Test.startTest();
    
        String cronExp = '0 0 1 * * ?';
        String jobId = System.schedule('Test PriceBook Scheduler', cronExp, new AM_PriceBookEntryProceBatchScheduler());
    
        System.assertNotEquals(null, jobId);
    
        Test.stopTest();
    
        List<PricebookEntry> updatedPBEs = [SELECT Id, UnitPrice, IsActive, Start_Date__c, New_Price__c FROM PricebookEntry];
        System.assertEquals(1, updatedPBEs.size());
        System.assertEquals(100, updatedPBEs[0].UnitPrice);
        System.assertEquals(false, updatedPBEs[0].IsActive);
        System.assertEquals(150, updatedPBEs[0].New_Price__c);
    
        List<Product2> updatedProducts = [SELECT Id, IsActive FROM Product2];
        System.assertEquals(1, updatedProducts.size());
        System.assertEquals(false, updatedProducts[0].IsActive);
    }
}