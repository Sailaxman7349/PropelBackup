@isTest
public class AM_SendCaseClosureSurveytoCustomerTest {
    
    @isTest
    static void testSuccessfulWhatsAppMessageSend() {
        // Create test data
        AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest request = new AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest();
        request.toPhone = '1234567890';
        request.name = 'Test Customer';
        request.caseNumber = 'CASE-001';
        request.caseStage = 'Closed';
        request.caseActivityId = 'ACT-001';
        request.surveyLink = 'https://example.com/survey';
        request.companyName = 'Test Company';
        
        List<AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest> requests = new List<AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest>{request};
        
        // Set up the mock response
        Test.setMock(HttpCalloutMock.class, new WhatsAppCalloutMock());
        
        Test.startTest();
        AM_SendCaseClosureSurveyLinktoCustomer.sendWhatsAppTemplateToCustomer(requests);
        Test.stopTest();
        
        // Verify WhatsApp message record was created
        List<WhatsApp_Messages__c> messages = [
            SELECT Id, CustomerPhone__c, MessageType__c, Outgoing__c
            FROM WhatsApp_Messages__c
            WHERE CustomerPhone__c = '1234567890'
        ];
        
        System.assertEquals(1, messages.size(), 'One WhatsApp message should be created');
        System.assertEquals('Case Closure Survey Link', messages[0].MessageType__c, 'Message type should be Case Closure Survey Link');
        System.assertEquals(true, messages[0].Outgoing__c, 'Message should be marked as outgoing');
    }
    
    @isTest
    static void testEmptyPhoneNumber() {
        // Create test data with empty phone number
        AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest request = new AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest();
        request.toPhone = '';  // Empty phone number
        request.name = 'Test Customer';
        request.caseNumber = 'CASE-001';
        request.caseStage = 'Closed';
        request.caseActivityId = 'ACT-001';
        request.surveyLink = 'https://example.com/survey';
        request.companyName = 'Test Company';
        
        List<AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest> requests = new List<AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest>{request};
        
        Test.startTest();
        AM_SendCaseClosureSurveyLinktoCustomer.sendWhatsAppTemplateToCustomer(requests);
        Test.stopTest();
        
        // Verify no WhatsApp message was created
        List<WhatsApp_Messages__c> messages = [SELECT Id FROM WhatsApp_Messages__c];
        System.assertEquals(0, messages.size(), 'No WhatsApp message should be created for empty phone number');
    }
    
    @isTest
    static void testFailedCallout() {
        // Create test data
        AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest request = new AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest();
        request.toPhone = '1234567890';
        request.name = 'Test Customer';
        request.caseNumber = 'CASE-001';
        request.caseStage = 'Closed';
        request.caseActivityId = 'ACT-001';
        request.surveyLink = 'https://example.com/survey';
        request.companyName = 'Test Company';
        
        List<AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest> requests = new List<AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest>{request};
        
        // Set up the mock response for failed callout
        Test.setMock(HttpCalloutMock.class, new WhatsAppCalloutFailedMock());
        
        Test.startTest();
        AM_SendCaseClosureSurveyLinktoCustomer.sendWhatsAppTemplateToCustomer(requests);
        Test.stopTest();
        
        // Verify no WhatsApp message was created due to failed callout
        List<WhatsApp_Messages__c> messages = [SELECT Id FROM WhatsApp_Messages__c];
        System.assertEquals(0, messages.size(), 'No WhatsApp message should be created for failed callout');
    }
    
    // Mock class for successful WhatsApp API response
    private class WhatsAppCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"messages": [{"id": "wamid.test123"}]}');
            return res;
        }
    }
    
    // Mock class for failed WhatsApp API response
    private class WhatsAppCalloutFailedMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400);
            res.setBody('{"error": {"message": "Invalid request"}}');
            return res;
        }
    }
}