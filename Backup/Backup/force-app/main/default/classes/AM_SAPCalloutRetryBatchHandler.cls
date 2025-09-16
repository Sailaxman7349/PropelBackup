public without sharing class AM_SAPCalloutRetryBatchHandler {
    public AM_SAP_Callout_Log__c parentLog {get;set;}
    public List<AM_SAP_Callout_Log__c> childLogs {get;set;}
    public List<AM_SAP_Callout_Log__c> updatedLogs {get;set;}
    public String userName {get;set;}
    public String password {get;set;}
    public Map<String,String> headerMap {get;set;}
    public Boolean isLoginCallSuccess {get;set;}
    public Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMap {get;set;}

    public AM_SAPCalloutRetryBatchHandler(AM_SAP_Callout_Log__c parentLogParam,
            List<AM_SAP_Callout_Log__c> updatedLogsParam,
            Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMapParam) {
        this.parentLog = parentLogParam;
        this.childLogs = parentLogParam.AM_SAP_Callout_Logs__r;
        this.updatedLogs = updatedLogsParam;
        this.endPointMap = endPointMapParam;
        fetchCredentials();
       //.. makeParentCallout();
    }
    public void execute() {
        //..if(!this.isLoginCallSuccess) {
        //..    return;
        //..}
        for(AM_SAP_Callout_Log__c log : this.childLogs) {
            Boolean isSuccess = makeCalloutForLog(log);
            updatedLogs.add(log);
            if(!isSuccess) {
                break;
            }
        }
        updatedLogs.add(parentLog);
    }
    private void fetchCredentials() {
        //// Gen Environment
        SAP_Endpoint_End_URL__mdt loginMetada = endPointMap.get(1);
        this.userName = loginMetada.SAP_Endpoint__r.USERNAME__c;
        this.password = loginMetada.SAP_Endpoint__r.PASSWORD__c;
        headerMap = new Map<String, String>();
        headerMap.put('Authorization', 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(userName+ ':' + password)));
        headerMap.put('x-csrf-token', 'fetch');

    }
    private Boolean makeCalloutForLog(AM_SAP_Callout_Log__c log) {
        try {
            AM_JSONResponse response = AM_REST_Client.performPost(log.RequestJSON__c,log.EndPoint__c , headerMap,log.RequestJSON__c);
            if(response.isSuccessful()) {
                parentLog.CalloutFailed__c = false;
                log.CalloutFailed__c = false;
                log.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
            } else {
                parentLog.CalloutFailed__c = true;
                log.CalloutFailed__c = true;
                log.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;

            }
            if(response!= NULL) {
                log.ResponseJSON__c = response.getBody();
                log.Status__c = response.getStatus();
                log.Successful__c = response.isSuccessful();
            }
            return response.isSuccessful();
        }catch(Exception e) {
            //..log.Name = 'SAP Customer Callout Failed : '+System.now();
            parentLog.CalloutFailed__c = true;
            log.CalloutFailed__c = true;
            log.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
            log.Generic_Exception__c = e.getMessage() + '\n' +
                    e.getStackTraceString() + '\n' +
                    e.getMessage();
            log.Error_Message__c = e.getMessage();
            return false;
        }
    }
    private void makeParentCallout() {
        try {
           AM_JSONResponse response = AM_REST_Client.performGet(parentLog.EndPoint__c , headerMap,parentLog.RequestJSON__c);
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
                parentLog.CalloutFailed__c = false;
                parentLog.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
            } else {
                isLoginCallSuccess = false;
                parentLog.CalloutFailed__c = true;
                parentLog.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
            }
            if(response!= NULL) {
                parentLog.ResponseJSON__c = response.getBody();
                parentLog.Status__c = response.getStatus();
                parentLog.Successful__c = response.isSuccessful();
            }
        }catch(Exception e) {
            //..parentLog.Name = 'SAP Customer Callout Failed : '+System.now();
            parentLog.CalloutFailed__c = true;
            parentLog.CalloutCount__c = parentLog.CalloutCount__c == NULL ? 1 : parentLog.CalloutCount__c + 1;
            parentLog.Generic_Exception__c = e.getMessage() + '\n' +
                    e.getStackTraceString() + '\n' +
                    e.getMessage();
            parentLog.Error_Message__c = e.getMessage();
        }
    }
}