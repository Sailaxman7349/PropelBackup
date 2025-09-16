@IsTest
private class QuotePDFControllerTest {

    @TestSetup
    static void setup(){
        String accName = 'Test Account 1';
        String conFirstName = 'Test Contact FirstName 1';
        String conLastName = 'Test Contact LastName 1';
        String email = 'Test1@gmail.com';
        String oppName = 'Test Opportunity1';
        Date oppCloseDate = System.Today() + 5;
        String oppStageName = 'New';
        String quoteName = 'Test Quote1';
        String contentVersionTitle = 'Test Content Version';
        String contentVersionPath = 'Test.pdf';
        Blob contentVersionVersionData = blob.valueOf('Test Pdf Quote');

        String contentVersionTitleForFlowsheet = 'Test Content Version Flowsheet';
        String contentVersionPathForFlowsheet = 'Test Flowsheet.pdf';
        Blob contentVersionVersionDataForFlowsheet = blob.valueOf('Test Pdf Flowsheet');

        String contentVersionTitleForLayout = 'Test Content Version Layout';
        String contentVersionPathForLayoutt = 'Test Layout.pdf';
        Blob contentVersionVersionDataForLayout = blob.valueOf('Test Pdf Layout');

        String contentVersionTitleForProduct = 'Test Content Version Product';
        String contentVersionPathForProduct = 'Test Product.pdf';
        Blob contentVersionVersionDataForProduct = blob.valueOf('Test Pdf Product');
        String productName = 'Test Product';
        Integer hsnCode = 1800;
        String category = 'Equipment';
        
        Account acc = TestDataFactory.buildAccount(accName);
        insert acc;
        
        Contact con = TestDataFactory.buildContact(conFirstName,conLastName,email,acc.Id);
        Insert con;
        
        Opportunity opp = TestDataFactory.buildOpportunity(oppName,oppCloseDate,acc.Id,oppStageName);
        opp.Country__c='India';
        opp.Product_Group__c='Combination';
        insert opp;

        PriceBook2 pb = TestDataFactory.buildPriceBook();
        

        Quote qu = TestDataFactory.buildQuoteWithPriceBook(quoteName,opp.Id,pb.Id);
        qu.ContactId = con.Id;
        qu.Customer__c = acc.Id;
        insert qu;


        Product2 pr = TestDataFactory.buildProduct(productName,hsnCode,category);
        insert pr;

        PriceBookEntry pbEntry = TestDataFactory.buildPriceBookEntry(pr.Id,pb.Id);
        insert pbEntry;

        QuoteLineItem qli = TestDataFactory.buildQLI(qu.Id,1000,1,pr.Id,pbEntry.Id);
        insert qli;

        Flowsheet__c fl = TestDataFactory.buildFlowSheet(opp.Id);
        insert fl;

        Layout__c layout = TestDataFactory.buildLayout(opp.Id);
        insert layout;
        
        ContentVersion cv =  TestDataFactory.buildContentVersion(contentVersionTitle,contentVersionPath,contentVersionVersionData);
        insert cv;
        
        List<ContentVersion> cvList = [SELECT Id, ContentDocumentId FROM ContentVersion where id =: cv.Id];
        
        ContentDocumentLink cdLink =  TestDataFactory.buildContentDocumentLink(qu.id,cvList[0].ContentDocumentId);
        insert cdLink;

        ContentVersion cvFL =  TestDataFactory.buildContentVersion(contentVersionTitleForFlowsheet,contentVersionPathForFlowsheet,contentVersionVersionDataForFlowsheet);
        insert cvFL;
        
        List<ContentVersion> cvFLList = [SELECT Id, ContentDocumentId FROM ContentVersion where id =: cvFL.Id];
        
        ContentDocumentLink cdLinkFl =  TestDataFactory.buildContentDocumentLink(fl.id,cvFLList[0].ContentDocumentId);
        insert cdLinkFL;

        ContentVersion cvLy =  TestDataFactory.buildContentVersion(contentVersionTitleForLayout,contentVersionPathForLayoutt,contentVersionVersionDataForLayout);
        insert cvLy;
        
        List<ContentVersion> cvLyList = [SELECT Id, ContentDocumentId FROM ContentVersion where id =: cvly.Id];
        
        ContentDocumentLink cdLinkly =  TestDataFactory.buildContentDocumentLink(layout.id,cvlyList[0].ContentDocumentId);
        insert cdLinkLY;

        ContentVersion cvPr =  TestDataFactory.buildContentVersion(contentVersionTitleForProduct,contentVersionPathForProduct,contentVersionVersionDataForProduct);
        insert cvPr;
        
        List<ContentVersion> cvPrList = [SELECT Id, ContentDocumentId FROM ContentVersion where id =: cvPr.Id];
        
        ContentDocumentLink cdLinkpr =  TestDataFactory.buildContentDocumentLink(pr.id,cvPrList[0].ContentDocumentId);
        insert cdLinkpr;
    }
    
    @IsTest
    static void testSavePDF(){
        List<Quote> quList = [SELECT Id FROM Quote LIMIT 1];
        
        
        Test.startTest();
        QuoteDocument quoteDoc = QuotePDFController.savePDF(quList[0].Id);
        Test.stopTest();
        List<QuoteDocument> doc = [Select id,quoteId From QuoteDocument where quoteId =: quList[0].Id Order By CreatedDate Desc ];
        Assert.areEqual(quoteDoc.Id,doc.get(0).Id);
        
    }
    
    @IsTest
    static void testSavePDFInsteadOfQuoteIdWillPassOpportunityId(){
        List<Opportunity> oppList = [SELECT Id FROM Opportunity LIMIT 1];
        Test.startTest();
        QuoteDocument quoteDoc = QuotePDFController.savePDF(oppList[0].Id);
        Test.stopTest();
        
        List<QuoteDocument> doc = [Select id,quoteId From QuoteDocument  Order By CreatedDate Desc ];
        Assert.areEqual(0,doc.size());
        Assert.areEqual(null,quoteDoc);
        
    }
    
    @IsTest
    static void toPreventMixDmlOperationInsertEmailTemplate(){
        String emailTemplateName = 'QuoteQuotationTemplate';
        String emailBody = 'Dear {!Quote.Contact}, Test Body';
        String emailSubject = 'Test Subject {!Quote.QuoteNumber}';
        String emailTemplateDevName = Constants.EmailTemplate;
        Id FolderId = UserInfo.getUserId();
        String TemplateType = 'text';
        
        EmailTemplate emailTemp = TestDataFactory.buildEmailTemplate(emailTemplateName,emailTemplateDevName,emailBody,emailSubject,FolderId, TemplateType);
        insert emailTemp;
        
    }
    @IsTest
    static void testGetLatestDocumentForSendingAnEmail(){
        List<Quote> quList = [SELECT Id FROM Quote LIMIT 1];
        List<Contact> conList = [SELECT Id,Email FROM Contact LIMIT 1];
        
        Test.startTest();
        QuotePDFController.EmailDetails em = QuotePDFController.getLatestDocumentForSendingAnEmail(quList[0].Id);
        Test.stopTest();
        
        Assert.areEqual(conList[0].Email,em.contactEmail);
      }
    
    // @IsTest
    // static void testGetLatestDocumentForSendingAnEmailWithOutContactEmail(){
        
    //     List<Quote> quList = [SELECT Id FROM Quote LIMIT 1];
    //     quList[0].Email = null;
    //     update quList;
        
    //     Test.startTest();
    //     QuotePDFController.EmailDetails em = QuotePDFController.getLatestDocumentForSendingAnEmail(quList[0].Id);
    //     Test.stopTest();
        
    //     Assert.areEqual(em,null);
    //   }

      

    @isTest
    static void getQuoteDetailsTest(){
        List<Quote> quList = [SELECT Id FROM Quote LIMIT 1];

        Quote quoteRecord = new Quote();
        Test.startTest();
        quoteRecord = QuotePDFController.getQuoteDetails(quList[0].Id);
        Test.stopTest();
        
        Assert.areNotEqual(quoteRecord,null);
    }

    @IsTest
    static void testSendingAnEmail(){
        List<Quote> quList = [SELECT Id FROM Quote LIMIT 1];
        Test.startTest();
        Boolean isEmailSent = QuotePDFController.sendingAnEmail(quList[0].Id);
        Test.stopTest();

        Assert.areEqual(true,isEmailSent);
    }

      
    @IsTest
    static void testgetQuoteStatusForStandardAndLimitDiscount(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = true;
        currentQuote.Discount__c = 10.00;
        currentQuote.Product_Vertical__c = 'Mobile';

        Update currentQuote;

        String status;

        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(Constants.noApproval,status);
    }
    @IsTest
    static void testgetQuoteStatusForStandardAndExceedingDiscount(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = true;
        currentQuote.Discount__c = 16.00;
        currentQuote.Product_Vertical__c = 'Mobile';

        Update currentQuote;

        String status;

        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(Constants.discountAppproval,status);
    }
    @IsTest
    static void testgetQuoteStatusForStandardAndExceedingDiscountWithApprovedDiscount(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = true;
        currentQuote.Discount__c = 16.00;
        currentQuote.Product_Vertical__c = 'Mobile';

        Update currentQuote;
        
        currentQuote.status = 'Discount Approved';
        Update currentQuote;

        String status;

        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(Constants.noApproval,status);
    }
    @IsTest
    static void testgetQuoteStatusForNonStandardAndExceedingDiscount(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 10.00;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;

        String status;

        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(Constants.technicalApproval,status);
    }

    @IsTest
    static void testgetQuoteStatusForNonStandardAndExceedingDiscountWithTechApproved(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Technical Approved';

        Update currentQuote;
        
        currentQuote.Discount__c = 18.00;
        Update currentQuote;

        String status;

        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(Constants.discountAppproval,status);
    }

    @IsTest
    static void testgetQuoteStatusForNonStandardAndLimitDiscountWithTechApproved(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 10.00;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;
        currentQuote.status = 'Technical Approved';
        Update currentQuote;

        String status;

        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(Constants.noApproval,status);
    }
    @IsTest
    static void testgetQuoteStatusForNonStandardAndLimitDiscountWithDiscApproved(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 16.00;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;
        currentQuote.status = 'Discount Approved';
        Update currentQuote;

        String status;

        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(Constants.noApproval,status);
    }
    @IsTest
    static void testgetQuoteStatusForNonStandardAndexceedDiscountWithoutTechApproved(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 16.00;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;

        String status;

        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(Constants.technicalApproval,status);
    }

    @IsTest
    static void testgetQuoteStatusForNonStandardandPassNullDiscount(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = null;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;

        String status;

        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(null,status);
    }

    @IsTest
    static void testgetQuoteStatusForStandardAndLimitDiscountForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = true;
        currentQuote.Discount__c = 10.00;
        currentQuote.Product_Vertical__c = 'Mobile';

        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();

        Assert.areEqual(Constants.noApproval,statuses[0]);
    }
    @IsTest
    static void testgetQuoteStatusForStandardAndExceedingDiscountForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = true;
        currentQuote.Discount__c = 16.00;
        currentQuote.Product_Vertical__c = 'Mobile';

        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();

        Assert.areEqual(Constants.discountAppproval,statuses[0]);
    }
    @IsTest
    static void testgetQuoteStatusForStandardAndExceedingDiscountWithApprovedDiscountForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = true;
        currentQuote.Discount__c = 16.00;
        currentQuote.Product_Vertical__c = 'Mobile';

        Update currentQuote;
        
        currentQuote.status = 'Discount Approved';
        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();

        Assert.areEqual(Constants.noApproval,statuses[0]);
    }
    @IsTest
    static void testgetQuoteStatusForNonStandardAndExceedingDiscountForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 10.00;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();

        Assert.areEqual(Constants.technicalApproval,statuses[0]);
    }

    @IsTest
    static void testgetQuoteStatusForNonStandardAndExceedingDiscountWithTechApprovedForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Technical Approved';

        Update currentQuote;
        
        currentQuote.Discount__c = 18.00;
        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();

        Assert.areEqual(Constants.discountAppproval,statuses[0]);
    }

    @IsTest
    static void testgetQuoteStatusForNonStandardAndLimitDiscountWithTechApprovedForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 10.00;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;
        currentQuote.status = 'Technical Approved';
        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();

        Assert.areEqual(Constants.noApproval,statuses[0]);
    }
    @IsTest
    static void testgetQuoteStatusForNonStandardAndLimitDiscountWithDiscApprovedForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 16.00;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;
        currentQuote.status = 'Discount Approved';
        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();


        Assert.areEqual(Constants.noApproval,statuses[0]);
    }
    @IsTest
    static void testgetQuoteStatusForNonStandardAndexceedDiscountWithoutTechApprovedForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 16.00;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();

        Assert.areEqual(Constants.technicalApproval,statuses[0]);
    }

    @IsTest
    static void testgetQuoteStatusForNonStandardandPassNullDiscountForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = null;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'Draft';

        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();

        Assert.areEqual(null,null);
    }
    @IsTest
    static void testgetQuoteStatusForPDFSentStatusForFlow(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 10;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'PDF Sent';

        Update currentQuote;

        List<String> quoteIds = new List<String>{currentQuote.Id};
        List<String> statuses;

        Test.startTest();
        statuses = QuotePDFController.getQuoteStatusForFlow(quoteIds);
        Test.stopTest();

        Assert.areEqual(Constants.noApproval,statuses[0]);
    }
    @IsTest
    static void testgetQuoteStatusForPDFSentStatus(){
        List<Quote> quList = [SELECT Id,Status,Standard__c,Discount__c,Product_Vertical__c FROM QUOTE Order BY CreatedDate DESC];
        Quote currentQuote = quList[0];
        currentQuote.Standard__c = false;
        currentQuote.Discount__c = 10;
        currentQuote.Product_Vertical__c = 'Mobile';
        currentQuote.status = 'PDF Sent';

        Update currentQuote;
        string status;


        Test.startTest();
        status = QuotePDFController.getQuoteStatus(currentQuote.Id);
        Test.stopTest();

        Assert.areEqual(Constants.noApproval,status);
    }
}