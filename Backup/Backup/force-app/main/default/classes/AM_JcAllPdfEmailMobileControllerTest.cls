@isTest
public with sharing class AM_JcAllPdfEmailMobileControllerTest {
    @TestSetup
    static void setup(){
        Account accountRecord = TestDataFactory.buildAccount('Test Account Jc 1');
        insert accountRecord;
        
        Contact contactRecord = TestDataFactory.buildContact('Test', 'Contact', 'test.contactjc@example.com', accountRecord.Id);
        insert contactRecord;
        
        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Test Case', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        ContentVersion contentVersion = TestDataFactory.buildContentVersion('Test JC PDF', 'TestJcPDF.pdf', Blob.valueOf('Test Content'));
        contentVersion.PDF_Type__c = 'Primary Station - Joint Commissioning Report';
        insert contentVersion;
        
        ContentDocumentLink contentDocumentLink = TestDataFactory.buildContentDocumentLink(caseRecord.Id, 
            [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId);
        insert contentDocumentLink;

        ContentVersion contentVersion2 = TestDataFactory.buildContentVersion('Test JC PDF', 'TestJcPDF.pdf', Blob.valueOf('Test Content'));
        contentVersion2.PDF_Type__c = 'Secondary Station - Joint Commissioning Report';
        insert contentVersion2;
        
        ContentDocumentLink contentDocumentLink2 = TestDataFactory.buildContentDocumentLink(caseRecord.Id, 
            [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion2.Id].ContentDocumentId);
        insert contentDocumentLink2;

        ContentVersion contentVersion3 = TestDataFactory.buildContentVersion('Test JC PDF', 'TestJcPDF.pdf', Blob.valueOf('Test Content'));
        contentVersion3.PDF_Type__c = 'Tertiary Station - Joint Commissioning Report';
        insert contentVersion3;
        
        ContentDocumentLink contentDocumentLink3 = TestDataFactory.buildContentDocumentLink(caseRecord.Id, 
            [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion3.Id].ContentDocumentId);
        insert contentDocumentLink3;
        
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'jcpdfuser3@example.com';
        String email = 'jcpdfuser3@example.com';
        String alias = 'admin';
        String lastName = 'Admin';
        String timeZoneSidKey = 'America/Los_Angeles';
        String localeSidKey = 'en_US';
        String emailEncodingKey = 'UTF-8';
        String languageLocaleKey = 'en_US';
        
        User adminUser = TestDataFactory.buildUser(profileName,username,email,alias,lastName,timeZoneSidKey,localeSidKey,emailEncodingKey,languageLocaleKey);
        //insert adminUser;
        
        return adminUser;
    }

    @IsTest
    static void toPreventMixDmlOperationInsertEmailTemplate(){
        User u = createUser();
        Insert u;
        String emailTemplateName = 'JointCommissioningTemplate';
        String emailBody = 'Dear {!Case.Contact}, Test Body';
        String emailSubject = 'Test Subject {!Case.CaseNumber}';
        String emailTemplateDevName = Constants.caseSVREmailTemplate;
        Id FolderId = u.Id;
        String TemplateType = 'text';
        
        EmailTemplate emailTemp = TestDataFactory.buildEmailTemplate(emailTemplateName,emailTemplateDevName,emailBody,emailSubject,FolderId, TemplateType);
        insert emailTemp;
    }

    @isTest
    static void testSendingAnEmailFromMobile() {
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account Jc 1' LIMIT 1];
        Case testCase = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        AM_UtilClass.EmailResponse emailResponse = new AM_UtilClass.EmailResponse();
        
        Test.startTest();
            System.runAs(u){
                emailResponse = AM_JcAllPdfEmailMobileController.sendingAnEmailFromMobile(testCase.Id);
            }
        Test.stopTest();
        
        System.assertEquals(true, emailResponse.isSuccess);
    }

    @isTest
    static void testSendingAnEmailFromMobileNoEmail() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account Jc 2');
        insert account;

        Case testCase = TestDataFactory.buildCase(account.Id, null, 'Test Case Without Email', 'Test Case Description', 'New', 'High');
        insert testCase;

        AM_UtilClass.EmailResponse emailResponse = new AM_UtilClass.EmailResponse();
        
        Test.startTest();
        System.runAs(u){
            emailResponse = AM_JcAllPdfEmailMobileController.sendingAnEmailFromMobile(testCase.Id);
        }
        Test.stopTest();
        
        System.assertEquals('Email address not found', emailResponse.errorMessage);
    }

    @isTest
    static void testSendingAnEmailFromMobileNoDocument() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account 5');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contactjc5@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Document', 'Test Case Description', 'New', 'High');
        insert caseRecord;

        AM_UtilClass.EmailResponse emailResponse = new AM_UtilClass.EmailResponse();
        
        Test.startTest();
            System.runAs(u){
                emailResponse = AM_JcAllPdfEmailMobileController.sendingAnEmailFromMobile(caseRecord.Id);
            }
        Test.stopTest();
        
        System.assertEquals(false, emailResponse.isSuccess);
        System.assertEquals('Joint Commissioning Reports is not available', emailResponse.errorMessage);
    }
}