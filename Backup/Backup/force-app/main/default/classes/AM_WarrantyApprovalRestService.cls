public class AM_WarrantyApprovalRestService extends RestBaseHandler{
    
    private static final String WARRANTY_APPROVAL = 'Warranty Approval';
    private static final String WARRANTY_APPROVAL_LINE_ITEMS = 'WarrantyApprovalLineItems';
    
    List<QueryFilter> filters = new List<QueryFilter>();
    List<Case> cases = new List<Case>();

     protected override ResponseHandler doPost() {
        ResponseHandler response = new ResponseHandler();
        try {
            Map<String, Object> jsonObject1 = (Map<String, Object>) JSON.deserializeUntyped(request.requestBody.toString());
            system.debug('jsonObject -> ' + jsonObject1);
            String cObjJson = JSON.serialize(jsonObject1.get(WARRANTY_APPROVAL));
            system.debug(cObjJson);
            Warranty_Approval__c cObj = (Warranty_Approval__c) JSON.deserialize(cObjJson, Warranty_Approval__c.class);
            system.debug('cObj: ' + cObj);
            String lineItemsJson = JSON.serialize(jsonObject1.get(WARRANTY_APPROVAL_LINE_ITEMS));
            List<Warranty_Approval_Line_Item__c> lineItemsList = (List<Warranty_Approval_Line_Item__c>) JSON.deserialize(lineItemsJson, List<Warranty_Approval_Line_Item__c>.class);
 			system.debug('WA Line Items: ' + lineItemsList);
            String customerNumber = cObj.Sold_To_Party__c;
            String saleOrderNumber = cObj.Sale_Order_Number__c;
            String complaintActivityId = cObj.Complaint_Activity_Id__c;
            
            if (saleOrderNumber != null && String.isNotBlank(saleOrderNumber)) {
                if (customerNumber != null && String.isNotBlank(customerNumber)) {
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
                        filters.clear();
                        QueryFilter waFilter = QueryFilter.newFilter('Sale_Order_Number__c', AM_Constants.EQUALS_OPERATOR, saleOrderNumber);
                        filters.add(waFilter);
                        setQueryFilters(filters);
                        String expression = '1';
                        setExpression(expression);
                        QueryBuilder waQueryBuilder = QueryBuilder.newQueryBuilder(AM_Constants.WARRANTY_APPROVAL_API_NAME);
                        buildQuery(waQueryBuilder, expression);
                        String query = getQueryString();
                        system.debug('Warranty_Approval__c query: ' + query);
                        List<Warranty_Approval__c> existingWA = Database.query(query);
                        system.debug('existingWA: ' + existingWA);
                        if (existingWA.isEmpty()) {
                            if (complaintActivityId != null && String.isNotBlank(complaintActivityId)) {
                                filters.clear();
                                QueryFilter caseFilters = QueryFilter.newFilter('Complaint_Activity_Id__c', AM_Constants.EQUALS_OPERATOR, complaintActivityId);
                                filters.add(caseFilters);
                                setQueryFilters(filters);
                                String caseExpression = '1';
                                setExpression(caseExpression);
                                QueryBuilder caseQueryBuilder = QueryBuilder.newQueryBuilder(AM_Constants.CASE_API_NAME);
                                buildQuery(caseQueryBuilder, caseExpression);
                                String caseQuery = getQueryString();
                                system.debug('Case query: ' + caseQuery);
                                cases = Database.query(caseQuery);
                                system.debug('Cases: ' + cases);
                                cObj.Case__c = cases[0].Id;
                                
                            }
                            Database.SaveResult result = Database.insert(cObj, false);
                            for(Warranty_Approval_Line_Item__c lineItem : lineItemsList) {
                                lineItem.Warranty_Approval__c = cObj.Id;
                            }
                            insert lineItemsList;
                            
                                if (!cases.isEmpty()) {
                                    Case caseToUpdate = cases[0];
                                    caseToUpdate.Approval_Status__c = cObj.Approval_Status__c; 
                                    caseToUpdate.Mode_of_Transport__c = cObj.Preferable_Transport__c; 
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
            
            createLog(WARRANTY_APPROVAL, request.requestBody.toString(), response.toString());
            
        } catch (Exception ex) {
            response.statusCode = 404;
            response.status = AM_Constants.FAILURE_STATUS;
            response.message = 'Error: ' + ex.getMessage() + ' on line number ' + ex.getLineNumber();
            createLog(WARRANTY_APPROVAL, request.requestBody.toString(), response.toString());
            system.debug(response.message);
        }
         return response;
     }
}