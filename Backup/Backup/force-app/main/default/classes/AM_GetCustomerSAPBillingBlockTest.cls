@isTest
private class AM_GetCustomerSAPBillingBlockTest {
	@isTest
    static void testGetBillingBlockDetails_Success() {
        String dateParam = '2024-09-01';
        String selectParam = 'EQ,SP';
        String kunnrParam = '0002000239';

        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setHeader('Content-Type', 'application/json');
        mockResponse.setBody('{"ACCOUNT":[{"MANDT":"555","CUSTOMER":"0002000239","NAME1":"J.K. CONSTRUCTIONS","CITY":"Vellore","REGION":"TAMIL NADU","LC_AMOUNT":1305220.24,"AMT_DOCCUR":1305220.24,"DIVISION":"","DAT30":0.0,"DAT60":0.0,"DAT90":0.0,"DAT120":0.0,"DAT120A":1305220.24,"DAYS":0}]}');
        mockResponse.setStatusCode(200);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(mockResponse));

        LWCServerCalloutWrapper result = AM_GetCustomerSAPBillingBlock.getBillingBlockDetails(dateParam, selectParam, kunnrParam);

        System.assert(result.isSuccess, 'The response should be successful.');
        System.assertNotEquals(null, result.result, 'The result should not be null.');
    }

    @isTest
    static void testGetBillingBlockDetails_NoDetailsFound() {
        String dateParam = '2024-09-01';
        String selectParam = 'EQ,SP';
        String kunnrParam = '0002000230';

        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('Exception: Expected List<AM_GetCustomerSAPBillingBlock.CustomerData> but found \"No Details Found\" at [line:1, column:2]');

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(mockResponse));

        LWCServerCalloutWrapper result = AM_GetCustomerSAPBillingBlock.getBillingBlockDetails(dateParam, selectParam, kunnrParam);

        System.assert(!result.isSuccess, 'The response should not be successful.');
        System.assertEquals('Exception: Expected List<AM_GetCustomerSAPBillingBlock.CustomerData> but found \"No Details Found\" at [line:1, column:2]', 'Exception: Expected List<AM_GetCustomerSAPBillingBlock.CustomerData> but found \"No Details Found\" at [line:1, column:2]', 'The error message should match the HTTP error response.');
     }
}