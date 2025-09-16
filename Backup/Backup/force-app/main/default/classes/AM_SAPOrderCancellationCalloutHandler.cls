public class AM_SAPOrderCancellationCalloutHandler {
    public Order orderRec {get;set;}
    public List<AM_SAP_Callout_Log__c> logs {get;set;}
    public Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMap {get;set;}
    public Map<String, String> configValuesMap {get;set;}
    public SAP_Endpoint_End_URL__mdt loginMetada {get;set;}
    public Map<String,String> headerMap {get;set;}
    private String userName;
    private String password;

    public AM_SAPOrderCancellationCalloutHandler(List<AM_SAP_Callout_Log__c> logsParam,
                                                 Order orderRecParam,
                                                 Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMapParam) {
        this.logs = logsParam;
        this.orderRec = orderRecParam;
        this.endPointMap = endPointMapParam;
        loadLoginMetadata();
        loadBasicHeadersMap();

    }
    private void loadBasicHeadersMap() {
        headerMap = new Map<String, String>();
        headerMap.put('Authorization', 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(userName+ ':' + password)));
        headerMap.put('x-csrf-token', 'fetch');
    }
    public void loadLoginMetadata() {
        this.loginMetada = this.endPointMap.get(0);
        this.userName = loginMetada.SAP_Endpoint__r.USERNAME__c;
        this.password = loginMetada.SAP_Endpoint__r.PASSWORD__c;
    }
    public void execute() {
        AM_SAPOrderCancellationWrapper wrapper = new AM_SAPOrderCancellationWrapper(orderRec);
        String requestJSON = wrapper.getJSONString();

        AM_JSONResponse response;
        response =  AM_REST_Client.performPost(requestJSON, loginMetada.LastEndPoint__c, headerMap,NULL);
        if(response.isSuccessful()) {
            if(loginMetada.SAP_Endpoint__r.LogSuccessfulCallouts__c) {
                logs.add(AM_SAPCustomerCalloutHelper.getOrderLostCalloutLog(loginMetada.LastEndPoint__c, requestJSON, response, orderRec));
            }
        }
        else {
            if(loginMetada.SAP_Endpoint__r.LogFailureCallouts__c) {
                logs.add(AM_SAPCustomerCalloutHelper.getOrderLostCalloutLog(loginMetada.LastEndPoint__c, requestJSON, response, orderRec));
            }
        }
    }
}