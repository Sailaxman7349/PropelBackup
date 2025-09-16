public without sharing class AM_SAPOrderSequentialCallouts {
    public Integer sequenceFrom {get;set;}
    public Order orderRec {get;set;}
    public Boolean isFullCallouts {get;set;}
    public List<AM_SAP_Callout_Log__c> logs {get;set;}
    public Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMap {get;set;}
    public Map<String, String> configValuesMap {get;set;}
    public SAP_Endpoint_End_URL__mdt loginMetada {get;set;}
    public AM_SAP_Callout_Log__c parentLog {get;set;}
    public Boolean trackSuccessLogs {get;set;}
    public Boolean trackFailureLogs {get;set;}
    public Map<String,String> headerMap {get;set;}
    private String userName;
    private String password;
    private String loggingUniqueIdentifier {get;set;}
    private Boolean isLoginCallSuccess {get;set;}
    public Set<Integer> sequences {get;set;}
    public AM_SAPOrderSequentialCallouts(Map<String, String> configValuesMapParam,
            List<AM_SAP_Callout_Log__c> logsParam,
            Integer sequenceFromParam,
            Order orderRecParam,
            Boolean isFullCalloutsParam,
            Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMapParam,
            Set<Integer> sequencesParam) {
        this.sequenceFrom = sequenceFromParam;
        this.configValuesMap = configValuesMapParam;
        this.logs = logsParam;
        this.orderRec = orderRecParam;
        this.isFullCallouts = isFullCalloutsParam;
        this.endPointMap = endPointMapParam;
        this.sequences = sequencesParam;
        loadLoginMetadata();
        loadBasicHeadersMap();
        makeParentCallout();
    }
    private void loadBasicHeadersMap() {
        headerMap = new Map<String, String>();
        headerMap.put('Authorization', 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(userName+ ':' + password)));
        headerMap.put('x-csrf-token', 'fetch');
    }
    public void loadLoginMetadata() {
        loggingUniqueIdentifier = String.valueOf(Integer.valueof((Math.random() * 100000)));
        this.loginMetada = this.endPointMap.get(0);
        this.trackFailureLogs = loginMetada.SAP_Endpoint__r.LogFailureCallouts__c;
        this.trackSuccessLogs = loginMetada.SAP_Endpoint__r.LogSuccessfulCallouts__c;
        this.userName = loginMetada.SAP_Endpoint__r.USERNAME__c;
        this.password = loginMetada.SAP_Endpoint__r.PASSWORD__c;
    }
    private void makeParentCallout() {
        AM_SAPOrderCalloutRequestBuilder builder = new AM_SAPOrderCalloutRequestBuilder(configValuesMap, orderRec,0);
        String requestJSON = builder.getRequestJSONPayLoad();
        try {
            AM_JSONResponse response = AM_REST_Client.performGet(loginMetada.LastEndPoint__c, headerMap,requestJSON);
            if(response.isSuccessful()) {
                String xCSRFTokenValue = response.getHeader('x-csrf-token');
                String cookieValue = response.getHeader('set-cookie');
                if(Test.isRunningTest()) {
                    cookieValue = 'TEst Cokie';
                    xCSRFTokenValue = 'Sample XYZ value';
                }
                this.headerMap.put('cookie',cookieValue);
                this.headerMap.put('x-csrf-token', xCSRFTokenValue);
                this.headerMap.put('Content-Type', 'application/json');
                isLoginCallSuccess = true;
                parentLog.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
                parentLog.ParentExternalId__c = loggingUniqueIdentifier;
                parentLog.isParentLog__c = true;
                logs.add(parentLog);
            } else {
                orderRec.SAP_OrderCalloutFailed__c = true;
                isLoginCallSuccess = false;
                parentLog.CalloutFailed__c = true;
                parentLog.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
                parentLog.ParentExternalId__c = loggingUniqueIdentifier;
                parentLog.isParentLog__c = true;
            }
        }catch(Exception e) {
            orderRec.SAP_OrderCalloutFailed__c = true;
            parentLog.Name = 'SAP Order Callout Failed : '+System.now();
            parentLog.CalloutFailed__c = true;
            parentLog.isParentLog__c = true;
            parentLog.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
            parentLog.ParentExternalId__c = loggingUniqueIdentifier;
            parentLog.Generic_Exception__c = e.getMessage() + '\n' +
                    e.getStackTraceString() + '\n' +
                    e.getMessage();
            parentLog.Error_Message__c = e.getMessage();
            logs.add(parentLog);
        }
    }
    public void execute() {
        if(this.isFullCallouts) {
            makeFullCalloutLifeCycle();
        }else {
            makeFromSequenceCallouts();
        }
    }
    private void makeFromSequenceCallouts() {
    }
    private void makeFullCalloutLifeCycle() {

        for(Integer sequence = 1;sequence < endPointMap.keySet().size();sequence++) {
            SAP_Endpoint_End_URL__mdt endPoint = endPointMap.get(Integer.valueOf(sequence));
            if(endPoint == NULL) {
                return;
            }
            AM_SAPOrderCalloutRequestBuilder builder = new AM_SAPOrderCalloutRequestBuilder(configValuesMap, orderRec,sequence);
            String requestJSON = builder.getRequestJSONPayLoad();
            try {
                Boolean isSuccess = makeCallout(sequence,
                        headerMap,
                        endPoint,
                        requestJSON);

                if(!isSuccess) {
                    return;
                }
            }catch(Exception e) {
                return;
            }

        }
    }
    private Boolean makeCallout(Integer sequence, Map<String,String> headerMap, SAP_Endpoint_End_URL__mdt endPoint, String requestJSON) {
        AM_JSONResponse response;
        response =  AM_REST_Client.performPost(requestJSON, endPoint.LastEndPoint__c, headerMap,NULL);

        if(response.isSuccessful()) {
            orderRec.SAP_OrderCalloutFailed__c = false;
            if(endPoint.SAP_Endpoint__r.LogSuccessfulCallouts__c) {
            }
            return true;
        }
        else {
            orderRec.SAP_OrderCalloutFailed__c = true;
            if(endPoint.SAP_Endpoint__r.LogFailureCallouts__c) {
            }
            return false;
        }
    }
}