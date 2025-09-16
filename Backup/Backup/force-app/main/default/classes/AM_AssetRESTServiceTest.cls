@IsTest
private class AM_AssetRESTServiceTest {
    @TestSetup
    static void setupTestData() {
	Account acc = new Account(
            Name = 'Test Account',
            Type = 'Existing Customer'
        );
        insert acc;
        Asset testAsset = new Asset(
            Name = 'Test Asset',
            AccountId = acc.Id,
            Machine_Type__c = 'AIR CLASSIFIER',
            Machine_Model__c = 'AVAC100',
            SerialNumber = '2345555'
        );
        insert testAsset;
    }

    @IsTest
    static void testDoGet_Success() {
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        req.requestURI = '/services/apexrest/assetDetails/';
        req.addParameter('machineType', 'AIR CLASSIFIER');
        req.addParameter('machineModel', 'AVAC100');
        req.addParameter('serialNumber', '2345555');
        RestContext.request = req;
        
        RestResponse res = new RestResponse();
        RestContext.response = res;
        
        ResponseHandler response = AM_AssetRESTService.doGet();

        System.assertEquals(AM_Constants.RESPONSE_CODE_200, response.status);
        System.assertEquals(AM_Constants.RESPONSE_CODE_200_I, response.statusCode);
        System.assertEquals('Test Asset', response.assets[0].Name);
        System.assertEquals('Test Account', response.assets[0].Customer_Name__c);
    }

    @IsTest
    static void testDoGet_MissingParams() {
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        req.requestURI = '/services/apexrest/assetDetails/';
        req.addParameter('machineType', 'Type1');
        RestContext.request = req;
        
        RestResponse res = new RestResponse();
        RestContext.response = res;

        ResponseHandler response = AM_AssetRESTService.doGet();

        System.assertEquals(AM_Constants.RESPONSE_CODE_400, response.status);
        System.assertEquals(AM_Constants.RESPONSE_CODE_400_I, response.statusCode);
    }

    @IsTest
    static void testDoGet_NoRecordsFound() {
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        req.requestURI = '/services/apexrest/assetDetails/';
        req.addParameter('machineType', 'NonExistingType');
        req.addParameter('machineModel', 'NonExistingModel');
        req.addParameter('serialNumber', 'NonExistingSerial');
        RestContext.request = req;
        
        RestResponse res = new RestResponse();
        RestContext.response = res;

        ResponseHandler response = AM_AssetRESTService.doGet();

        System.assertEquals(AM_Constants.RESPONSE_CODE_404, response.status);
        System.assertEquals(AM_Constants.RESPONSE_CODE_404_I, response.statusCode);
    }
}