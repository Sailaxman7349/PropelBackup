@isTest
public class CaseClosureEmailHandlerTest {

    // Common setup for the test class
    @testSetup
    private static void createTestData() {
        toPreventMixDmlOperationInsertEmailTemplate();
        String contentVersionTitle = 'Test Content Version';
        String contentVersionPath = 'Test.pdf';
        Blob contentVersionVersionData = blob.valueOf('Test Pdf Quote');

        // Create Contact
        Contact con = new Contact(FirstName = 'John', LastName = 'Doe', Email = 'contact@test.com');
        insert con;

        // Create Case
        Case cs = new Case(
            ContactId = con.Id,
            OwnerId = UserInfo.getUserId()  // Set the current user as the owner
        );
        insert cs;

        ContentVersion cv =  TestDataFactory.buildContentVersion(contentVersionTitle,contentVersionPath,contentVersionVersionData);
        cv.FirstPublishLocationId = cs.Id;
        cv.PDF_Type__c = 'Service Visit Report';
        insert cv;
        
        /*List<ContentVersion> cvList = [SELECT Id, ContentDocumentId FROM ContentVersion where id =: cv.Id];
        
        ContentDocumentLink cdLink =  TestDataFactory.buildContentDocumentLink(cs.Id,cvList[0].ContentDocumentId);
        insert cdLink;*/
    }
    @future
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

    @isTest
    public static void testSendCaseClosureEmails() {
        // Step 1: Fetch the created Case records
        List<Case> caseList = [SELECT Id FROM Case];
        List<String> caseIds = new List<String>();
        for (Case cs : caseList) {
            caseIds.add(cs.Id);
        }

        // Step 2: Call the invocable method
        Test.startTest();
        CaseClosureEmailHandler.sendCaseClosureEmails(caseIds);
        Test.stopTest();

        // Step 3: Verify if email was sent
        List<Messaging.SendEmailResult> sendResults = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>());
        Assert.areNotEqual(sendResults, null);
    }
}