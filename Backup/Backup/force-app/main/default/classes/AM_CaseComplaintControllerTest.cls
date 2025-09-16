@isTest
public with sharing class AM_CaseComplaintControllerTest {

    @TestSetup
    static void setup() {
        Account testAccount = TestDataFactory.buildAccount('Test Account');
        insert testAccount;
        
        // Create a test asset related to the account
        Asset testAsset = new Asset(
            Name = 'Test Asset',
            CurrencyIsoCode = 'INR',
            AccountId = testAccount.Id
        );
        insert testAsset;
    }
    
    @isTest
    static void testCaseComplaintHandler_success() {
        // Retrieve the inserted test asset
        Asset testAsset = [SELECT Id FROM Asset LIMIT 1];
        
        // Prepare the request body with valid data
        
        Map<String, Object> complaintData = new Map<String, Object>{
            'AssetId' => testAsset.Id,
            'Complaint_Date_Time__c' => '2024-10-15T15:45:00.000Z',
            'Service_type__c' => 'Service',
            'Voice_of_Customer__c' => 'Customer complaint description'
        };
        
        
        // Convert the requestBody map to a JSON string
        String jsonRequestBody = JSON.serialize(complaintData);
        
        // Mock response
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/CaseComplaint/';
        req.httpMethod = 'POST';
        
        // Set the request body as a Blob, converting from the JSON string
        req.requestBody = Blob.valueOf(jsonRequestBody);
        RestContext.request = req;
        
        RestResponse res = new RestResponse();
        RestContext.response = res;
        
        
        Test.startTest();
        
        // Call the handler's POST method
        ResponseHandler response = AM_CaseComplaintController.handlePost();
        
        Test.stopTest();

        // Validate the success case
        Assert.areEqual(200, response.statusCode);
        Assert.areEqual(AM_Constants.SUCCESS_STATUS, response.status);
        Assert.areNotEqual(null, response.salesforceId, 'Complaint Case ID should not be null');
    }
    
    @isTest
    static void testCaseComplaintHandler_assetNotFound() {

        Asset testAsset = [SELECT Id FROM Asset LIMIT 1];
        // Prepare test data with a non-existing AssetID
        
        Map<String, Object> complaintData = new Map<String, Object>{
            'AssetId' => '',
            'Complaint_Date_Time__c' => '2024-07-01',
            'Service_type__c' => 'Service',
            'Voice_of_Customer__c' => 'Customer complaint description'
        };
        
        // Convert the requestBody map to a JSON string
        String jsonRequestBody = JSON.serialize(complaintData);
        
        // Mock response
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/CaseComplaint/';
        req.httpMethod = 'POST';
        
        // Set the request body as a Blob, converting from the JSON string
        req.requestBody = Blob.valueOf(jsonRequestBody);
        RestContext.request = req;
        
        RestResponse res = new RestResponse();
        RestContext.response = res;
        
        Test.startTest();  
        
        // Call the handler's POST method
        ResponseHandler response = AM_CaseComplaintController.handlePost();
        
        Test.stopTest();
        
        // Validate the failure case for Asset not found
        Assert.areEqual(202, response.statusCode);
        Assert.areEqual(AM_Constants.FAILURE_STATUS, response.status);
    }



    @isTest
    static void testCaseComplaintHandler_missingRequiredFields() {
        // Prepare request with missing fields (e.g., AssetId is missing)
        Asset testAsset = [SELECT Id FROM Asset LIMIT 1];

        
        Map<String, Object> complaintData = new Map<String, Object>{
            'AssetId' => testAsset.Id,
            'Service_type__c' => 'Service',
            'Voice_of_Customer__c' => 'Customer complaint description'
        };
        
        
        // Convert the requestBody map to a JSON string
        String jsonRequestBody = JSON.serialize(complaintData);
        
        // Mock response
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/CaseComplaint/';
        req.httpMethod = 'POST';
        
        // Set the request body as a Blob, converting from the JSON string
        req.requestBody = Blob.valueOf(jsonRequestBody);
        RestContext.request = req;
        
        RestResponse res = new RestResponse();
        RestContext.response = res;
        Test.startTest();  
        
        // Call the handler's POST method
        ResponseHandler response = AM_CaseComplaintController.handlePost();
        
        Test.stopTest();
        
        // Validate the failure case for missing required fields
        Assert.areEqual(202, response.statusCode);
        Assert.areEqual(AM_Constants.FAILURE_STATUS, response.status);
    }

    @isTest
    static void testCaseComplaintHandler_invalidDateTime() {
        // Prepare request with missing fields (e.g., AssetId is missing)
        Asset testAsset = [SELECT Id FROM Asset LIMIT 1];

        
        Map<String, Object> complaintData = new Map<String, Object>{
            'AssetId' => testAsset.Id,
            'Complaint_Date_Time__c' => '2024-10-15',
            'Service_type__c' => 'Service',
            'Voice_of_Customer__c' => 'Customer complaint description'
        };
        
        
        // Convert the requestBody map to a JSON string
        String jsonRequestBody = JSON.serialize(complaintData);
        
        // Mock response
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/CaseComplaint/';
        req.httpMethod = 'POST';
        
        // Set the request body as a Blob, converting from the JSON string
        req.requestBody = Blob.valueOf(jsonRequestBody);
        RestContext.request = req;
        
        RestResponse res = new RestResponse();
        RestContext.response = res;
        Test.startTest();  
        
        // Call the handler's POST method
        ResponseHandler response = AM_CaseComplaintController.handlePost();
        
        Test.stopTest();
        
        // Validate the failure case for missing required fields
        Assert.areEqual(202, response.statusCode);
        Assert.areEqual(AM_Constants.FAILURE_STATUS, response.status);
    }
}