public abstract class RestBaseHandler {

    private String queryString;
    private List<QueryFilter> queryFilters;
    private String expression;
  
    protected RestRequest request {
        get {
            return RestContext.request;
        }
        private set;
    }

    protected ResponseHandler response {
        get {
            if(response == null){
                response = new ResponseHandler();
            }
            return response;
        }
        private set;
    }
    
    public ResponseHandler execute() {
        
        try {
            
            response = this.respond();
            
        } catch (Exception e) {
            system.debug('Inside catch Exception');
            this.handleException(e);
            system.debug(e);
        }
        return response;
    }

    protected ResponseHandler respond() {
        System.debug(request.httpMethod);
        switch on request.httpMethod {
            when 'GET' {
                return this.doGet();
            }
            when 'POST' {
                return this.doPost();
            }
            when 'DELETE' {
                return this.doDelete();
            }
            when 'PUT' {
                return this.doPut();
            }
            when else {
                 throw new BaseRouteNotFoundException(request);
            }
        }
    }
    
    protected virtual ResponseHandler doGet() {
        throw new OperationNotSupportException(request);    
    }
    protected virtual ResponseHandler doPost() {
       
        throw new OperationNotSupportException(request);
    }
    protected virtual ResponseHandler doDelete() {
        
        throw new OperationNotSupportException(request);
    }
    protected virtual ResponseHandler doPut() {
       
        throw new OperationNotSupportException(request);
    }

    public class OperationNotSupportException extends RestBaseError.RestException {
        
        public OperationNotSupportException(RestRequest req) {
            super('Method is not supported ' + req.httpMethod, 'NOT_SUPPORTED', 400, AM_Constants.FAILURE_MESSAGE);
        }
        
    }
    public class BaseRouteNotFoundException extends RestBaseError.RestException {
        public BaseRouteNotFoundException(RestRequest req) {
            super('Could not find route for: ' + req.requestURI, 'NOT_FOUND', 404, AM_Constants.FAILURE_MESSAGE);
        }
    }

    protected virtual void createLog(String objectName, String requestBody, String responseBody){
        try{
        Callout_Log__c calloutLog = new Callout_Log__c();
        calloutLog.Object_Name__c = objectName;
        calloutLog.Request_Body__c = requestBody;
        calloutLog.Response__c = responseBody;
        insert calloutLog;
        system.debug('CalloutLog : '+calloutLog);
        }
        catch(Exception er){
            system.debug(er.getMessage());
        }
    }
    
    public void buildQuery(QueryBuilder qBuilder, String expression) {
        this.expression = expression;
        qBuilder.setWhereCondition(getQueryFilters(), expression)
        .setQueryLimit(1);
        this.queryString = qBuilder.QueryString;
    }

    public String getQueryString() {
        return this.queryString; 
    }

    public List<QueryFilter> getQueryFilters() {
        return this.queryFilters;
    }

    public void setQueryFilters(List<QueryFilter> queryFilters) {
        this.queryFilters = queryFilters;
        system.debug(this.queryFilters);
    }

    public String getExpression() {
        return this.expression;
    }

    public void setExpression(String expression) {
        this.expression = expression;
    }

    protected virtual void handleException(Exception err) {
        if (err instanceof RestBaseError.RestException) {
            RestBaseError.RestException restErr = (RestBaseError.RestException) err;
            response.Status = String.valueOf(restErr.status);
            system.debug(response.Status);
            response.StatusCode = restErr.statusCode;
            response.Message = JSON.serialize(new List<RestBaseError.Response>{ restErr.errorResp });
            system.debug(response.Message);
        } else {
            throw err; 
        }
    }
}