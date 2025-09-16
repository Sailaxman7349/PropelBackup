global class AM_SAPCalloutRetryBatchNew implements Database.Batchable<sObject>,Database.Stateful, Database.AllowsCallouts {
    public List<AM_SAP_Callout_Log__c> updatedLogs { get;set; }
    public Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMap {get;set;}
    public Set<Order> orderList {get;set;}
    public Set<Account> accList {get;set;}
    public Map<String,String> headerMap {get;set;}

    global Database.QueryLocator start(Database.BatchableContext BC) {

        return Database.getQueryLocator([ SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                                                            CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id
                                                    FROM AM_SAP_Callout_Log__c
                                                    WHERE CalloutFailed__c = true
                AND CalloutCount__c < 15 ORDER BY CreatedDate DESC Limit 4000 ]);

    }

    private void loadEndPointMap() {
        String environment = System.Label.SAP_Environment;
        if(endPointMap == NULL) {
            endPointMap = AM_SAPCustomerCalloutHelper.getEndpointMap('Customer', environment);
        }
    }

    global void execute(Database.BatchableContext BC, List<AM_SAP_Callout_Log__c> logs) {
        loadEndPointMap();
        fetchCredentials();
        updatedLogs = updatedLogs == NULL ? new List<AM_SAP_Callout_Log__c>(): updatedLogs;
        orderList = orderList == NULL ? new Set<Order>(): orderList;
        accList = accList == NULL ? new Set<Account>() : accList;

        for(AM_SAP_Callout_Log__c log : logs) {
            AM_JSONResponse response = AM_REST_Client.performPost(log.RequestJSON__c,log.EndPoint__c , headerMap,log.RequestJSON__c);
            if(response.isSuccessful()) {
                log.CalloutFailed__c = false;
                log.Successful__c = true;
                //log.CalloutCount__c = log.CalloutCount__c == NULL ? 1 : log.CalloutCount__c + 1;
            } else {
                log.CalloutFailed__c = true;
                log.Successful__c = false;
                //log.CalloutCount__c = log.CalloutCount__c == NULL ? 1 : log.CalloutCount__c + 1;
            }

            if(response!= NULL) {
                log.ResponseJSON__c = response.getBody();
                log.Status__c = response.getStatus();
                log.Successful__c = response.isSuccessful();
            }
            if(log.Order__c != NULL && response.isSuccessful()) {
                Object parsedResponse = JSON.deserializeUntyped(response.getBody());
                Order updatedOrder = new Order(Id = log.Order__c);
                if (parsedResponse instanceof List<Object>) {
                    List<Object> responseList = (List<Object>)parsedResponse;
                    if (!responseList.isEmpty()) {
                        Map<String, Object> jsonResponse = (Map<String, Object>)responseList[0];
                        AM_SAPCustomerCalloutHelper.handleOrderResponse(jsonResponse, log, updatedOrder);
                    }
                } else if (parsedResponse instanceof Map<String, Object>) {
                    Map<String, Object> errorResponse = (Map<String, Object>) parsedResponse;
                    AM_SAPCustomerCalloutHelper.handleOrderResponse(errorResponse, log,  updatedOrder);
                }
                orderList.add(updatedOrder);
            }
            if(log.Account__c != NULL && response.isSuccessful()) {
                try {
                    Object parsedResponse = JSON.deserializeUntyped(response.getBody());
                    Account act = new Account(Id = log.Account__c);
                    if (parsedResponse instanceof List<Object>) {
                        List<Object> responseList = (List<Object>)parsedResponse;
                        if (!responseList.isEmpty()) {
                            Map<String, Object> jsonResponse = (Map<String, Object>)responseList[0];
                            AM_SAPCustomerCalloutHelper.handleCustomerResponse(jsonResponse, log, act);
                        }
                    } else if (parsedResponse instanceof Map<String, Object>) {
                        Map<String, Object> errorResponse = (Map<String, Object>)parsedResponse;
                        AM_SAPCustomerCalloutHelper.handleCustomerResponse(errorResponse, log, act);
                    }
                    accList.add(act);
                } catch (Exception e) {
                    log.Successful__c = false;
                    log.Error_Message__c = 'Failed to parse response: ' + e.getMessage();
                }

            }
            updatedLogs.add(log);

        }

    }

    private void fetchCredentials() {
        SAP_Endpoint_End_URL__mdt loginMetada = endPointMap.get(1);
        String userName = loginMetada.SAP_Endpoint__r.USERNAME__c;
        String password = loginMetada.SAP_Endpoint__r.PASSWORD__c;
        headerMap = new Map<String, String>();
        headerMap.put('Authorization', 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(userName+ ':' + password)));
        headerMap.put('x-csrf-token', 'fetch');
    }

    global void finish(Database.BatchableContext BC) {
        if(updatedLogs!= NULL && !updatedLogs.isEmpty()) {
            update updatedLogs;
        }
        if(orderList!= NULL && !orderList.isEmpty()) {
            update new List<Order>(orderList);
        }
        if(accList != NULL && !accList.isEmpty()) {
            update new List<Account>(accList);
        }
    }

}