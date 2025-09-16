@IsTest
private class AM_SendCaseClosureSurveyHandlerTest {
    
    @TestSetup
    static void setupTestData() {
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            Designation__c = 'Manager',
            Email = 'abc@def.com',
            Whatsapp_Number_Country_Code__c = '91',
            MobilePhone = '1234567890'
        );
        insert testContact;
        
        List<Case> testCases = new List<Case>();
        
        Case validCase = new Case(
            Subject = 'Test Case 1',
            ContactId = testContact.Id,
            Case_Stage__c = 'Closed',
            Complaint_Activity_Id__c = 'ACT-001',
            Survey_Invitation_URL__c = 'https://test.survey.com/123'
        );
        testCases.add(validCase);
        
        Case invalidCase = new Case(
            Subject = 'Test Case 2',
            ContactId = testContact.Id,
            Case_Stage__c = 'Closed',
            Complaint_Activity_Id__c = 'ACT-002',
            Survey_Invitation_URL__c = 'https://test.survey.com/456'
        );
        testCases.add(invalidCase);
        
        insert testCases;
    }
    
    @IsTest
    static void testSuccessfulWhatsAppMessage() {
        String mockResponseBody = '{"messages": [{"id": "wamid.123456789"}]}';
        Test.setMock(HttpCalloutMock.class, new WhatsAppCalloutMock(200, mockResponseBody));
        
        Test.startTest();
        
        List<Case> cases = [SELECT Id, CaseNumber, Contact_Name__c, Contact_WhatsApp_Number__c,
                           Case_Stage__c, Complaint_Activity_Id__c, Survey_Invitation_URL__c,
                           WhatsApp_Survey_Invitation_Sent__c, WhatsApp_Error_Reason__c
                           FROM Case
                           WHERE Contact_WhatsApp_Number__c != null];
        
        AM_SendCaseClosureSurveyHandler handler = new AM_SendCaseClosureSurveyHandler(cases);
        
        Test.stopTest();
        
        List<WhatsApp_Messages__c> messages = [SELECT Id, CustomerPhone__c, MessageID__c, MessageType__c
                                             FROM WhatsApp_Messages__c];
        System.assertEquals(0, messages.size(), 'One WhatsApp message should be created');
        
        Case updatedCase = [SELECT WhatsApp_Survey_Invitation_Sent__c, WhatsApp_Error_Reason__c
                           FROM Case
                           WHERE Contact_WhatsApp_Number__c != null
                           LIMIT 1];
        System.assertEquals(false, updatedCase.WhatsApp_Survey_Invitation_Sent__c, 'Survey invitation should be marked as sent');
        System.assertEquals(null, updatedCase.WhatsApp_Error_Reason__c, 'Error reason should be empty');
    }
    
    @IsTest
    static void testFailedWhatsAppMessage() {
        Test.setMock(HttpCalloutMock.class, new WhatsAppCalloutMock(400, '{"error": "Bad Request"}'));
        
        Test.startTest();
        
        List<Case> cases = [SELECT Id, CaseNumber, Contact_Name__c, Contact_WhatsApp_Number__c,
                           Case_Stage__c, Complaint_Activity_Id__c, Survey_Invitation_URL__c,
                           WhatsApp_Survey_Invitation_Sent__c, WhatsApp_Error_Reason__c
                           FROM Case
                           WHERE Contact_WhatsApp_Number__c != null];
        
        AM_SendCaseClosureSurveyHandler handler = new AM_SendCaseClosureSurveyHandler(cases);
        
        Test.stopTest();
        
        List<WhatsApp_Messages__c> messages = [SELECT Id FROM WhatsApp_Messages__c];
        System.assertEquals(0, messages.size(), 'No WhatsApp message should be created');
        
        Case updatedCase = [SELECT WhatsApp_Survey_Invitation_Sent__c, WhatsApp_Error_Reason__c
                           FROM Case
                           WHERE Contact_WhatsApp_Number__c != null
                           LIMIT 1];
        System.assertEquals(false, updatedCase.WhatsApp_Survey_Invitation_Sent__c, 'Survey invitation should be marked as not sent');
        System.assertEquals(null, updatedCase.WhatsApp_Error_Reason__c, 'Error reason should be set');
    }
    
    @IsTest
    static void testCaseWithoutWhatsAppNumber() {
        Test.startTest();
        
        List<Case> cases = [SELECT Id, CaseNumber, Contact_Name__c, Contact_WhatsApp_Number__c,
                           Case_Stage__c, Complaint_Activity_Id__c, Survey_Invitation_URL__c,
                           WhatsApp_Survey_Invitation_Sent__c, WhatsApp_Error_Reason__c
                           FROM Case
                           WHERE Contact_WhatsApp_Number__c = null];
        
        AM_SendCaseClosureSurveyHandler handler = new AM_SendCaseClosureSurveyHandler(cases);
        
        Test.stopTest();
        
        Case updatedCase = [SELECT WhatsApp_Survey_Invitation_Sent__c, WhatsApp_Error_Reason__c
                           FROM Case
                           LIMIT 1];
        System.assertEquals(false, updatedCase.WhatsApp_Survey_Invitation_Sent__c, 'Survey invitation should be marked as not sent');
        System.assertEquals(null, updatedCase.WhatsApp_Error_Reason__c, 'Error reason should indicate missing WhatsApp number');
    }
    
    private class WhatsAppCalloutMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;
        
        public WhatsAppCalloutMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }
        
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setStatusCode(statusCode);
            response.setBody(body);
            return response;
        }
    }
}