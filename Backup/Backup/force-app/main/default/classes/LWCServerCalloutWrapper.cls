public without sharing  class LWCServerCalloutWrapper {
    @AuraEnabled public Object result              {get;set;}
    @AuraEnabled public List<SObject> resultList   {get;set;}
    @AuraEnabled public Boolean isSuccess          {get;set;}
    @AuraEnabled public Exception exceptionObj     {get;set;}
    @AuraEnabled public String errorMsg            {get;set;}
    @AuraEnabled public List<String> messageList   {get;set;}
    @AuraEnabled public String exceptionStackTrace {get;set;}
    @AuraEnabled public Map<String, Object> referenceCache {get;set;}

    public LWCServerCalloutWrapper() {
        this.isSuccess = false;
        this.messageList = new List<String>();
        this.referenceCache = new Map<String, Object> ();
        this.resultList = new List<SObject>();
    }
}