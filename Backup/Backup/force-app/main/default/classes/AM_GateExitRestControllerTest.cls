@IsTest
public class AM_GateExitRestControllerTest {
    @IsTest
    static void testHandlePostSuccess() {
        Account testAccount = new Account(Name = 'Test Account', SAP_Customer_Number__c = '12345');
        insert testAccount;

        Gate_Exit__c gateExit = new Gate_Exit__c(Customer_Number__c = '12345', Billing_Document__c = 'BD123', SAP_Sale_Order_No__c = '200660876');
        String requestBody = JSON.serialize(gateExit);
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/gateExit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;
		
        ResponseHandler response = AM_GateExitRestController.handlePost();
		Test.stopTest();
        assert.areEqual('Success', response.status);
        assert.areEqual(200, response.statusCode);
        assert.areEqual(AM_Constants.SUCCESS_MESSAGE, response.message);

        List<Gate_Exit__c> gateExits = [SELECT Id FROM Gate_Exit__c WHERE Customer_Number__c = '12345' AND Billing_Document__c = 'BD123'];
        assert.areEqual(1, gateExits.size());
    }

    @IsTest
    static void testHandlePostBillingDocumentExists() {
        Account testAccount = new Account(Name = 'Test Account', SAP_Customer_Number__c = '12345');
        insert testAccount;

        Gate_Exit__c existingGateExit = new Gate_Exit__c(Customer_Number__c = '12345', Billing_Document__c = 'BD123');
        insert existingGateExit;

        Gate_Exit__c gateExit = new Gate_Exit__c(Customer_Number__c = '12345', Billing_Document__c = 'BD123', SAP_Sale_Order_No__c = '20066');
        String requestBody = JSON.serialize(gateExit);
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/gateExit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;
		
        ResponseHandler response = AM_GateExitRestController.handlePost();
		Test.stopTest();
        assert.areEqual('Failed', response.status);
        assert.areEqual(201, response.statusCode);
        assert.areEqual(AM_Constants.BILLING_DOCUMENT_NUMBER_ALREADY_EXIST, response.message);
    }

    @IsTest
    static void testHandlePostCustomerNumberNotFound() {
        Gate_Exit__c gateExit = new Gate_Exit__c(Customer_Number__c = '67890', Billing_Document__c = 'BD124', SAP_Sale_Order_No__c = '20066');
        String requestBody = JSON.serialize(gateExit);
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/gateExit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;
		
        ResponseHandler response = AM_GateExitRestController.handlePost();
		Test.stopTest();
        assert.areEqual('Failed', response.status);
        assert.areEqual(202, response.statusCode);
        assert.areEqual(AM_Constants.CUSTOMER_NUMBER_NOT_FOUND_ERROR, response.message);
    }

    @IsTest
    static void testHandlePostCustomerNumberIsNull() {
        Gate_Exit__c gateExit = new Gate_Exit__c(Customer_Number__c = null, Billing_Document__c = 'BD125',SAP_Sale_Order_No__c = '20066');
        String requestBody = JSON.serialize(gateExit);
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/gateExit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;
		
        ResponseHandler response = AM_GateExitRestController.handlePost();
		Test.stopTest();
        assert.areEqual('Failed', response.status);
        assert.areEqual(203, response.statusCode);
        assert.areEqual(AM_Constants.CUSTOMER_NUMBER_IS_NULL, response.message);
    }

    @IsTest
    static void testHandlePostSapSaleOrderNoIsNull() {
        Account testAccount = new Account(Name = 'Test Account', SAP_Customer_Number__c = '12345');
        insert testAccount;

        Gate_Exit__c gateExit = new Gate_Exit__c(Customer_Number__c = '12345', Billing_Document__c = 'BD126', SAP_Sale_Order_No__c = null);
        String requestBody = JSON.serialize(gateExit);
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/gateExit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;
		
        ResponseHandler response = AM_GateExitRestController.handlePost();
		Test.stopTest();
        assert.areEqual('Failed', response.status);
        assert.areEqual(204, response.statusCode);
        assert.areEqual(AM_Constants.SAP_SALE_ORDER_NUMBER_NOT_FOUND_ERROR, response.message);
    }

    @IsTest
    static void testHandlePostBillingTypeZEXF() {
        Account testAccount = new Account(Name = 'Test Account', SAP_Customer_Number__c = '12345');
        insert testAccount;

        Gate_Exit__c gateExit = new Gate_Exit__c(Customer_Number__c = '12345', Billing_Document__c = 'BD127', Billing_Type__c = 'ZEXF',SAP_Sale_Order_No__c = '200660877', Gate_Out_Date__c = Date.today());
        String requestBody = JSON.serialize(gateExit);
        
        Case testCase = new Case(Subject = 'Test Case Subject',Status = 'New',RecordTypeId = UtilDAR.getRecordTypeIdByName('Case','Activity'));
        insert testCase;
        system.debug('TestCase:' +testCase); 
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/gateExit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
		
        RestResponse res = new RestResponse();
        RestContext.response = res;
		Case insertedTestCase = [SELECT Id,Complaint_Activity_Id__c FROM Case Where Id = :testCase.Id];
        SO_Summary__c soSummary = new SO_Summary__c(Sales_Doc_Number__c = '200660877', Complaint_Activity_Id__c = insertedTestCase.Complaint_Activity_Id__c );
        insert soSummary;
        system.debug('SO Summary Record:'+ soSummary);
		
        ResponseHandler response = AM_GateExitRestController.handlePost();
		Test.stopTest();
        assert.areEqual('Success', response.status);
        assert.areEqual(200, response.statusCode);
        assert.areEqual(AM_Constants.SUCCESS_MESSAGE, response.message);
		
        Case updatedCase = [SELECT Id, Complaint_Activity_Id__c, Stand_by_Machine_dispatch_date__c FROM Case WHERE Complaint_Activity_Id__c = :insertedTestCase.Complaint_Activity_Id__c];
        system.debug('UpdateCase:'+ updatedCase);
        system.debug('UpdateCase Machine Date:'+ updatedCase.Stand_by_Machine_dispatch_date__c);
        assert.areEqual(gateExit.Gate_Out_Date__c, updatedCase.Stand_by_Machine_dispatch_date__c);
    }
    @IsTest
    static void testHandlePostBillingTypeZEXP() {
        Account testAccount = new Account(Name = 'Test Account', SAP_Customer_Number__c = '12345');
        insert testAccount;

        Gate_Exit__c gateExit = new Gate_Exit__c(Customer_Number__c = '12345', Billing_Document__c = 'BD127', Billing_Type__c = 'ZEXP',SAP_Sale_Order_No__c = '200660877', Gate_In_Date__c = Date.today());
        String requestBody = JSON.serialize(gateExit);
        
         Case testCase = new Case(Subject = 'Test Case Subject',Status = 'New',RecordTypeId = UtilDAR.getRecordTypeIdByName('Case','Activity'));
        insert testCase;
        
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/gateExit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        Case insertedTestCase = [SELECT Id,Complaint_Activity_Id__c FROM Case Where Id = :testCase.Id];
        SO_Summary__c soSummary = new SO_Summary__c(Sales_Doc_Number__c = '200660877', Complaint_Activity_Id__c = insertedTestCase.Complaint_Activity_Id__c );
        insert soSummary;
        system.debug('SO Summary Record:'+ soSummary);
		
        ResponseHandler response = AM_GateExitRestController.handlePost();
		Test.stopTest();
        assert.areEqual('Success', response.status);
        assert.areEqual(200, response.statusCode);
        assert.areEqual(AM_Constants.SUCCESS_MESSAGE, response.message);

        Case updatedCase = [SELECT Id,Complaint_Activity_Id__c, Stand_by_Machine_HO_returned_date__c FROM Case WHERE Id = :insertedTestCase.Id];
        assert.areEqual(gateExit.Gate_In_Date__c, updatedCase.Stand_by_Machine_HO_returned_date__c);
    }
	
    @IsTest
    static void testHandlePostBillingTypeZRAS() {
        Account testAccount = new Account(Name = 'Test Account', SAP_Customer_Number__c = '12345');
        insert testAccount;

        Gate_Exit__c gateExit = new Gate_Exit__c(Customer_Number__c = '12345', Billing_Document__c = 'BD127', Billing_Type__c = 'ZRAS',SAP_Sale_Order_No__c = '200660877', Gate_Out_Date__c = Date.today(), Gate_In_Date__c = Date.today());
        String requestBody = JSON.serialize(gateExit);
        
        Case testCase = new Case(Subject = 'Test Case Subject',Status = 'New',RecordTypeId = UtilDAR.getRecordTypeIdByName('Case','Activity'));
        insert testCase;
        
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/gateExit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        Case insertedTestCase = [SELECT Id,Complaint_Activity_Id__c FROM Case Where Id = :testCase.Id];
        SO_Summary__c soSummary = new SO_Summary__c(Sales_Doc_Number__c = '200660877', Complaint_Activity_Id__c = insertedTestCase.Complaint_Activity_Id__c );
        insert soSummary;
        system.debug('SO Summary Record:'+ soSummary);
		
		
        ResponseHandler response = AM_GateExitRestController.handlePost();
		Test.stopTest();
        assert.areEqual('Success', response.status);
        assert.areEqual(200, response.statusCode);
        assert.areEqual(AM_Constants.SUCCESS_MESSAGE, response.message);

        Case updatedCase = [SELECT Id,Refurbishment_Machine_dispatched_date__c,Refurbishment_Machine_HO_reached_date__c FROM Case WHERE Id = :insertedTestCase.Id];
       	assert.areEqual(gateExit.Gate_Out_Date__c, updatedCase.Refurbishment_Machine_dispatched_date__c);
        assert.areEqual(gateExit.Gate_In_Date__c, updatedCase.Refurbishment_Machine_HO_reached_date__c);
    }

    @IsTest
    static void testHandlePostCatchBlock() {
        String invalidRequestBody = '{invalidJson}';
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/gateExit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(invalidRequestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;
		
        ResponseHandler response = AM_GateExitRestController.handlePost();
		Test.stopTest();
        assert.areEqual('Failed', response.status);
        assert.areEqual(404, response.statusCode);
        System.assert(response.message.startsWith('Error: '));
    }
}