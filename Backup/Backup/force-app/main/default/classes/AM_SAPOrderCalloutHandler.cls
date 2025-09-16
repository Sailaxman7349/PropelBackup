public without sharing  class AM_SAPOrderCalloutHandler {
    public String environment {get;set;}
    public Integer sequenceFrom {get;set;}
    public Order orderRec {get;set;}
    public Boolean isFullCallouts {get;set;}
    public List<AM_SAP_Callout_Log__c> logs {get;set;}
    public Map<String, String> configValuesMap {get;set;}
    public Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMap {get;set;}
    public Set<Integer> sequences {get;set;}
    public AM_SAPOrderCalloutHandler(Map<String, String> configValuesMapParam ,
            Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMapParam,
            List<AM_SAP_Callout_Log__c> logsParam,
            Integer sequenceFromParam,
            Order orderRecParam,
            Boolean isFullCalloutsParam,
            Set<Integer> sequencesParam){
        this.sequenceFrom = sequenceFromParam;
        this.configValuesMap = configValuesMapParam;
        this.endPointMap = endPointMapParam;
        this.logs = logsParam;
        this.orderRec = orderRecParam;
        this.isFullCallouts = isFullCalloutsParam;
        this.sequences = sequencesParam;
    }
    public void execute() {
        AM_SAPOrderSequentialCallouts callouts =
                new AM_SAPOrderSequentialCallouts(configValuesMap, logs,
                        sequenceFrom,
                        orderRec,
                        isFullCallouts,
                        endPointMap, sequences);
        callouts.execute();
   }
}