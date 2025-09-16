@IsTest
public class AM_TrainingReportPDFEmailControllerTest {
	
    @TestSetup
    static void setup(){
        Account account = TestDataFactory.buildAccount('Test Account');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contact@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        ContentVersion contentVersion = TestDataFactory.buildContentVersion('Test PDF', 'TestPDF.pdf', Blob.valueOf('Test Content'));
        contentVersion.PDF_Type__c = 'Field Training Report';
        insert contentVersion;
        
        ContentDocumentLink contentDocumentLink = TestDataFactory.buildContentDocumentLink(caseRecord.Id, 
            [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId);
        insert contentDocumentLink;
        
    }
    
    @IsTest
    static void toPreventMixDmlOperationInsertEmailTemplate(){
        String emailTemplateName = 'CaseTrainingReportTemplate';
        String emailBody = 'Dear {!Case.Contact}, Test Body';
        String emailSubject = 'Test Subject {!Case.CaseNumber}';
        String emailTemplateDevName = Constants.caseEmailTemplate;
        Id FolderId = UserInfo.getUserId();
        String TemplateType = 'text';
        
        EmailTemplate emailTemp = TestDataFactory.buildEmailTemplate(emailTemplateName,emailTemplateDevName,emailBody,emailSubject,FolderId, TemplateType);
        insert emailTemp;
        
    }
    
    @isTest
    static void testGetLatestDocumentForSendingAnEmail() {
        
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        
        Test.startTest();
        AM_TrainingReportPDFEmailController.EmailDetails emailDetails = AM_TrainingReportPDFEmailController.getLatestDocumentForSendingAnEmail(testCase.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, emailDetails);
    }
    
    @isTest
    static void testSendingAnEmailFromMobile() {
        
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        
        Test.startTest();
        AM_TrainingReportPDFEmailController.EmailResponse emailResponse = AM_TrainingReportPDFEmailController.sendingAnEmailFromMobile(testCase.Id);
        Test.stopTest();
        
        System.assertEquals(true, emailResponse.isSuccess);
    }
    @isTest
    static void testSendingAnEmailFromMobileNoEmail() {
        
        Account account = TestDataFactory.buildAccount('Test Account 2');
        insert account;

        Case testCase = TestDataFactory.buildCase(account.Id, null, 'Test Case Without Email', 'Test Case Description', 'New', 'High');
        insert testCase;
        
        Test.startTest();
        AM_TrainingReportPDFEmailController.EmailResponse emailResponse = AM_TrainingReportPDFEmailController.sendingAnEmailFromMobile(testCase.Id);
        Test.stopTest();
        
        System.assertEquals('Email address not found', emailResponse.errorMessage);
    }
    @isTest
    static void testGetLatestDocumentForSendingAnEmailNoEmail() {
        Account account = TestDataFactory.buildAccount('Test Account 3');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', null, account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Email', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        Test.startTest();
        AM_TrainingReportPDFEmailController.EmailDetails emailDetails = AM_TrainingReportPDFEmailController.getLatestDocumentForSendingAnEmail(caseRecord.Id);
        Test.stopTest();
        
        System.assertEquals('Email address not found', emailDetails.errorMessage);
    }
    @isTest
    static void testGetLatestDocumentForSendingAnEmailNoDocument() {
        Account account = TestDataFactory.buildAccount('Test Account 4');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contact4@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Document', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        Test.startTest();
        AM_TrainingReportPDFEmailController.EmailDetails emailDetails = AM_TrainingReportPDFEmailController.getLatestDocumentForSendingAnEmail(caseRecord.Id);
        Test.stopTest();
        
        System.assertEquals('Training Report is not available', emailDetails.errorMessage);
    }
    @isTest
    static void testSendingAnEmailFromMobileNoDocument() {
        Account account = TestDataFactory.buildAccount('Test Account 5');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contact5@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case No Document', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        Test.startTest();
        AM_TrainingReportPDFEmailController.EmailResponse emailResponse = AM_TrainingReportPDFEmailController.sendingAnEmailFromMobile(caseRecord.Id);
        Test.stopTest();
        
        System.assertEquals(false, emailResponse.isSuccess);
        System.assertEquals('Training Report is not available', emailResponse.errorMessage);
    }
}