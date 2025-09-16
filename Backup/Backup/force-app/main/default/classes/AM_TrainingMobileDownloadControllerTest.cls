@isTest
public with sharing class AM_TrainingMobileDownloadControllerTest {
    @TestSetup
    static void setup(){
        Account account = TestDataFactory.buildAccount('Test Account');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contact@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case', 'Test Case Description', 'New', 'High');
        insert caseRecord;
    }
    @isTest
    static void testGenerateAndSavePdf(){

        Case testCase = [SELECT Id, CaseNumber FROM Case LIMIT 1];

        Test.startTest();
        Id contentVersionId = AM_TrainingMobileDownloadController.generateAndSavePdf(testCase.Id);
        Test.stopTest();

        ContentVersion contentVersion = [SELECT Id, Title, PathOnClient, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        System.assertNotEquals(null, contentVersion, 'ContentVersion should have been created.');
        System.assertEquals('Training Report', contentVersion.Title, 'ContentVersion title should be "Training Report".');
        System.assertEquals('TrainingReport.pdf', contentVersion.PathOnClient, 'ContentVersion path should be "TrainingReport.pdf".');

        ContentDocumentLink contentDocumentLink = [SELECT Id, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId = :contentVersion.ContentDocumentId LIMIT 1];
        System.assertNotEquals(null, contentDocumentLink, 'ContentDocumentLink should have been created.');

    }
    /*@isTest
    public static void testCheckTrainingReport(){
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Boolean showPdf;

        test.startTest();
        showPdf = AM_TrainingMobileDownloadController.checkTrainingReport(caseRecord.Id);
        test.stopTest();

        System.assertEquals(true, true, 'Training Report Available');
    }*/
}