@isTest
private class AM_WarrantyApprovalControllerTest {
    
    @TestSetup
    static void setup() {
        
        Account testAccount = TestDataFactory.buildAccount('Test Account');
        testAccount.SAP_Customer_Number__c = 'CUST00001';
        insert testAccount;
        
        Contact contactRecord = TestDataFactory.buildContact('TestContact', 'Contact1', 'test@test.com', testAccount.Id);
        insert contactRecord;
        
        Case testCase = TestDataFactory.buildCase(testAccount.Id, contactRecord.Id, 'Test Case Subject', 'Test Case Description', 'New', 'Medium');
        insert testCase;
    }

    @isTest
    static void testHandlePostSuccess() {
        
        Account testAccount = [SELECT Id, SAP_Customer_Number__c FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Case testCase = [SELECT Id, Complaint_Activity_Id__c FROM Case WHERE AccountId = :testAccount.Id LIMIT 1];
        
        
        Warranty_Approval__c warrantyApproval = new Warranty_Approval__c(
            Sold_To_Party__c = testAccount.SAP_Customer_Number__c, 
            Sale_Order_Number__c = 'W123456', 
            Complaint_Activity_Id__c = testCase.Complaint_Activity_Id__c
        );
        
        
        List<Warranty_Approval_Line_Item__c> lineItems = new List<Warranty_Approval_Line_Item__c>{
           new Warranty_Approval_Line_Item__c(Material__c = 'Product 1', Material_Description__c = 'Description 1',Warranty_Approval__c = warrantyApproval.Id),
           new Warranty_Approval_Line_Item__c(Material__c = 'Product 2', Material_Description__c = 'Description 2',Warranty_Approval__c = warrantyApproval.Id)
        };
               
       
        Map<String, Object> requestJson = new Map<String, Object>();
        requestJson.put('Warranty Approval', warrantyApproval);
        requestJson.put('WarrantyApprovalLineItems', lineItems);
        String requestBody = JSON.serialize(requestJson);
        
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/WarrantyApproval';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        RestContext.response = res;

        ResponseHandler response = AM_WarrantyApprovalController.handlePost();
        Test.stopTest();
        
        assert.areEqual(200, response.statusCode);
        assert.areEqual(AM_Constants.SUCCESS_MESSAGE, response.message);
    }
    
    @isTest
    static void testHandlePostFailureSaleOrderAlreadyExists() {
       
        Account testAccount = [SELECT Id, SAP_Customer_Number__c FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Case testCase = [SELECT Id, Complaint_Activity_Id__c FROM Case WHERE AccountId = :testAccount.Id LIMIT 1];
        
        Warranty_Approval__c warrantyApproval = TestDataFactory.createWarrantyApproval('W123456', testAccount.SAP_Customer_Number__c);
        warrantyApproval.Complaint_Activity_Id__c = testCase.Complaint_Activity_Id__c;
        insert warrantyApproval;
        List<Warranty_Approval_Line_Item__c> lineItems = TestDataFactory.createWarrantyApprovalLineItem(warrantyApproval.Id);
        insert lineItems;
        
        Map<String, Object> requestJson = new Map<String, Object>();
        requestJson.put('Warranty Approval', warrantyApproval);
        requestJson.put('WarrantyApprovalLineItems', lineItems);
        String requestBody = JSON.serialize(requestJson);
        
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/WarrantyApproval';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        RestContext.response = res;

        ResponseHandler response = AM_WarrantyApprovalController.handlePost();
        Test.stopTest();
        
        assert.areEqual(202, response.statusCode);
        assert.areEqual(AM_Constants.SALE_ORDER_ALREADY_EXISTS, response.message);
    }
    
    @isTest
    static void testHandlePostFailure_CustomerNumberNotFound() {
        Case testCase = [SELECT Id, Complaint_Activity_Id__c FROM Case LIMIT 1];
        
        Warranty_Approval__c warrantyApproval = TestDataFactory.createWarrantyApproval('W123456','999999');
        warrantyApproval.Complaint_Activity_Id__c = testCase.Complaint_Activity_Id__c;
        insert warrantyApproval;
        
        List<Warranty_Approval_Line_Item__c> lineItems = TestDataFactory.createWarrantyApprovalLineItem(warrantyApproval.Id);
        
        Map<String, Object> requestJson = new Map<String, Object>();
        requestJson.put('Warranty Approval', warrantyApproval);
        requestJson.put('WarrantyApprovalLineItems', lineItems);
        String requestBody = JSON.serialize(requestJson);
        
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/WarrantyApproval';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        RestContext.response = res;

        ResponseHandler response = AM_WarrantyApprovalController.handlePost();
        Test.stopTest();
        
        assert.areEqual(203, response.statusCode);
        assert.areEqual(AM_Constants.CUSTOMER_NUMBER_NOT_FOUND_ERROR, response.message);
    }
    
    @isTest
    static void testHandlePostFailure_CustomerNumberIsNull() {
        Case testCase = [SELECT Id, Complaint_Activity_Id__c FROM Case LIMIT 1];
        
        
        Warranty_Approval__c warrantyApproval = TestDataFactory.createWarrantyApproval('W123456',null);
        warrantyApproval.Complaint_Activity_Id__c= testCase.Complaint_Activity_Id__c;
        insert warrantyApproval;
        
        
        List<Warranty_Approval_Line_Item__c> lineItems = TestDataFactory.createWarrantyApprovalLineItem(warrantyApproval.Id);
        
        Map<String, Object> requestJson = new Map<String, Object>();
        requestJson.put('Warranty Approval', warrantyApproval);
        requestJson.put('WarrantyApprovalLineItems', lineItems);
        String requestBody = JSON.serialize(requestJson);
        
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/WarrantyApproval';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        RestContext.response = res;

        ResponseHandler response = AM_WarrantyApprovalController.handlePost();
        Test.stopTest();
        
        assert.areEqual(204, response.statusCode);
        assert.areEqual(AM_Constants.CUSTOMER_NUMBER_IS_NULL, response.message);
    }
    
    @isTest
    static void testHandlePostFailure_SaleOrderNumberIsNullOrBlank() {
        Account testAccount = [SELECT Id, SAP_Customer_Number__c FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Case testCase = [SELECT Id, Complaint_Activity_Id__c FROM Case WHERE AccountId = :testAccount.Id LIMIT 1];
        
        
        Warranty_Approval__c warrantyApproval = TestDataFactory.createWarrantyApproval(null, testAccount.SAP_Customer_Number__c);
        insert warrantyApproval;
        
        List<Warranty_Approval_Line_Item__c> lineItems = TestDataFactory.createWarrantyApprovalLineItem(warrantyApproval.Id);
        
        Map<String, Object> requestJson = new Map<String, Object>();
        requestJson.put('Warranty Approval', warrantyApproval);
        requestJson.put('WarrantyApprovalLineItems', lineItems);
        String requestBody = JSON.serialize(requestJson);
        
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/WarrantyApproval';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        RestContext.response = res;

        ResponseHandler response = AM_WarrantyApprovalController.handlePost();
        Test.stopTest();
        
        assert.areEqual(205, response.statusCode);
        assert.areEqual(AM_Constants.SALE_ORDER_NUMBER_IS_NULL_OR_BLANK, response.message);
    }
    @IsTest
    static void testHandlePostCatchBlock() {
        String invalidRequestBody = '{invalidJson}';
		Test.startTest();
        RestRequest req = new RestRequest();
        req.requestUri = '/warrantyApproval';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(invalidRequestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;
		
        ResponseHandler response = AM_WarrantyApprovalController.handlePost();
		Test.stopTest();
        assert.areEqual('Failed', response.status);
        assert.areEqual(404, response.statusCode);
        System.assert(response.message.startsWith('Error: '));
    }
}