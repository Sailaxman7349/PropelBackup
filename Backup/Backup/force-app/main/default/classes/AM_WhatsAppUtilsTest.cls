@isTest
private class AM_WhatsAppUtilsTest {
    
    @isTest
    static void testSendTextMessage() {
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new WhatsAppMockResponseGenerator());
        
        WhatsApp_Messages__c result = AM_WhatsAppUtils.sendTextMessage('Hello World!', '+1234567890');
        
        System.assertNotEquals(null, result, 'The result should not be null.');
        System.assertEquals('Hello World!', result.MessageContent__c, 'Message content should match.');
        System.assertEquals('+1234567890', result.CustomerPhone__c, 'Customer phone should match.');
        System.assertEquals('text', result.MessageType__c, 'Message type should match.');
        System.assertEquals(True, result.Outgoing__c, 'The message should be outgoing.');
        
        Test.stopTest();
    }
   
    
    private class WhatsAppMockResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"messages":[{"id":"messageId123"}]}');
            res.setStatusCode(200);
            return res;
        }
    }
}