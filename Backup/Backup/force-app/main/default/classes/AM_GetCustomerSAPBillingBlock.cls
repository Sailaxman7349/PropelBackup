public class  AM_GetCustomerSAPBillingBlock {
    public class ResponseWrapper {
        @AuraEnabled 
        public List<CustomerData> ACCOUNT { get; set; }
    }
    
    public class CustomerData {
        @AuraEnabled public String MANDT { get; set; }
        @AuraEnabled public String CUSTOMER { get; set; }
        @AuraEnabled public String NAME1 { get; set; }
        @AuraEnabled public String CITY { get; set; }
        @AuraEnabled public String REGION { get; set; }
        @AuraEnabled public Decimal LC_AMOUNT { get; set; }
        @AuraEnabled public Decimal AMT_DOCCUR { get; set; }
        @AuraEnabled public String DIVISION { get; set; }
        @AuraEnabled public Decimal DAT30 { get; set; }
        @AuraEnabled public Decimal DAT60 { get; set; }
        @AuraEnabled public Decimal DAT90 { get; set; }
        @AuraEnabled public Decimal DAT120 { get; set; }
        @AuraEnabled public Decimal DAT120A { get; set; }
        @AuraEnabled public Integer DAYS { get; set; }
    }

    @AuraEnabled(cacheable=true)
    public static LWCServerCalloutWrapper getBillingBlockDetails(String dateParam, String selectParam, String kunnrParam) {
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        try {
            // Remove hyphens from the date parameter
        	String formattedDateParam = dateParam.replace('-', '');
            String endpointURL = AM_UtilClass.getEndpoint(AM_Constants.ZFI30);
            String endpoint = endpointURL+AM_Constants.DATE_PARAM + formattedDateParam + AM_Constants.SELECT_PARAM + selectParam + AM_Constants.KUNNR_PARAM + kunnrParam;
            
            request.setEndpoint(endpoint);
            request.setMethod(AM_Constants.GET_METHOD);
            
            String username = AM_UtilClass.getUserName(AM_Constants.ZFI30);
            String password = AM_UtilClass.getPassword(AM_Constants.ZFI30);
            String auth = username + ':' + password;
            String encodedAuth = EncodingUtil.base64Encode(Blob.valueOf(auth));
            
            request.setHeader('Authorization', 'Basic ' + encodedAuth);
            request.setHeader('Content-Type', 'application/json');
            
            HttpResponse response = http.send(request);
            
            if (response.getStatusCode() == 200) {
                ResponseWrapper responseWrapper = (ResponseWrapper) JSON.deserialize(response.getBody(), ResponseWrapper.class);
                wrapper.isSuccess = true;
                wrapper.result = responseWrapper.ACCOUNT;
                system.debug('wrapper.result'+wrapper.result);
            } else {
                wrapper.isSuccess = false;
                wrapper.errorMsg = 'Error: ' + response.getStatusCode() + ' - ' + response.getStatus();
                wrapper.messageList.add(wrapper.errorMsg);
                system.debug('wrapper.messageList'+wrapper.messageList);
            }
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = 'Exception: ' + e.getMessage();
            wrapper.messageList.add(wrapper.errorMsg);
            wrapper.exceptionStackTrace = e.getStackTraceString();
        }
        return wrapper;
    }
}