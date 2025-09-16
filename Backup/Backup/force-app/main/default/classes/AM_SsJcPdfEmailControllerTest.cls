@isTest
public with sharing class AM_SsJcPdfEmailControllerTest {
    @TestSetup
    static void setup(){
        Account accountRecord = TestDataFactory.buildAccount('Test Account SsJc 1');
        insert accountRecord;
        
        Contact contactRecord = TestDataFactory.buildContact('Test', 'Contact', 'test.contactssjc@example.com', accountRecord.Id);
        insert contactRecord;
        
        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Test Case', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        ContentVersion contentVersion = TestDataFactory.buildContentVersion('Test SSJC PDF', 'TestSsJcPDF.pdf', Blob.valueOf('Test Content'));
        contentVersion.PDF_Type__c = 'Secondary Station - Joint Commissioning Report';
        insert contentVersion;
        
        ContentDocumentLink contentDocumentLink = TestDataFactory.buildContentDocumentLink(caseRecord.Id, 
            [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId);
        insert contentDocumentLink;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'ssjcpdfuser3@example.com';
        String email = 'ssjcpdfuser3@example.com';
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
        String emailTemplateName = 'SecondaryStationReportTemplate';
        String emailBody = 'Dear {!Case.Contact}, Test Body';
        String emailSubject = 'Test Subject {!Case.Complaint_Activity_Id__c}';
        String emailTemplateDevName = Constants.casePjcEmailTemplate;
        Id FolderId = u.Id;
        String TemplateType = 'text';
        
        EmailTemplate emailTemp = TestDataFactory.buildEmailTemplate(emailTemplateName,emailTemplateDevName,emailBody,emailSubject,FolderId, TemplateType);
        insert emailTemp;
    }

    @isTest
    static void testGetLatestDocumentForSendingAnEmail() {
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account SsJc 1' LIMIT 1];
        Case testCase = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        AM_UtilClass.EmailDetails emailDetails = new AM_UtilClass.EmailDetails();

        Test.startTest();
            System.runAs(u){
                emailDetails = AM_SsJcPdfEmailController.getLatestDocumentForSendingAnEmail(testCase.Id);
            }
        Test.stopTest();
        
        System.assertNotEquals(null, emailDetails);
    }

    @isTest
    static void testSendingAnEmailFromMobile() {
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account SsJc 1' LIMIT 1];
        Case testCase = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        AM_UtilClass.EmailResponse emailResponse = new AM_UtilClass.EmailResponse();
        
        Test.startTest();
            System.runAs(u){
                emailResponse = AM_SsJcPdfEmailController.sendingAnEmailFromMobile(testCase.Id);
            }
        Test.stopTest();
        
        System.assertEquals(true, emailResponse.isSuccess);
    }

    @isTest
    static void testSendingAnEmailFromMobileNoEmail() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account SsJc 2');
        insert account;

        Case testCase = TestDataFactory.buildCase(account.Id, null, 'Test Case Without Email', 'Test Case Description', 'New', 'High');
        insert testCase;

        AM_UtilClass.EmailResponse emailResponse = new AM_UtilClass.EmailResponse();
        
        Test.startTest();
        System.runAs(u){
            emailResponse = AM_SsJcPdfEmailController.sendingAnEmailFromMobile(testCase.Id);
        }
        Test.stopTest();
        
        System.assertEquals('Email address not found', emailResponse.errorMessage);
    }

    @isTest
    static void testGetLatestDocumentForSendingAnEmailNoEmail() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account SsJc 3');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', null, account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Email', 'Test Case Description', 'New', 'High');
        insert caseRecord;

        AM_UtilClass.EmailDetails emailDetails = new AM_UtilClass.EmailDetails();
        
        Test.startTest();
            System.runAs(u){
                emailDetails = AM_SsJcPdfEmailController.getLatestDocumentForSendingAnEmail(caseRecord.Id);
            }
        Test.stopTest();
        
        System.assertEquals('Email address not found', emailDetails.errorMessage);
    }

    @isTest
    static void testGetLatestDocumentForSendingAnEmailNoDocument() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account SsJc 4');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contactssjc4@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Document', 'Test Case Description', 'New', 'High');
        insert caseRecord;

        AM_UtilClass.EmailDetails emailDetails = new AM_UtilClass.EmailDetails();
        
        Test.startTest();
            System.runAs(u){
                emailDetails = AM_SsJcPdfEmailController.getLatestDocumentForSendingAnEmail(caseRecord.Id);
            }
        Test.stopTest();
        
        System.assertEquals('Secondary Station - Joint Commissioning Report is not available', emailDetails.errorMessage);
    }

    @isTest
    static void testSendingAnEmailFromMobileNoDocument() {
        User u = createUser();
        Account account = TestDataFactory.buildAccount('Test Account 5');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contactssjc5@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Document', 'Test Case Description', 'New', 'High');
        insert caseRecord;

        AM_UtilClass.EmailResponse emailResponse = new AM_UtilClass.EmailResponse();
        
        Test.startTest();
            System.runAs(u){
                emailResponse = AM_SsJcPdfEmailController.sendingAnEmailFromMobile(caseRecord.Id);
            }
        Test.stopTest();
        
        System.assertEquals(false, emailResponse.isSuccess);
        System.assertEquals('Secondary Station - Joint Commissioning Report is not available', emailResponse.errorMessage);
    }
}