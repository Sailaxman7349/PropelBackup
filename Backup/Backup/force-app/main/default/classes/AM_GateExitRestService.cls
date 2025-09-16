public class AM_GateExitRestService extends RestBaseHandler {
    
    private static final String BILLING_DOCUMENT_NO ='Billing_Document__c';
    private static final String SALES_DOCUMENT_NO = 'Sales_Doc_Number__c';

    List<QueryFilter> filters = new List<QueryFilter>();

    protected override ResponseHandler doPost() {
        ResponseHandler response = new ResponseHandler();
        try {
            Map<String, Object> jsonObject1 = (Map<String, Object>) JSON.deserializeUntyped(request.requestBody.toString());
            system.debug('jsonObject -> ' + jsonObject1);
            String cObjJson = JSON.serialize(jsonObject1);
            system.debug(cObjJson);
            Gate_Exit__c cObj = (Gate_Exit__c) JSON.deserialize(cObjJson, Gate_Exit__c.class);
            system.debug('cObj: ' + cObj);
            String customerNumber = cObj.Customer_Number__c;
            String billingDocument = cObj.Billing_Document__c;
            String sapSaleOrderNo = cObj.SAP_Sale_Order_No__c;
            if(sapSaleOrderNo != null && String.isNotBlank(sapSaleOrderNo)){
            if(customerNumber != null && String.isNotBlank(customerNumber)){

                QueryFilter filter1 = QueryFilter.newFilter(AM_Constants.SAP_CUSTOMER_NO, AM_Constants.EQUALS_OPERATOR, customerNumber);
                filters.add(filter1);
                String expression = '1';
                setQueryFilters(filters);
                setExpression(expression);
                QueryBuilder qBuilder = QueryBuilder.newQueryBuilder(AM_Constants.ACCOUNT_API_NAME);
                buildQuery(qBuilder, expression);
                String query = getQueryString();
                system.debug(query);
                List<Account> existingAcc = Database.query(query);
                system.debug(existingAcc);

                if(!existingAcc.isEmpty()){
                    cObj.Customer_Name__c = existingAcc[0].Id;
                    String expression2 = '1';
                    filters.clear();

                    QueryFilter filter2 = QueryFilter.newFilter(BILLING_DOCUMENT_NO, AM_Constants.EQUALS_OPERATOR, billingDocument);
                    filters.add(filter2);
                    setQueryFilters(filters);
                    setExpression(expression2);
                    QueryBuilder qBuilder1 = QueryBuilder.newQueryBuilder(AM_Constants.GATE_EXIT_API_NAME);
                    buildQuery(qBuilder1, expression2);
                    String query2 = getQueryString();
                    system.debug(query2);
                    List<Gate_Exit__c> existingGateExits = Database.query(query2);

                    if(existingGateExits.isEmpty() && sapSaleOrderNo != null) {
                        Database.SaveResult result = Database.insert(cObj, false);
                        if(result.isSuccess()){
                            Gate_Exit__c insertedRecord = [SELECT Id, Gate_In_Date__c, Gate_Out_Date__c, Billing_Type__c,
                                                           SAP_Sale_Order_No__c, Name 
                                                           FROM Gate_Exit__c WHERE Id = :result.getId()];
                            
                            system.debug('Inserted Record: ' + insertedRecord);
                            String sapSaleOrderNumber = insertedRecord.SAP_Sale_Order_No__c;

                            filters.clear();
                            filters.add(QueryFilter.newFilter(SALES_DOCUMENT_NO, AM_Constants.EQUALS_OPERATOR, sapSaleOrderNumber));
                            setQueryFilters(filters);
                            setExpression('1');
                            QueryBuilder qBuilder2 = QueryBuilder.newQueryBuilder(AM_Constants.SO_SUMMARY_API_NAME);
                            buildQuery(qBuilder2, '1');
                            String query3 = getQueryString();
                            system.debug(query3);
                            List<SO_Summary__c> soSummaryRecords = Database.query(query3);
                            system.debug(soSummaryRecords);

                            if (!soSummaryRecords.isEmpty()) {
                                SO_Summary__c soSummaryRecord = soSummaryRecords[0];

                                filters.clear();
                                filters.add(QueryFilter.newFilter('Complaint_Activity_Id__c', AM_Constants.EQUALS_OPERATOR, soSummaryRecord.Complaint_Activity_Id__c));
                                setQueryFilters(filters);
                                setExpression('1');
                                QueryBuilder qBuilder3 = QueryBuilder.newQueryBuilder(AM_Constants.CASE_API_NAME);
                                buildQuery(qBuilder3, '1');
                                String query4 = getQueryString();
                                system.debug(query4);
                                List<Case> caseRecords = Database.query(query4);
                                system.debug(caseRecords);

                                if (!caseRecords.isEmpty()) {
                                    Case caseRecord = caseRecords[0];

                                    if(insertedRecord.Billing_Type__c == 'ZEXF'){
                                        caseRecord.Stand_by_Machine_dispatch_date__c = insertedRecord.Gate_Out_Date__c;
                                        system.debug(caseRecord.Stand_by_Machine_dispatch_date__c);
                                    }
                                    else if (insertedRecord.Billing_Type__c == 'ZEXP'){
                                        caseRecord.Stand_by_Machine_HO_returned_date__c = insertedRecord.Gate_In_Date__c;
                                        system.debug(caseRecord.Stand_by_Machine_HO_returned_date__c);
                                    }
                                    else if (insertedRecord.Billing_Type__c == 'ZRAS'){
                                        caseRecord.Refurbishment_Machine_HO_reached_date__c = insertedRecord.Gate_In_Date__c;
                                        caseRecord.Refurbishment_Machine_dispatched_date__c = insertedRecord.Gate_Out_Date__c;
                                        system.debug(caseRecord.Refurbishment_Machine_HO_reached_date__c);
                                        system.debug(caseRecord.Refurbishment_Machine_dispatched_date__c); 
                                    }
                                    update caseRecord;
                                } else {
                                    system.debug('No Case record found for Complaint_Activity_Id__c: ' + soSummaryRecord.Complaint_Activity_Id__c);
                                }
                            } else {
                                system.debug('No SO_Summary record found for Sales_Doc_Number__c: ' + sapSaleOrderNumber);
                            }
                        }
                        response.message = AM_Constants.SUCCESS_MESSAGE;
                        response.statusCode = 200;
                        response.status = 'Success';
                        response.salesforceId = result.Id;
                        createLog(AM_Constants.GATE_EXIT, request.requestBody.toString(), response.toString());
                        system.debug(result);
                        
                    } else {
                        response.message = AM_Constants.BILLING_DOCUMENT_NUMBER_ALREADY_EXIST;
                        response.statusCode = 201;
                        response.status = 'Failed';
                        createLog(AM_Constants.GATE_EXIT, request.requestBody.toString(), response.toString());
                    }
                } else {
                    response.message = AM_Constants.CUSTOMER_NUMBER_NOT_FOUND_ERROR;
                    response.statusCode = 202;
                    response.status = 'Failed';
                    createLog(AM_Constants.GATE_EXIT, request.requestBody.toString(), response.toString());
                }
            } else {
                response.message = AM_Constants.CUSTOMER_NUMBER_IS_NULL;
                response.statusCode = 203;
                response.status = 'Failed';
                createLog(AM_Constants.GATE_EXIT, request.requestBody.toString(), response.toString());
            }
            }
            else {
                response.message = AM_Constants.SAP_SALE_ORDER_NUMBER_NOT_FOUND_ERROR;
                response.statusCode = 204;
                response.status = 'Failed';
                createLog(AM_Constants.GATE_EXIT, request.requestBody.toString(), response.toString());
            }
        } catch (Exception ex) {
            response.statusCode = 404;
            response.status = 'Failed';
            response.message = 'Error: ' + ex.getMessage() + ' on line number ' + ex.getLineNumber();
            createLog(AM_Constants.GATE_EXIT, request.requestBody.toString(), response.toString());
            system.debug(response.message);
        }
        return response;
    }
}