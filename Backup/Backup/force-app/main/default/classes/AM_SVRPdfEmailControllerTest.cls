@IsTest
public with sharing class AM_SVRPdfEmailControllerTest {
    @TestSetup
    static void setup(){
        Account accountRecord = TestDataFactory.buildAccount('Test Account SVR 1');
        insert accountRecord;
        
        Contact contactRecord = TestDataFactory.buildContact('Test', 'Contact', 'test.contact@example.com', accountRecord.Id);
        insert contactRecord;
        
        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Test Case', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        ContentVersion contentVersion = TestDataFactory.buildContentVersion('Test PDF', 'TestPDF.pdf', Blob.valueOf('Test Content'));
        contentVersion.PDF_Type__c = 'Service Visit Report';
        insert contentVersion;
        
        ContentDocumentLink contentDocumentLink = TestDataFactory.buildContentDocumentLink(caseRecord.Id, 
            [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId);
        insert contentDocumentLink;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'svrpdfuser3@example.com';
        String email = 'svrpdfuser3@example.com';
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
        String emailTemplateName = 'ServiceVisitReportTemplate';
        String emailBody = 'Dear {!Case.Contact}, Test Body';
        String emailSubject = 'Test Subject {!Case.CaseNumber}';
        String emailTemplateDevName = Constants.caseSVREmailTemplate;
        Id FolderId = u.Id;
        String TemplateType = 'text';
        
        EmailTemplate emailTemp = TestDataFactory.buildEmailTemplate(emailTemplateName,emailTemplateDevName,emailBody,emailSubject,FolderId, TemplateType);
        insert emailTemp;
    }
    
    @isTest
    static void testGetLatestDocumentForSendingAnEmail() {
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account SVR 1' LIMIT 1];
        Case testCase = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        
        AM_UtilClass.EmailDetails emailDetails = new AM_UtilClass.EmailDetails();
        Test.startTest();
        System.runAs(u){
            emailDetails = AM_SVRPdfEmailController.getLatestDocumentForSendingAnEmail(testCase.Id);
        }
        Test.stopTest();
        
        System.assertNotEquals(null, emailDetails);
    }
    
    @isTest
    static void testSendingAnEmailFromMobile() {
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account SVR 1' LIMIT 1];
        Case testCase = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        
        Test.startTest();
        AM_UtilClass.EmailResponse emailResponse;
        System.runAs(u){
            emailResponse = AM_SVRPdfEmailController.sendingAnEmailFromMobile(testCase.Id);
        }
        Test.stopTest();
        
        System.assertEquals(true, emailResponse.isSuccess);
    }
    @isTest
    static void testSendingAnEmailFromMobileNoEmail() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account 2');
        insert account;

        Case testCase = TestDataFactory.buildCase(account.Id, null, 'Test Case Without Email', 'Test Case Description', 'New', 'High');
        insert testCase;
        
        Test.startTest();
        AM_UtilClass.EmailResponse emailResponse;
        System.runAs(u){
            emailResponse = AM_SVRPdfEmailController.sendingAnEmailFromMobile(testCase.Id);
        }
        Test.stopTest();
        
        System.assertEquals('Email address not found', emailResponse.errorMessage);
    }
    
    @isTest
    static void testGetLatestDocumentForSendingAnEmailNoEmail() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account 3');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', null, account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Email', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        Test.startTest();
        AM_UtilClass.EmailDetails emailDetails;
        System.runAs(u){
            emailDetails = AM_SVRPdfEmailController.getLatestDocumentForSendingAnEmail(caseRecord.Id);
        }
        Test.stopTest();
        
        System.assertEquals('Email address not found', emailDetails.errorMessage);
    }
    @isTest
    static void testGetLatestDocumentForSendingAnEmailNoDocument() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account 4');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contact4@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Document', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        Test.startTest();
        AM_UtilClass.EmailDetails emailDetails;
        System.runAs(u){
            emailDetails = AM_SVRPdfEmailController.getLatestDocumentForSendingAnEmail(caseRecord.Id);
        }
        Test.stopTest();
        
        System.assertEquals('Service Visit Report is not available', emailDetails.errorMessage);
    }
    @isTest
    static void testSendingAnEmailFromMobileNoDocument() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account 5');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contact5@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Document', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        Test.startTest();
        AM_UtilClass.EmailResponse emailResponse;
        System.runAs(u){
            emailResponse = AM_SVRPdfEmailController.sendingAnEmailFromMobile(caseRecord.Id);
        }
        Test.stopTest();
        
        System.assertEquals(false, emailResponse.isSuccess);
        System.assertEquals('Service Visit Report is not available', emailResponse.errorMessage);
    }
}