@isTest
public class AM_ESignPageControllerTest {
    
    @testSetup
    static void setup() {
        Account account = TestDataFactory.buildAccount('Test Account');
        insert account;
        
        Contact contact = TestDataFactory.buildContact('Test', 'Contact', 'test.contact@example.com', account.Id);
        insert contact;
        
        Case caseRecord = TestDataFactory.buildCase(account.Id, contact.Id, 'Test Case', 'Test Case Description', 'New', 'High');
        insert caseRecord;
        
        String contentVersionTitle = 'Test Content Version ';
        String contentVersionPath = 'Test PDF.pdf';
        Blob contentVersionVersionData = blob.valueOf('Test Training Report Pdf');
        ContentVersion cv =  TestDataFactory.buildContentVersion(contentVersionTitle,contentVersionPath,contentVersionVersionData);
        insert cv;
        
        List<ContentVersion> cvList = [SELECT Id, ContentDocumentId FROM ContentVersion where id =: cv.Id];
        
        ContentDocumentLink cdLink =  TestDataFactory.buildContentDocumentLink(caseRecord.id,cvList[0].ContentDocumentId);
        insert cdLink;
        
    }

    @isTest
    static void testConstructor() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        Test.setCurrentPageReference(new PageReference('/apex/ESignPage?id=' + testCase.Id));

        AM_ESignPageController controller = new AM_ESignPageController();
        System.assertNotEquals(null, AM_ESignPageController.objParentId);
        System.assertEquals(testCase.Id, AM_ESignPageController.objParentId);
    }

    @isTest
    static void testSaveSignature() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        
        String sampleBase64Signature = EncodingUtil.base64Encode(Blob.valueOf('Sample Signature'));
		Test.startTest();
        String attachmentId = AM_ESignPageController.saveSignature(sampleBase64Signature, testCase.Id);
        Test.stopTest();
        System.assertNotEquals(null, attachmentId, 'Attachment ID should not be null');

        List<Attachment> attachments = [SELECT Id, ParentId FROM Attachment WHERE Id = :attachmentId];
        System.assert(!attachments.isEmpty(), 'Attachment should have been created');
        System.assertEquals(testCase.Id, attachments[0].ParentId);
    }

    @isTest
	static void testSaveAsPDF() {
    
    Case testCase = [SELECT Id FROM Case LIMIT 1];

    String sampleBase64Signature = EncodingUtil.base64Encode(Blob.valueOf('Sample Signature'));

    String signatureId = AM_ESignPageController.saveSignature(sampleBase64Signature, testCase.Id);
    System.assertNotEquals(null, signatureId, 'Signature ID should not be null');   
		Test.startTest();
        Id contentVersionId = AM_ESignPageController.saveAsPDF(signatureId, testCase.Id);
        Test.stopTest();
        //System.assertNotEquals(null, contentVersionId, 'ContentVersion ID should not be null');
        ContentVersion contentVersion = [SELECT Id, Title, FirstPublishLocationId, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        System.assertNotEquals(null, contentVersion, 'ContentVersion should have been created');
        System.assertEquals(testCase.Id, contentVersion.FirstPublishLocationId, 'ContentVersion should be linked to the correct Case');
    }
    
}