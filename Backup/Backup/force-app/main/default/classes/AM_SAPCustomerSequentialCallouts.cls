public without sharing class AM_SAPCustomerSequentialCallouts {
    public Integer sequenceFrom {get;set;}
    public Account act {get;set;}
    public Boolean isFullCallouts {get;set;}
    public List<AM_SAP_Callout_Log__c> logs {get;set;}
    public AM_SAPCustomerCalloutWrapper.OtherDetailsWrapper otherDetails {get;set;}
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
    public AM_SAPCustomerSequentialCallouts(Map<String, String> configValuesMapParam,
                                            List<AM_SAP_Callout_Log__c> logsParam,
                                            Integer sequenceFromParam,
                                            Account actParam,
                                            Boolean isFullCalloutsParam,
                                            Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMapParam,
                                            AM_SAPCustomerCalloutWrapper.OtherDetailsWrapper otherDetailsParam,
                                            Set<Integer> sequencesParam) {
        this.sequenceFrom = sequenceFromParam;
        this.configValuesMap = configValuesMapParam;
        this.logs = logsParam;
        this.act = actParam;
        this.isFullCallouts = isFullCalloutsParam;
        this.endPointMap = endPointMapParam;
        this.otherDetails = otherDetailsParam;
        this.sequences = sequencesParam;
        loadLoginMetadata();
        loadBasicHeadersMap();


    }
    private void loadBasicHeadersMap() {
        headerMap = new Map<String, String>();
        headerMap.put('Authorization', 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(userName+ ':' + password)));
        headerMap.put('x-csrf-token', 'fetch');
    }

    public void loadLoginMetadata() {
        loggingUniqueIdentifier = String.valueOf(Integer.valueof((Math.random() * 100000)));
        this.loginMetada = this.endPointMap.get(1);
        this.trackFailureLogs = loginMetada.SAP_Endpoint__r.LogFailureCallouts__c;
        this.trackSuccessLogs = loginMetada.SAP_Endpoint__r.LogSuccessfulCallouts__c;
        this.userName = loginMetada.SAP_Endpoint__r.USERNAME__c;
        this.password = loginMetada.SAP_Endpoint__r.PASSWORD__c;
    }
    private void makeParentCallout() {
        AM_SAPCustomerCalloutRequestBuilder builder = new AM_SAPCustomerCalloutRequestBuilder(configValuesMap, act,0,otherDetails);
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
                parentLog = AM_SAPCustomerCalloutHelper.getCustomerCalloutLog(0, loginMetada.LastEndPoint__c, requestJSON, response, act,loggingUniqueIdentifier);
                parentLog.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
                parentLog.ParentExternalId__c = loggingUniqueIdentifier;
                parentLog.isParentLog__c = true;
                logs.add(parentLog);
            } else {
                act.SAP_CustomerCalloutFailed__c = true;
                isLoginCallSuccess = false;
                parentLog = AM_SAPCustomerCalloutHelper.getCustomerCalloutLog(0, loginMetada.LastEndPoint__c, requestJSON, response, act,loggingUniqueIdentifier);
                parentLog.CalloutFailed__c = true;
                parentLog.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
                parentLog.ParentExternalId__c = loggingUniqueIdentifier;
                parentLog.isParentLog__c = true;
            }
        }catch(Exception e) {
            act.SAP_CustomerCalloutFailed__c = true;
            parentLog = AM_SAPCustomerCalloutHelper.getCustomerCalloutLog(0, loginMetada.LastEndPoint__c, requestJSON, NULL, act,loggingUniqueIdentifier);
            parentLog.Name = 'SAP Customer Callout Failed : '+System.now();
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
        makeFullCalloutLifeCycle();
    }
    private void makeFromSequenceCallouts() {
        for(Integer sequence : sequences) {
            SAP_Endpoint_End_URL__mdt endPoint = endPointMap.get(Integer.valueOf(sequence));
            if(endPoint == NULL) {
                return;
            }
            AM_SAPCustomerCalloutRequestBuilder builder = new AM_SAPCustomerCalloutRequestBuilder(configValuesMap, act,sequence,otherDetails);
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
                AM_SAP_Callout_Log__c log = AM_SAPCustomerCalloutHelper.getCustomerCalloutLog(sequence, endPoint.LastEndPoint__c, requestJSON, NULL, act,loggingUniqueIdentifier);
                log.Generic_Exception__c = e.getMessage() + '\n' +
                        e.getStackTraceString() + '\n' +
                        e.getMessage();
                log.Error_Message__c = e.getMessage();
                logs.add(log);
                return;
            }

        }
    }
    private void makeFullCalloutLifeCycle() {

            SAP_Endpoint_End_URL__mdt endPoint = endPointMap.get(Integer.valueOf(1));
            if(endPoint == NULL) {
                return;
            }
            AM_SAPCustomerCalloutRequestBuilder builder = new AM_SAPCustomerCalloutRequestBuilder(configValuesMap, act,1,otherDetails);
            String requestJSON = builder.getRequestJSONPayLoad();
            try {
                Boolean isSuccess = makeCallout(1,
                        headerMap,
                        endPoint,
                        requestJSON);

                if(!isSuccess) {
                    return;
                }
            }catch(Exception e) {
                AM_SAP_Callout_Log__c log = AM_SAPCustomerCalloutHelper.getCustomerCalloutLog(1, endPoint.LastEndPoint__c, requestJSON, NULL, act,loggingUniqueIdentifier);
                log.Generic_Exception__c = e.getMessage() + '\n' +
                        e.getStackTraceString() + '\n' +
                        e.getMessage();
                log.Error_Message__c = e.getMessage();
                logs.add(log);
                return;
            }

        //}
    }
    private Boolean makeCallout(Integer sequence, Map<String,String> headerMap, SAP_Endpoint_End_URL__mdt endPoint, String requestJSON) {
        AM_JSONResponse response;
        response =  AM_REST_Client.performPost(requestJSON, endPoint.LastEndPoint__c, headerMap,NULL);

        if(response.isSuccessful()) {
            act.SAP_CustomerCalloutFailed__c = false;
            if(endPoint.SAP_Endpoint__r.LogSuccessfulCallouts__c) {
                logs.add(AM_SAPCustomerCalloutHelper.getCustomerCalloutLog(sequence, endPoint.LastEndPoint__c, requestJSON, response, act,loggingUniqueIdentifier));
            }
            return true;
        }
        else {
            act.SAP_CustomerCalloutFailed__c = true;
            if(endPoint.SAP_Endpoint__r.LogFailureCallouts__c) {
                logs.add(AM_SAPCustomerCalloutHelper.getCustomerCalloutLog(sequence, endPoint.LastEndPoint__c, requestJSON, response, act,loggingUniqueIdentifier));
            }
            return false;
        }
    }
}