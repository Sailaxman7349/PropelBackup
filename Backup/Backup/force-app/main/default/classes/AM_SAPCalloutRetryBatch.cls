global class AM_SAPCalloutRetryBatch implements Database.Batchable<sObject>,Database.Stateful, Database.AllowsCallouts {
    public List<AM_SAP_Callout_Log__c> updatedLogs { get;set; }
    public Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMap {get;set;}
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([ SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                                                    CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id,
                                                    (SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                                                     CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id FROM AM_SAP_Callout_Logs__r)
                                            FROM AM_SAP_Callout_Log__c
                                            WHERE CalloutFailed__c = true
                                            AND Sequence__c = 0
                                            AND CalloutCount__c < 15 ]);

    }
    private void loadEndPointMap() {
        String environment = System.Label.SAP_Environment;
        if(endPointMap == NULL) {
            endPointMap = AM_SAPCustomerCalloutHelper.getEndpointMap('Customer', environment);
        }
    }
    global void execute(Database.BatchableContext BC, List<AM_SAP_Callout_Log__c> logs) {
        updatedLogs = updatedLogs == NULL ? new List<AM_SAP_Callout_Log__c>(): updatedLogs;
        loadEndPointMap();
            for(AM_SAP_Callout_Log__c log : logs) {
                AM_SAPCalloutRetryBatchHandler handler = new AM_SAPCalloutRetryBatchHandler(log,updatedLogs, endPointMap);
                handler.execute();
            }
    }
    global void finish(Database.BatchableContext BC) {
        if(updatedLogs!= NULL && !updatedLogs.isEmpty()) {
            update updatedLogs;
        }
    }
}