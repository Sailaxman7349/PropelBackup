@isTest
public with sharing class AM_PprEsignPageControllerTest {
    @testSetup
    static void setup() {
        Account accountRecord = TestDataFactory.buildAccount('Test Account PPR Sign 1');
        insert accountRecord;
        
        Contact contactRecord = TestDataFactory.buildContact('Test', 'Contact', 'test.contactpprsign1@example.com', accountRecord.Id);
        insert contactRecord;
        
        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Test Case', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        String contentVersionTitle = 'Test Content Version';
        String contentVersionPath = 'Test PDF.pdf';
        Blob contentVersionVersionData = blob.valueOf('Test PPR Report Pdf');
        ContentVersion cv =  TestDataFactory.buildContentVersion(contentVersionTitle,contentVersionPath,contentVersionVersionData);
        insert cv;
        
        List<ContentVersion> cvList = [SELECT Id, ContentDocumentId FROM ContentVersion where id =: cv.Id];
        
        ContentDocumentLink cdLink =  TestDataFactory.buildContentDocumentLink(caseRecord.id,cvList[0].ContentDocumentId);
        insert cdLink;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'pprpdfsignuser2@example.com';
        String email = 'pprpdfsignuser2@example.com';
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

    @isTest
    static void testConstructor() {
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account PPR Sign 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.setCurrentPageReference(new PageReference('/apex/AM_PlantPerformanceReport?id=' + caseRecord.Id));

        test.startTest();
        AM_PprEsignPageController controller;
            System.runAs(u){
                controller = new AM_PprEsignPageController();
            }
        test.stopTest();

        System.assertNotEquals(null, AM_PprEsignPageController.objParentId);
        System.assertEquals(caseRecord.Id, AM_PprEsignPageController.objParentId);
    }

    @isTest
    static void testSaveSignature() {
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account PPR Sign 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        
        String sampleBase64Signature = EncodingUtil.base64Encode(Blob.valueOf('Sample Signature'));
		Test.startTest();
        String attachmentId;
        System.runAs(u){
            attachmentId = AM_PprEsignPageController.saveSignature(sampleBase64Signature, caseRecord.Id);
        }
        Test.stopTest();
        System.assertNotEquals(null, attachmentId, 'Attachment ID should not be null');

        List<Attachment> attachments = [SELECT Id, ParentId FROM Attachment WHERE Id = :attachmentId];
        System.assert(!attachments.isEmpty(), 'Attachment should have been created');
        System.assertEquals(caseRecord.Id, attachments[0].ParentId);
    }

    @isTest
	static void testSaveAsPDF() {
    User u = createUser();
    Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account PPR Sign 1' LIMIT 1];
    Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

    String sampleBase64Signature = EncodingUtil.base64Encode(Blob.valueOf('Sample Signature'));

    String signatureId = AM_PprEsignPageController.saveSignature(sampleBase64Signature, caseRecord.Id);
    System.assertNotEquals(null, signatureId, 'Signature ID should not be null');   
    Test.startTest();
    Id contentVersionId;
    System.runAs(u){
        contentVersionId = AM_PprEsignPageController.saveAsPDF(signatureId, caseRecord.Id);
    }
    Test.stopTest();
    System.assertNotEquals(null, contentVersionId, 'ContentVersion ID should not be null');

    ContentVersion contentVersion = [SELECT Id, Title, FirstPublishLocationId, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
    System.assertNotEquals(null, contentVersion, 'ContentVersion should have been created');
    System.assertEquals(caseRecord.Id, contentVersion.FirstPublishLocationId, 'ContentVersion should be linked to the correct Case');
    }

    @isTest
	static void testSaveAsPDFVersion() {
    User u = createUser();
    Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account PPR Sign 1' LIMIT 1];
    Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

    String sampleBase64Signature = EncodingUtil.base64Encode(Blob.valueOf('Sample Signature'));

    String signatureId = AM_PprEsignPageController.saveSignature(sampleBase64Signature, caseRecord.Id);
    System.assertNotEquals(null, signatureId, 'Signature ID should not be null');   
    Test.startTest();
    Id contentVersionId;
    System.runAs(u){
        Id contentVersionIdOld = AM_PprEsignPageController.saveAsPDF(signatureId, caseRecord.Id);
        contentVersionId = AM_PprEsignPageController.saveAsPDF(signatureId, caseRecord.Id);
    }
    Test.stopTest();
    System.assertNotEquals(null, contentVersionId, 'ContentVersion ID should not be null');

    ContentVersion contentVersion = [SELECT Id, Title, FirstPublishLocationId, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
    System.assertNotEquals(null, contentVersion, 'ContentVersion should have been created');
    System.assertEquals(caseRecord.Id, contentVersion.FirstPublishLocationId, 'ContentVersion should be linked to the correct Case');
    }
}