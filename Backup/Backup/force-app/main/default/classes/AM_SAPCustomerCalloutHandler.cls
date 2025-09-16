public without sharing  class AM_SAPCustomerCalloutHandler {
    public String environment {get;set;}
    public Integer sequenceFrom {get;set;}
    public Account act {get;set;}
    public Boolean isFullCallouts {get;set;}
    public List<AM_SAP_Callout_Log__c> logs {get;set;}
    public Map<String, String> configValuesMap {get;set;}
    public AM_SAPCustomerCalloutWrapper.OtherDetailsWrapper otherDetails {get;set;}
    public Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMap {get;set;}
    public Set<Integer> sequences {get;set;}
    public AM_SAPCustomerCalloutHandler(Map<String, String> configValuesMapParam ,
                                        Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMapParam,
                                        List<AM_SAP_Callout_Log__c> logsParam,
                                        Integer sequenceFromParam,
                                        Account actParam,
                                        Boolean isFullCalloutsParam,
                                        Set<Integer> sequencesParam){
        this.sequenceFrom = sequenceFromParam;
        this.configValuesMap = configValuesMapParam;
        this.endPointMap = endPointMapParam;
        this.logs = logsParam;
        this.act = actParam;
        this.sequences = sequencesParam;
        this.isFullCallouts = isFullCalloutsParam;
        loadOtherDetails();
    }
    public void execute() {
        AM_SAPCustomerSequentialCallouts callouts =
                new AM_SAPCustomerSequentialCallouts(configValuesMap, logs,
                                                     sequenceFrom,
                                                     act,
                                                     isFullCallouts,
                                                     endPointMap,
                                                     otherDetails, sequences);
        callouts.execute();
        if(String.isEmpty(act.SAP_Customer_Number__c)) {
        }
   }
    private void loadOtherDetails() {
        otherDetails = new AM_SAPCustomerCalloutWrapper.OtherDetailsWrapper();
        otherDetails.Customer = act.SAP_Customer_Number__c;
        otherDetails.Client = '555';
    }
}