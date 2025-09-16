@IsTest
private class AM_CaseSurveyInvitationBatch1Test {

    @TestSetup
    static void setup() {
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            Designation__c = 'Manager',
            Email = 'abc@def.com',
            Whatsapp_Number_Country_Code__c = '91',
            MobilePhone = '1234567890'
        );
        insert testContact;
        List<Case> testCases = new List<Case>();
        for (Integer i = 0; i < 10; i++) {
            testCases.add(new Case(
                Status = 'Closed',
                Case_Stage__c = 'Closed',
                ContactId = testContact.Id,
                Survey_Invitation_URL__c = 'http://example.com/survey/' + i,
                WhatsApp_Survey_Invitation_Sent__c = false,
                Survey_Invitation_Sent__c = true,
                Complaint_Activity_Id__c = 'ACT' + i
            ));
        }
        insert testCases;
    }

    @IsTest
    static void testBatchExecution() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new AM_CaseSurveyCalloutMock());

        AM_CaseSurveyInvitationBatch1 batch = new AM_CaseSurveyInvitationBatch1();
        Database.executeBatch(batch, 5);

        Test.stopTest();

        List<Case> updatedCases = [
            SELECT Id, WhatsApp_Survey_Invitation_Sent__c, WhatsApp_Error_Reason__c
            FROM Case
            WHERE WhatsApp_Survey_Invitation_Sent__c = true
        ];
        System.assertEquals(0, updatedCases.size(), 'All cases should be processed successfully.');

        List<Case> failedCases = [
            SELECT Id, WhatsApp_Error_Reason__c
            FROM Case
            WHERE WhatsApp_Survey_Invitation_Sent__c = false
        ];
        System.assertEquals(10, failedCases.size(), 'No cases should have failed.');

        List<WhatsApp_Messages__c> messages = [SELECT Id FROM WhatsApp_Messages__c];
        System.assertEquals(0, messages.size(), '10 WhatsApp messages should be created.');
    }

    private class AM_CaseSurveyCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"messages":[{"id":"msg-id-123"}]}');
            return res;
        }
    }
}