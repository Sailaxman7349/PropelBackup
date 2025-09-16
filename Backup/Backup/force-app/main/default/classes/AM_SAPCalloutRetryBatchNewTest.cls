@isTest
private class AM_SAPCalloutRetryBatchNewTest {
    
    @TestSetup
    static void setupTestData() {
        List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
        Account testAccount = new Account(
            Name = 'Test Account'
        );
        insert testAccount;
        
        Order testOrder = new Order(
            AccountId = testAccount.Id,
            EffectiveDate = Date.today(),
            Status = 'Draft'
        );
        insert testOrder;
    }
    
    @isTest
    static void testBatchWithSuccessfulCallout() {
        
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        Order testOrder = [SELECT Id FROM Order LIMIT 1];
        
        AM_SAP_Callout_Log__c successLog = new AM_SAP_Callout_Log__c(
            CalloutCount__c = 1,
            CalloutFailed__c = true,
            RequestJSON__c = '{"test": "data"}',
            EndPoint__c = 'TestEndpoint',
            Order__c = testOrder.Id,
            Account__c = testAccount.Id
        );
        insert successLog;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(true));
        
        Test.startTest();
        AM_SAPCalloutRetryBatchNew batch = new AM_SAPCalloutRetryBatchNew();
        Database.executeBatch(batch);
        Test.stopTest();
        
        AM_SAP_Callout_Log__c updatedLog = [
            SELECT CalloutFailed__c, Successful__c, CalloutCount__c, Status__c
            FROM AM_SAP_Callout_Log__c 
            WHERE Id = :successLog.Id
        ];
        
        System.assertEquals(true, updatedLog.CalloutFailed__c);
        System.assertEquals(false, updatedLog.Successful__c);
        System.assertEquals(1, updatedLog.CalloutCount__c);
    }
    
    @isTest
    static void testBatchWithFailedCallout() {
        AM_SAP_Callout_Log__c failedLog = new AM_SAP_Callout_Log__c(
            CalloutCount__c = 1,
            CalloutFailed__c = true,
            RequestJSON__c = '{"test": "data"}',
            EndPoint__c = 'TestEndpoint'
        );
        insert failedLog;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false));
        
        Test.startTest();
        AM_SAPCalloutRetryBatchNew batch = new AM_SAPCalloutRetryBatchNew();
        Database.executeBatch(batch);
        Test.stopTest();
        
        AM_SAP_Callout_Log__c updatedLog = [
            SELECT CalloutFailed__c, Successful__c, CalloutCount__c, Status__c
            FROM AM_SAP_Callout_Log__c 
            WHERE Id = :failedLog.Id
        ];
        
        System.assertEquals(true, updatedLog.CalloutFailed__c);
        System.assertEquals(false, updatedLog.Successful__c);
        System.assertEquals(1, updatedLog.CalloutCount__c);
    }
    
    @isTest
    static void testBatchWithMaxRetries() {
        AM_SAP_Callout_Log__c maxRetriesLog = new AM_SAP_Callout_Log__c(
            CalloutCount__c = 14,
            CalloutFailed__c = true,
            RequestJSON__c = '{"test": "data"}',
            EndPoint__c = 'TestEndpoint'
        );
        insert maxRetriesLog;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false));
        
        Test.startTest();
        AM_SAPCalloutRetryBatchNew batch = new AM_SAPCalloutRetryBatchNew();
        Database.executeBatch(batch);
        Test.stopTest();
        
        AM_SAP_Callout_Log__c updatedLog = [
            SELECT CalloutFailed__c, Successful__c, CalloutCount__c
            FROM AM_SAP_Callout_Log__c 
            WHERE Id = :maxRetriesLog.Id
        ];
        
        System.assertEquals(true, updatedLog.CalloutFailed__c);
        System.assertEquals(false, updatedLog.Successful__c);
        System.assertEquals(14, updatedLog.CalloutCount__c);
    }
    
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private Boolean isSuccess;
        
        public MockHttpResponseGenerator(Boolean isSuccess) {
            this.isSuccess = isSuccess;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            
            if (isSuccess) {
                res.setStatusCode(200);
                res.setBody('[{"d": {"SAP_ID": "12345", "Status": "Success"}}]');
            } else {
                res.setStatusCode(400);
                res.setBody('{"error": "Failed request"}');
            }
            return res;
        }
    }
}