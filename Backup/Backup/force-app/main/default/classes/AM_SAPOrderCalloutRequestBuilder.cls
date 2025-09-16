public without sharing class AM_SAPOrderCalloutRequestBuilder {
    public AM_SAPOrderCalloutWrapper requestWrapper{get;set;}
    public Integer sequence {get;set;}
    public Order OrderObj {get;set;}
    public String requestJSONPayload {get;set;}
    public Map<String, String> configValuesMap {get;set;}

    public AM_SAPOrderCalloutRequestBuilder(Map<String, String> configValuesMapParam, Order OrderObjParam, Integer sequence) {
        this.configValuesMap = configValuesMapParam;
        this.sequence = sequence;
        this.OrderObj = OrderObjParam;
        requestWrapper = new AM_SAPOrderCalloutWrapper(configValuesMapParam,OrderObj, sequence);

        this.requestJSONPayload = JSON.serializePretty(requestWrapper, true);
        transform();
    }
    public void transform() {
        this.requestJSONPayload = requestJSONPayload.replace('CURRENCYval','CURRENCY');
    }
    public String getRequestJSONPayLoad() {
        return this.requestJSONPayload;
    }
}