public class AM_AmountCreditDetailsRestService extends RestBaseHandler {
    
    private static final String AMOUNT_CREDIT_DETAILS = 'AmountCreditDetails';
    private static final String SUPPILER_CODE = 'Suppiler_Code__c';
    private static final String CLAIM_ID = 'ClaimId__c';
    private static final String EXPRESSION1 = '1';
    private static final String EXPRESSION2 = '1 AND 2';
    private static final String DOCUMENT_TYPE = 'Document_Type__c';

    List<QueryFilter> userFilters = new List<QueryFilter>();
    List<QueryFilter> claimFilters = new List<QueryFilter>();
    List<QueryFilter> acdFilters = new List<QueryFilter>();
    
    protected override ResponseHandler doPost() {
        ResponseHandler response = new ResponseHandler();
        try {
            Map<String, Object> jsonObject1 = (Map<String, Object>) JSON.deserializeUntyped(request.requestBody.toString());
            String cObjJson = JSON.serialize(jsonObject1);
            Amount_Credit_Details__c cObj = (Amount_Credit_Details__c) JSON.deserialize(cObjJson, Amount_Credit_Details__c.class);
            String claimId = cObj.ClaimId__c;
            String supplierCode = cObj.Supplier_Code__c;
            String docType = cObj.Document_Type__c;
            List<User> getUserList = new List<User>();
            List<AM_Claim__c> getClaimList = new List<AM_Claim__c>();
            List<Amount_Credit_Details__c> getACDList = new List<Amount_Credit_Details__c>();

            if(supplierCode != null && String.isNotBlank(supplierCode)){
            
                QueryFilter userFilter = QueryFilter.newFilter(SUPPILER_CODE, AM_Constants.EQUALS_OPERATOR, supplierCode);
                String userExpression = EXPRESSION1;
                userFilters.add(userFilter);
                setQueryFilters(userFilters);
                setExpression(userExpression);
                QueryBuilder qBuilder1 = QueryBuilder.newQueryBuilder(AM_Constants.USER_API_NAME);
                buildQuery(qBuilder1, userExpression);
                String userQuery = getQueryString();
                getUserList = Database.query(userQuery);
            }

            if(claimId != null && String.isNotBlank(claimId)){
                QueryFilter claimFilter = QueryFilter.newFilter(CLAIM_ID, AM_Constants.EQUALS_OPERATOR, claimId);
                String claimExpression = EXPRESSION1;
                claimFilters.add(claimFilter);
                setQueryFilters(claimFilters);
                setExpression(claimExpression);
                QueryBuilder qBuilder = QueryBuilder.newQueryBuilder(AM_Constants.AM_CLAIM_API_NAME);
                buildQuery(qBuilder, claimExpression);
                String claimQuery = getQueryString();
                getClaimList = Database.query(claimQuery);
                
                if(docType != null && String.isNotBlank(docType)){
                    QueryFilter acdFilter1 = QueryFilter.newFilter(DOCUMENT_TYPE, AM_Constants.EQUALS_OPERATOR, docType);
                    QueryFilter acdFilter2 = QueryFilter.newFilter(CLAIM_ID, AM_Constants.EQUALS_OPERATOR, claimId);
                    String acdExpression = EXPRESSION2;
                    acdFilters.add(acdFilter1);
                    acdFilters.add(acdFilter2);
                    setQueryFilters(acdFilters);
                    setExpression(acdExpression);
                    QueryBuilder acdBuilder = QueryBuilder.newQueryBuilder(AM_Constants.AMOUNT_CREDIT_DETAILS_API_NAME);
                    buildQuery(acdBuilder, acdExpression);
                    String acdQuery = getQueryString();
                    getACDList = Database.query(acdQuery);
                }
            }

            
            if(getClaimList.isEmpty()){
                response.statusCode = 101;
                response.status = AM_Constants.FAILURE_STATUS;
                response.message = AM_Constants.CLAIMID_NOT_FOUND_ERROR;
                
                createLog(AM_Constants.AMOUNT_CREDIT_DETAILS, request.requestBody.toString(), response.toString());
            } else if(getUserList.isEmpty()){
                response.statusCode = 102;
                response.status = AM_Constants.FAILURE_STATUS;
                response.message = AM_Constants.SUPPLIER_CODE_NOT_FOUND_ERROR;
                createLog(AM_Constants.AMOUNT_CREDIT_DETAILS, request.requestBody.toString(), response.toString());
            } else if(getClaimList[0].Sales_User__c != getUserList[0].Id){
                response.statusCode = 103;
                response.status = AM_Constants.FAILURE_STATUS;
                response.message = AM_Constants.USER_DOESNT_MATCH_WITH_CLAIM;
                createLog(AM_Constants.AMOUNT_CREDIT_DETAILS, request.requestBody.toString(), response.toString());
            } else if(getACDList.size() >= 0 && !getACDList.isEmpty()){
                response.statusCode = 104;
                response.status = AM_Constants.FAILURE_STATUS;
                response.message = AM_Constants.SAME_DOCUMENT_TYPE_ERROR;
                createLog(AM_Constants.AMOUNT_CREDIT_DETAILS, request.requestBody.toString(), response.toString());
            } else if(!getClaimList.isEmpty() && !getUserList.isEmpty()){
                cObj.User__c = getUserList[0].Id;
                cObj.Claim__c = getClaimList[0].Id;
                getClaimList[0].Credited_Amount__c = cObj.Amount__c;
                if(cObj.Document_Type__c == AM_Constants.DOCUMENT_TYPE_KZ){
                    getClaimList[0].Cheque_Processed_Date__c = cObj.PostingDate__c;
                }
                if(cObj.Document_Type__c == AM_Constants.DOCUMENT_TYPE_AB){
                    getClaimList[0].Payment_Credited_Date__c = cObj.PostingDate__c;
                }
                
                insert cObj;
                update getClaimList;
                response.message = AM_Constants.SUCCESS_MESSAGE;
                response.statusCode = 200;
                response.status = AM_Constants.SUCCESS_STATUS;
                createLog(AM_Constants.AMOUNT_CREDIT_DETAILS, request.requestBody.toString(), response.toString());
                
            }
        }
        catch (Exception ex) {
            response.statusCode = 404;
            response.status = AM_Constants.FAILURE_STATUS;
            response.message = AM_Constants.UNEXPECTED_EXCEPTION + ex.getMessage();
            createLog(AM_Constants.AMOUNT_CREDIT_DETAILS, request.requestBody.toString(), response.toString());
        }
        return response;
    }
    
}