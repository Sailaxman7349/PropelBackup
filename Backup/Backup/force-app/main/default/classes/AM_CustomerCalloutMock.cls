@IsTest
public without sharing class AM_CustomerCalloutMock implements HttpCalloutMock {
    public Boolean isFailure {get;set;}

    public AM_CustomerCalloutMock() {
        this(false);
    }
    public AM_CustomerCalloutMock(Boolean isFailureParam) {
        this.isFailure = isFailureParam;
    }
    public HttpResponse respond(HttpRequest req) {
        HttpResponse res = new HttpResponse();
        String endpoint = req.getEndpoint();
        if(this.isFailure) {
            res.setBody('{"status": "error", "message": "Invalid endpoint"}');
            res.setStatusCode(404);
            res.setHeader('Content-Type', 'application/json');
            return res;
        }

        // Customize the response based on the endpoint
        if (endpoint.contains('Login')) {
            res.setBody('{\n' +
                    '   "odata.metadata" : "https://apiemeraldsap.link:50000/b1s/v1/$metadata#B1Sessions/@Element",\n' +
                    '   "SessionId" : "681a770e-b534-11ee-8000-02a4a9d2d03c",\n' +
                    '   "Version" : "1000141",\n' +
                    '   "SessionTimeout" : 30\n' +
                    '}');
            res.setStatusCode(200);
        } else if (endpoint.contains('ZAPI_BP_SRV_01/?$format=json')) {
            res.setBody('{"d":{"EntitySets":["BP_Customer_Tax_IndicatorSet","BP_Customer_Master_DataSet",' +
                    '"BP_Customer_Master_Partner_functionSet","BP_Customer_Master_Sales_DataSet","BP_AddressSet",' +
                    '"Master_DataSet","BP_RoleSet","BP_titleSet","BP_GST_NumberSet","BP_EmailSet"]}}');
            res.setStatusCode(201);
        } else if (endpoint.contains('ZAPI_BP_SRV_01')) {
            res.setBody('');
            res.setStatusCode(201);
        } else {
            res.setBody('{"status": "error", "message": "Invalid endpoint"}');
            res.setStatusCode(404);
        }
        res.setHeader('Content-Type', 'application/json');
        return res;
    }
}