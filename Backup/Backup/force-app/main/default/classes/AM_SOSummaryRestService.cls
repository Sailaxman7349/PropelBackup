public with sharing class AM_SOSummaryRestService extends RestBaseHandler {
    
    private static final String SO_SUMMARY = 'SO Summary';
    private static final String SO_SUMMARY_LINE_ITEMS = 'SOSummaryLineItems';
   
    
    List<Case> cases = new List<Case>();
    List<QueryFilter> filters = new List<QueryFilter>();
    List<QueryFilter> filters1 = new List<QueryFilter>();
    
    protected override ResponseHandler doPost() {
        ResponseHandler response = new ResponseHandler();
        try {
            Map<String, Object> jsonObject1 = (Map<String, Object>) JSON.deserializeUntyped(request.requestBody.toString());
            system.debug('jsonObject -> ' + jsonObject1);
            String cObjJson = JSON.serialize(jsonObject1.get(SO_SUMMARY));
            system.debug(cObjJson);
            SO_Summary__c cObj = (SO_Summary__c) JSON.deserialize(cObjJson, SO_Summary__c.class);
            system.debug('cObj: ' + cObj);
            
            String lineItemsJson = JSON.serialize(jsonObject1.get(SO_SUMMARY_LINE_ITEMS));
            List<SO_Summary_Line_Item__c> lineItemsList = (List<SO_Summary_Line_Item__c>) JSON.deserialize(lineItemsJson, List<SO_Summary_Line_Item__c>.class);
            
            String customerNumber = cObj.Sold_To__c;
            String saleOrderNumber = cObj.Sales_Doc_Number__c;
            String complaintActivityId = cObj.Complaint_Activity_Id__c;
            
            if (saleOrderNumber != null && String.isNotBlank(saleOrderNumber)) {
                if (customerNumber != null && String.isNotBlank(customerNumber)) {
                    if (complaintActivityId != null && String.isNotBlank(complaintActivityId)) {
                        cObj.Complaint_Activity_Id__c = complaintActivityId;
                        system.debug('Complaint_Activity_Id__c: ' + cObj.Complaint_Activity_Id__c);
                    }
                    
                    filters.clear();
                    QueryFilter accountFilter = QueryFilter.newFilter(AM_Constants.SAP_CUSTOMER_NO, AM_Constants.EQUALS_OPERATOR, customerNumber);
                    filters.add(accountFilter);
                    setQueryFilters(filters);
                    String accountExpression = '1';
                    setExpression(accountExpression);
                    QueryBuilder accountQueryBuilder = QueryBuilder.newQueryBuilder(AM_Constants.ACCOUNT_API_NAME);
                    buildQuery(accountQueryBuilder, accountExpression);
                    String accountQuery = getQueryString();
                    system.debug('Account query: ' + accountQuery);
                    List<Account> existingCustomer = Database.query(accountQuery);
                    system.debug('existingCustomer: ' + existingCustomer);
                    
                    if (!existingCustomer.isEmpty()) {
                        filters1.clear();
                        QueryFilter soFilter = QueryFilter.newFilter(AM_Constants.SALES_DOCUMENT_NO, AM_Constants.EQUALS_OPERATOR, saleOrderNumber);
                        filters1.add(soFilter);
                        setQueryFilters(filters1);
                        String expression = '1';
                        setExpression(expression);
                        QueryBuilder soQueryBuilder = QueryBuilder.newQueryBuilder(AM_Constants.SO_SUMMARY_API_NAME);
                        buildQuery(soQueryBuilder, expression);
                        String query = getQueryString();
                        system.debug('SO_Summary__c query: ' + query);
                        List<SO_Summary__c> existingSO = Database.query(query);
                        system.debug('existingSO: ' + existingSO);
                        
                        if (existingSO.isEmpty()) {
                            if (complaintActivityId != null && String.isNotBlank(complaintActivityId)) {
                                filters.clear();
                                QueryFilter caseFilters = QueryFilter.newFilter('Complaint_Activity_Id__c', AM_Constants.EQUALS_OPERATOR, complaintActivityId);
                                filters.add(caseFilters);
                                setQueryFilters(filters);
                                String caseExpression = '1';
                                setExpression(caseExpression);
                                QueryBuilder caseQueryBuilder = QueryBuilder.newQueryBuilder('Case');
                                buildQuery(caseQueryBuilder, caseExpression);
                                String caseQuery = getQueryString();
                                system.debug('Case query: ' + caseQuery);
                                cases = Database.query(caseQuery);
                                system.debug('Cases: ' + cases);
                                cObj.Case__c = cases[0].Id;
                            }
                            Database.SaveResult result = Database.insert(cObj, false);
                            for(SO_Summary_Line_Item__c lineItem : lineItemsList) {
                                lineItem.SO_Summary__c = cObj.Id;
                            }
                            insert lineItemsList;
                                if (!cases.isEmpty()) {
                                    Case caseToUpdate = cases[0];
                                    caseToUpdate.Sale_Order__c = cObj.Sales_Doc_Number__c; 
                                    caseToUpdate.Created_On__c = cObj.Doc_Date__c; 
                                    update caseToUpdate;
                                }
                            response.message = AM_Constants.SUCCESS_MESSAGE;
                            response.statusCode = 200;
                            response.status = AM_Constants.SUCCESS_STATUS;
                            response.salesforceId = result.Id;
                        } else {
                            response.message = AM_Constants.SALE_ORDER_ALREADY_EXISTS;
                            response.statusCode = 202;
                            response.status = AM_Constants.FAILURE_STATUS;
                        }
                    } else {
                        response.message = AM_Constants.CUSTOMER_NUMBER_NOT_FOUND_ERROR;
                        response.statusCode = 203;
                        response.status = AM_Constants.FAILURE_STATUS;
                    }
                } else {
                    response.message = AM_Constants.CUSTOMER_NUMBER_IS_NULL;
                    response.statusCode = 204;
                    response.status = AM_Constants.FAILURE_STATUS;
                }
            } else {
                response.message = AM_Constants.SALE_ORDER_NUMBER_IS_NULL_OR_BLANK;
                response.statusCode = 205;
                response.status = AM_Constants.FAILURE_STATUS;
            }
            
            createLog(AM_Constants.SO_SUMMARY, request.requestBody.toString(), response.toString());
            
        } catch (Exception ex) {
            response.statusCode = 404;
            response.status = AM_Constants.FAILURE_STATUS;
            response.message = 'Error: ' + ex.getMessage() + ' on line number ' + ex.getLineNumber();
            createLog(AM_Constants.SO_SUMMARY, request.requestBody.toString(), response.toString());
            system.debug(response.message);
        }
        return response;
    }
}