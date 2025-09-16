public without sharing  class AM_SAPCustomerCalloutRequestBuilder {
    public AM_SAPCustomerCalloutWrapper requestWrapper{get;set;}
    public Integer sequence {get;set;}
    public Account act {get;set;}
    public AM_SAPCustomerCalloutWrapper.OtherDetailsWrapper otherDetails {get;set;}
    public String requestJSONPayload {get;set;}
    public Map<String, String> configValuesMap {get;set;}

    public AM_SAPCustomerCalloutRequestBuilder(Map<String, String> configValuesMapParam, Account actParam, Integer sequence,AM_SAPCustomerCalloutWrapper.OtherDetailsWrapper otherDetailsParam) {
        this.configValuesMap = configValuesMapParam;
        this.sequence = sequence;
        this.otherDetails = otherDetailsParam;
        this.act = actParam;
        requestWrapper = new AM_SAPCustomerCalloutWrapper(configValuesMap, act, sequence, otherDetails);

        this.requestJSONPayload = JSON.serializePretty(requestWrapper, true);
        transform();
    }
    public void transform() {
        this.requestJSONPayload = requestJSONPayload.replace('CurrencyVal','Currency');
    }
    public String getRequestJSONPayLoad() {
        return this.requestJSONPayload;
    }
}