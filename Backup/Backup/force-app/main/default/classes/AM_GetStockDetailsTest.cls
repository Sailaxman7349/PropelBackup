@isTest
private class AM_GetStockDetailsTest {

    @isTest
    static void testGetMaterialStock_Success() {
        List<String> matnrList = new List<String>{'2ALAMS0500500406'};
        String plant = '1000';
        List<String> slocList = new List<String>{'1404'};

        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setHeader('Content-Type', 'application/json');
        mockResponse.setBody('{"STOCK":[{"WERKS":"1000","MATNR":"2ALAMS0500500406","SLOC":"1404","BATCH":"","UNRESSTK":0.0,"QLTSTK":0.0,"TRASTK":0.0,"BLKSTK":0.0,"BLKSTKRET":0.0}]}');
        mockResponse.setStatusCode(200);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(mockResponse));

        LWCServerCalloutWrapper result = AM_GetStockDetails.getMaterialStock(matnrList, plant, slocList);

        System.assert(result.isSuccess, 'The response should be successful.');
        System.assertNotEquals(null, result.result, 'The result should not be null.');
    }

    @isTest
    static void testGetMaterialStock_NoDetailsFound() {
        List<String> matnrList = new List<String>{'2ALAMS0500500406'};
        String plant = '1000';
        List<String> slocList = new List<String>{'1700'};

        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('Exception: Expected List<AM_GetStockDetails.StockRecord> but found "No Details Found" at [line:1, column:2]');

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(mockResponse));

        LWCServerCalloutWrapper result = AM_GetStockDetails.getMaterialStock(matnrList, plant, slocList);

        System.assert(!result.isSuccess, 'The response should not be successful.');
    }
}