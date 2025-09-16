@IsTest
public without sharing class AM_ProformaPDFControllerTest {
    
    @TestSetup
    static void setup(){
        List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
        
        String accName = 'Test Account';
        String conFirstName = 'Test Contact1 FirstName';
        String conLastName = 'Test Contact1 LastName';
        String email = 'Test1@gmail.com';
        String oppName = 'Test Opportunity';
        Date oppCloseDate = System.Today() + 5;
        String oppStageName = 'New';
        String quoteName = 'Test Quote';
        String contentVersionTitle = 'Test Content Version';
        String contentVersionPath = 'Test.pdf';
        Blob contentVersionVersionData = blob.valueOf('Test Pdf Quote');
        
        Account acc = TestDataFactory.buildAccount(accName);
        insert acc;
        
        Contact con = TestDataFactory.buildContact(conFirstName,conLastName,email,acc.Id);
        Insert con;
        
        Opportunity opp = TestDataFactory.buildOpportunity(oppName,oppCloseDate,acc.Id,oppStageName);
        opp.Country__c='India';
        opp.Product_Group__c='Combination';
        insert opp;
        
        Quote qu = TestDataFactory.buildQuoteWithAccount(quoteName,opp.Id,acc.Id);
        qu.ContactId = con.Id;
        insert qu;

        Order testOrder = TestDataFactory.buildOrder(acc.Id,opp.Id,qu.Id,system.Today(), 'Draft');
        testOrder.Contact__c = con.Id;
		insert testOrder;
        ContentVersion cv =  TestDataFactory.buildContentVersion(contentVersionTitle,contentVersionPath,contentVersionVersionData);
        insert cv;
        
        List<ContentVersion> cvList = [SELECT Id, ContentDocumentId FROM ContentVersion where id =: cv.Id];
        
        ContentDocumentLink cdLink =  TestDataFactory.buildContentDocumentLink(testOrder.Id,cvList[0].ContentDocumentId);
        insert cdLink;

        List<ContentWorkspace> cwList = [SELECT Id, Name FROM ContentWorkspace WHERE Name = :Constants.PiAttachmentsFolderName];

        ContentVersion cv2 =  TestDataFactory.buildContentVersion('Trusted Financial Partner','Trusted Financial Partner.pdf',blob.valueOf('Trusted Financial Partner'));
        if(!cwList.isEmpty()){
            cv2.FirstPublishLocationId = cwList.get(0).Id;
        }
        insert cv2;
        
        List<ContentVersion> cvListForPdf = [SELECT Id, ContentDocumentId FROM ContentVersion where id =: cv2.Id];

        ContentDocument cd = new ContentDocument();
        cd.Id = cvListForPdf[0].ContentDocumentId;
        Update cd;
    }

    @IsTest
    static void testProformaSavePDF(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];
        Id orderId = orderList[0].Id;

        Test.startTest();
        ContentDocumentLink result = AM_ProformaPDFController.savePDF(orderId);
        Test.stopTest();
        
        List<ContentDocumentLink> expectedLink = [SELECT Id, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :orderId ORDER BY SystemModstamp DESC];
		
        Assert.areEqual(expectedLink[0].Id, result.Id, 'ContentDocumentLink ID should match expected ID');
    }

    @IsTest
    static void toPreventMixDmlOperationInsertEmailTemplate(){
        String emailTemplateName = 'Proforma_Email_Template';
        String emailBody = 'Dear {!Order.Contact__c}, Test Body';
        String emailSubject = 'Test Subject {!Order.OrderNumber}';
        String emailTemplateDevName = Constants.OrderEmailTemplate;
        Id FolderId = UserInfo.getUserId();
        String TemplateType = 'text';
        
        EmailTemplate emailTemp = TestDataFactory.buildEmailTemplate(emailTemplateName,emailTemplateDevName,emailBody,emailSubject,FolderId, TemplateType);
        insert emailTemp;
        
    }

    @IsTest
    static void testGetLatestDocumentForSendingAnEmail(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];
        List<Contact> conList = [SELECT Id,EMAIL FROM Contact LIMIT 1];
        Id orderId = orderList[0].Id;

        
        
        
        Test.startTest();
        AM_ProformaPDFController.EmailDetails em = AM_ProformaPDFController.getLatestDocumentForSendingAnEmail(orderId);
        Test.stopTest();
        Assert.areEqual(conList[0].Email,em.contactEmail);
      }
    
    @IsTest
    static void testGetLatestDocumentForSendingAnEmailWithOutContactEmail(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];
        orderList[0].Contact__c = null;
        update orderList;
        Id orderId = orderList[0].Id;
        
        
        Test.startTest();
        AM_ProformaPDFController.EmailDetails em = AM_ProformaPDFController.getLatestDocumentForSendingAnEmail(orderId);
        Test.stopTest();
        
        Assert.areEqual(em,null);
    }

    @isTest
    static void getOrderDetailsTest(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];
        Id orderId = orderList[0].Id;

        
        
        Order orderRecord = new Order();

        Test.startTest();
            orderRecord = AM_ProformaPDFController.getOrderDetails(orderId);
        Test.stopTest();
        
        Assert.areNotEqual(orderRecord,null, 'Order record');
        
    }
    @IsTest
    static void testSendingAnEmail(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];

        Id orderId = orderList[0].Id;
        
        Test.startTest();
        Boolean isEmailSent = AM_ProformaPDFController.sendingAnEmail(orderId);
        Test.stopTest();
        Assert.areEqual(true,isEmailSent);
      }
}