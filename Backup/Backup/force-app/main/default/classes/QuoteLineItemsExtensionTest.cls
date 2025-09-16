@IsTest
private class QuoteLineItemsExtensionTest {
    @TestSetup
    static void setup() {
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

        // Create Account
        Account acc = TestDataFactory.buildAccount(accName);
        insert acc;

        // Create Contact
        Contact con = TestDataFactory.buildContact(conFirstName, conLastName, email, acc.Id);
        insert con;

        // Create PriceBook
        PriceBook2 pb = TestDataFactory.buildPriceBook();

        // Create Opportunity
        Opportunity opp = TestDataFactory.buildOpportunity(oppName, oppCloseDate, acc.Id, oppStageName);
        opp.Country__c='India';
        opp.Product_Group__c='Combination';
        insert opp;

        // Create Quote
        Quote qu = TestDataFactory.buildQuoteWithPriceBook(quoteName, opp.Id, pb.Id);
        insert qu;

        // Create Product
        Product2 pr = TestDataFactory.buildProduct(productName, hsnCode, category);
        insert pr;

        // Create PriceBookEntry
        PriceBookEntry pbEntry = TestDataFactory.buildPriceBookEntry(pr.Id, pb.Id);
        insert pbEntry;

        // Create QuoteLineItem
        QuoteLineItem qli = TestDataFactory.buildQLI(qu.Id, 1000, 1, pr.Id, pbEntry.Id);
        insert qli;
    }

    @IsTest
    static void testQuoteLineItemsExtension() {
        Quote qu = [SELECT Id FROM Quote];
        Test.setCurrentPageReference(new PageReference('/apex/QuotePDF'));
        ApexPages.currentPage().getParameters().put('id', qu.Id);

        Test.startTest();
        QuoteLineItemsExtension controller = new QuoteLineItemsExtension();
        controller.serialNo = 5;
        Integer nextSerial = controller.getNextSerialNumber();
        String grandTotalInWords = controller.getTotalAmountInWords();
        Test.stopTest();

        

        System.assertEquals(qu.Id, controller.currentQuote.Id);
        System.assertEquals(5, nextSerial);
        System.assertEquals('One Thousand One Hundred Eighty Rupees Only', grandTotalInWords.trim());
    }
}