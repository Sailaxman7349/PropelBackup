@isTest
private class AM_PriceBookEntryProcessingBatchTest {
    @IsTest
    static void testAfterExpiry() {
        Id pricebookId = Test.getStandardPricebookId();

        Product2 testProduct = new Product2(  Category__c = 'Equipment',Name='Test Product', IsActive=true);
        insert testProduct;

        PriceBookEntry entryWithNewStartDate = new PriceBookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = testProduct.Id,
                CurrencyIsoCode = 'INR',
                UnitPrice = 200,
                IsActive = false,
                Start_Date__c = Date.today().addDays(3),
                End_Date__c = Date.today().addDays(8)
        );
        insert entryWithNewStartDate;

        Test.startTest();
        AM_PriceBookEntryProcessingBatch batch = new AM_PriceBookEntryProcessingBatch(System.today().addDays(12));
        Database.executeBatch(batch);
        Test.stopTest();

        PriceBookEntry updatedEntry = [SELECT Id,
                New_Price__c,
                New_End_Date__c,
                New_Start_Date__c,
                Start_Date__c,
                End_Date__c,
                UnitPrice,
                IsActive
        FROM PricebookEntry
        WHERE Id =: entryWithNewStartDate.Id];

        System.assertEquals(false, updatedEntry.IsActive);
        System.assertEquals(updatedEntry.Start_Date__c, NULL);
        System.assertEquals(updatedEntry.End_Date__c, NULL);
        System.assertEquals(updatedEntry.UnitPrice, 0);
        System.assertEquals(updatedEntry.New_Price__c, NULL);
        System.assertEquals(updatedEntry.New_Start_Date__c, NULL);
        System.assertEquals(updatedEntry.New_End_Date__c, NULL);
        System.assertEquals(updatedEntry.New_Price__C, NULL);
    }
    @IsTest
    static void testAfterStartDateAndEndDateProvided() {
        Id pricebookId = Test.getStandardPricebookId();

        Product2 testProduct = new Product2(  Category__c = 'Equipment',Name='Test Product', IsActive=true);
        insert testProduct;

        PriceBookEntry entryWithNewStartDate = new PriceBookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = testProduct.Id,
                CurrencyIsoCode = 'INR',
                UnitPrice = 0.00,
                IsActive = false,
                New_Price__C = 200,
                New_Start_Date__c = Date.today().addDays(3),
                New_End_Date__c = Date.today().addDays(8)
        );
        insert entryWithNewStartDate;

        Test.startTest();
        AM_PriceBookEntryProcessingBatch batch = new AM_PriceBookEntryProcessingBatch();
        batch.onDate = System.today().addDays(4);
        Database.executeBatch(batch);
        Test.stopTest();

        PriceBookEntry updatedEntry = [SELECT Id,
                                                New_Price__c,
                                                New_End_Date__c,
                                                New_Start_Date__c,
                                                Start_Date__c,
                                                End_Date__c,
                                                UnitPrice,
                                                IsActive
                                        FROM PricebookEntry
                                        WHERE Id =: entryWithNewStartDate.Id];

        System.assertEquals(true, updatedEntry.IsActive);
        System.assertEquals(updatedEntry.Start_Date__c, Date.today().addDays(3));
        System.assertEquals(updatedEntry.End_Date__c, Date.today().addDays(8));
        System.assertEquals(updatedEntry.UnitPrice, 200);
        System.assertEquals(updatedEntry.New_Price__c, NULL);
        System.assertEquals(updatedEntry.New_Start_Date__c, NULL);
        System.assertEquals(updatedEntry.New_End_Date__c, NULL);
        System.assertEquals(updatedEntry.New_Price__C, NULL);

    }
    @IsTest
    static void testAfterInitialRecordsPost() {
        Id pricebookId = Test.getStandardPricebookId();
        new Pricebook2( Name='Test Pricebook', IsActive=true);
        Product2 testProduct = new Product2(  Category__c = 'Equipment',Name='Test Product', IsActive=true);
        insert testProduct;

        PriceBookEntry entryWithNewStartDate = new PriceBookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = testProduct.Id,
                CurrencyIsoCode = 'INR',
                UnitPrice = 0.00,
                IsActive = false
        );
        insert entryWithNewStartDate;

        Test.startTest();
        AM_PriceBookEntryProcessingBatch batch = new AM_PriceBookEntryProcessingBatch();
        batch.onDate = System.today();
        Database.executeBatch(batch);
        Test.stopTest();

        PriceBookEntry updatedEntry = [SELECT Id, IsActive FROM PricebookEntry WHERE Id =: entryWithNewStartDate.Id];
        System.assertEquals(false, updatedEntry.IsActive);
    }
}