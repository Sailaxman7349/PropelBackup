public with sharing class AM_SAP_Customer_CalloutBuilder {
    public Boolean isFreshCall {get;set;}
    public Boolean isRetrialCall {get;set;}
    public Integer fromSequence {get;set;}
    public String requestJSONPayload {get;set;}

    public void execute(Boolean isFreshCall) {
        if(isFreshCall) {
            this.fromSequence = 1;
        }
        else {
            loadFromSequence();
        }
        transform();
    }
    private void transform() {
        requestJSONPayload = requestJSONPayload.replace('CurrencyVal','Currency');
    }
    private void loadFromSequence() {
    }
}