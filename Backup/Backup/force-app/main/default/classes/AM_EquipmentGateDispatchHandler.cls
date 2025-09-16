public class AM_EquipmentGateDispatchHandler extends RestBaseHandler {
    
    private static final String EQUIPMENT_GATE_DISPATCH = 'EquipmentGateDispatch';
    private static final String EQUIPMENT_GATE_DISPATCH_LINE_ITEMS = 'EquipmentGateDispatchLineItems';
    private static final String SAP_CUSTOMER_NUMBER = 'SAP_Customer_Number__c';
    private static final String CUSTOMER = 'Customer__c';
    private static final String EXPRESSION1 = '1';
    private static final String CaseId = 'Id';
    private static final String SO_SALE_ORDER_NUMBER = 'Sales_Doc_Number__c';
    
    
    List<QueryFilter> accountFilters = new List<QueryFilter>();
    List<QueryFilter> plantFilters = new List<QueryFilter>();
    List<QueryFilter> soSummaryFilters = new List<QueryFilter>();
    List<QueryFilter> caseFilters = new List<QueryFilter>();
    List<QueryFilter> SOFilters = new List<QueryFilter>();
    
    protected override ResponseHandler doPost() {
        ResponseHandler response = new ResponseHandler();
        try {
            Map<String, Object> jsonObject = (Map<String, Object>) JSON.deserializeUntyped(request.requestBody.toString());
            String dispatchJson = JSON.serialize(jsonObject.get(EQUIPMENT_GATE_DISPATCH));
            Equipment_Gate_Dispatch__c dispatchObj = (Equipment_Gate_Dispatch__c) JSON.deserialize(dispatchJson, Equipment_Gate_Dispatch__c.class);
            
            String lineItemsJson = JSON.serialize(jsonObject.get(EQUIPMENT_GATE_DISPATCH_LINE_ITEMS));
            List<Equipment_Gate_Dispatch_Line_Item__c> lineItemsList = (List<Equipment_Gate_Dispatch_Line_Item__c>) JSON.deserialize(lineItemsJson, List<Equipment_Gate_Dispatch_Line_Item__c>.class);
            
            
            String customerNumber = dispatchObj.Customer_Code__c;
            QueryFilter accountFilter = QueryFilter.newFilter(SAP_CUSTOMER_NUMBER, AM_Constants.EQUALS_OPERATOR, customerNumber);
            String accountExpression = EXPRESSION1;
            accountFilters.add(accountFilter);
            setQueryFilters(accountFilters);
            setExpression(accountExpression);
            QueryBuilder qBuilder1 = QueryBuilder.newQueryBuilder(AM_Constants.ACCOUNT_API_NAME);
            buildQuery(qBuilder1, accountExpression);
            String accountQuery = getQueryString();
            List<Account> getAccList = Database.query(accountQuery);
            
            if(getAccList.isEmpty()){
                response.statusCode = 101;
                response.status = AM_Constants.FAILURE_STATUS;
                response.message = AM_Constants.CUSTOMER_NUMBER_NOT_FOUND_ERROR;
                createLog(EQUIPMENT_GATE_DISPATCH, request.requestBody.toString(), response.toString());
            } else if(!getAccList.isEmpty() && String.isNotBlank(customerNumber)){
                dispatchObj.Customer_Name__c = getAccList[0].Id;
                insert dispatchObj;
                for(Equipment_Gate_Dispatch_Line_Item__c lineItem : lineItemsList) {
                    lineItem.Equipment_Gate_Dispatch__c = dispatchObj.Id;
                }
                
                insert lineItemsList;
           
                List<String> equipmentLinesMaterialNamesList = new List<string>();
                for(Equipment_Gate_Dispatch_Line_Item__c lineItem : lineItemsList) {
                    if(string.isNotBlank(lineItem.Material_Name__c)){
                    equipmentLinesMaterialNamesList.add(lineItem.Material_Name__c);
                    }
                }
               
                
                List<FG_Code__c> fgCodeList = [SELECT Id,  Machine_Type__c, Machine_Model__c , FG_Code__c FROM FG_Code__c WHERE FG_Code__c IN :equipmentLinesMaterialNamesList];
                 Map<String , FG_Code__c> fgCodeMap = new Map<String , FG_Code__c>();
                 for (FG_Code__c fg : fgCodeList){
                 fgCodeMap.put(fg.FG_Code__c , fg);
                 }
                
                List<Asset> assetList = new List<Asset>();
                
                QueryFilter plantFilter = QueryFilter.newFilter(CUSTOMER, AM_Constants.EQUALS_OPERATOR, getAccList[0].Id);
                String plantExpression = EXPRESSION1;
                plantFilters.add(plantFilter);
                setQueryFilters(plantFilters);
                setExpression(plantExpression);
                QueryBuilder qBuilder2 = QueryBuilder.newQueryBuilder(AM_Constants.PLANT_API_NAME);
                buildQuery(qBuilder2, plantExpression);
                String plantQuery = getQueryString();
                List<Plant__c> getPlantList = Database.query(plantQuery);
                
                for(Equipment_Gate_Dispatch_Line_Item__c lineItem : lineItemsList){
                    if(lineItem.Serial_No__c != null && String.isNotBlank(lineItem.Serial_No__c)){
                        Asset assetItem = new Asset(
                            Equipment_Gate_Dispatch__c = dispatchObj.Id,
                            SAP_Customer_ID__c = dispatchObj.Customer_Code__c,
                            AccountId = getAccList[0].Id,
                            SerialNumber = lineItem.Serial_No__c,
                            Name = lineItem.Serial_No__c
                            );
                        if(fgCodeMap.containsKey(lineItem.Material_Name__c)){
                        FG_Code__c fgList = fgCodeMap.get(lineitem.Material_Name__c);
                        assetItem.Machine_Type__c = fgList.Machine_Type__c;
                        assetItem.Machine_Model__c = fglist.Machine_Model__c;
                        }
                        if(getPlantList.size()>0){
                            assetItem.Plant__c = getPlantList[0].Id;
                        }
                        
                        
                        assetList.add(assetItem);
                    }
                }
                if(assetList.size() > 0){
                    insert assetList;
                }
           
                QueryFilter SOFilter = QueryFilter.newFilter(SO_SALE_ORDER_NUMBER, AM_Constants.EQUALS_OPERATOR, dispatchObj.Sales_Order_Number__c);
                String SOExpression = EXPRESSION1;
                SOFilters.add(SOFilter);
                setQueryFilters(SOFilters);
                setExpression(SOExpression);
                QueryBuilder qBuilder4 = QueryBuilder.newQueryBuilder(AM_Constants.SO_SUMMARY_API_NAME);
                buildQuery(qBuilder4, SOExpression);
                String SOQuery = getQueryString();
                List<SO_Summary__c> getSOList = Database.query(SOQuery);
                
                If(getSOList.size() > 0){

                    QueryFilter caseFilter = QueryFilter.newFilter(CaseId, AM_Constants.EQUALS_OPERATOR, getSOList[0].Case__c);
                    String caseExpression = EXPRESSION1;
                    caseFilters.add(caseFilter);
                    setQueryFilters(caseFilters);
                    setExpression(caseExpression);
                    QueryBuilder qBuilder5 = QueryBuilder.newQueryBuilder(AM_Constants.CASE_API_NAME);
                    buildQuery(qBuilder5, caseExpression);
                    String caseQuery = getQueryString();
                    List<Case> getCaseList = Database.query(caseQuery);
    
                    if(getCaseList.size() > 0){
                        getCaseList[0].Invoice_Number__c = dispatchObj.Invoice__c;
                        getCaseList[0].Odn_Number__c = dispatchObj.Odn_Number__c;
                        getCaseList[0].Out_Date__c = dispatchObj.Out_Date__c;
                    }
    
                    update getCaseList;
                }
                
                
                response.message = AM_Constants.SUCCESS_MESSAGE;
                response.statusCode = 200;
                response.status = AM_Constants.SUCCESS_STATUS;
                createLog(EQUIPMENT_GATE_DISPATCH, request.requestBody.toString(), response.toString());
                
                
            }
        } catch (Exception ex) {
            response.statusCode = 404;
            response.status = AM_Constants.FAILURE_STATUS;
            response.message = AM_Constants.UNEXPECTED_EXCEPTION + ex.getMessage();
            createLog(EQUIPMENT_GATE_DISPATCH, request.requestBody.toString(), response.toString());
        }
        return response;
    }
    
}