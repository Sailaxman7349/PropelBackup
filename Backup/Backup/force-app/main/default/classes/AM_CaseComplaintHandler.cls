public with sharing class AM_CaseComplaintHandler extends RestBaseHandler {

    private static final String COMPLAINT = 'Complaint';
    private static final String CASE_NAME = 'Case';
    private static final String ASSET_ID = 'Id';
    private static final String EQUIPMENT_PICKLIST_VALUE = 'Equipment';
    private static final String EXPRESSION1 = '1';
    private static final String CASE_ID = 'Id';

    List<QueryFilter> assetFilters = new List<QueryFilter>();
    List<QueryFilter> caseFilters = new List<QueryFilter>();

    protected override ResponseHandler doPost() {
        
        ResponseHandler response = new ResponseHandler();
        Case caseItem = new Case();
        try {
            // Deserialize the incoming JSON
            Map<String, Object> jsonObject = (Map<String, Object>) JSON.deserializeUntyped(request.requestBody.toString());

            // Extract fields from the JSON object
            String assetId = (String) jsonObject.get('AssetId');
            String complaintDateTime = (String) jsonObject.get('Complaint_Date_Time__c');
            String serviceType = (String) jsonObject.get('Service_type__c');
            String voiceOfCustomer = (String) jsonObject.get('Voice_of_Customer__c');

            // Check if assetId is valid
            QueryFilter assetFilter = QueryFilter.newFilter(ASSET_ID, AM_Constants.EQUALS_OPERATOR, assetId);
            assetFilters.add(assetFilter);
            setQueryFilters(assetFilters);
            setExpression(EXPRESSION1);
            QueryBuilder qBuilder1 = QueryBuilder.newQueryBuilder(AM_Constants.ASSET_OBJECTNAME);
            buildQuery(qBuilder1, EXPRESSION1);
            String assetQuery = getQueryString();
            List<Asset> getAssetList = Database.query(assetQuery);

            if (getAssetList.isEmpty()) {
                response.statusCode = 202;
                response.status = AM_Constants.FAILURE_STATUS;
                response.message = AM_Constants.ASSET_ID_NOT_FOUND_ERROR;
                createLog(COMPLAINT, request.requestBody.toString(), response.toString());
                return response;
            } else {
                
                if (!String.isBlank(assetId) && !String.isBlank(complaintDateTime) && 
                    !String.isBlank(serviceType) && !String.isBlank(voiceOfCustomer)) {
                    
                    // Set the Case fields
                    caseItem.RecordTypeId = UtilDAR.getRecordTypeIdByName(CASE_NAME, COMPLAINT);
                    caseItem.Complaint_In__c = EQUIPMENT_PICKLIST_VALUE;
                    caseItem.AssetId = assetId;

                    // Convert and set the DateTime field manually to handle the 'Z' and 'T' format
                    DateTime complaintDateTimeValue;
                    try {
                        // Handle the ISO format with 'T' and 'Z'
                        if (complaintDateTime.contains('T')) {
                            // Replace 'T' with a space
                            complaintDateTime = complaintDateTime.replace('T', ' ');
                        }
                        if (complaintDateTime.endsWith('Z')) {
                            // Strip 'Z' for UTC time
                            complaintDateTime = complaintDateTime.replace('Z', '');
                            // Convert to DateTime
                            complaintDateTimeValue = DateTime.valueOf(complaintDateTime).addHours(0);  // UTC correction
                        } else {
                            complaintDateTimeValue = DateTime.valueOf(complaintDateTime);
                        }

                        caseItem.Complaint_Date_Time__c = DateTime.valueOf(complaintDateTimeValue);
                    } catch (Exception e) {
                        response.statusCode = 202;
                        response.status = AM_Constants.FAILURE_STATUS;
                        response.message = 'Invalid DateTime format: ' + e.getMessage();
                        createLog(COMPLAINT, request.requestBody.toString(), response.toString());
                        return response;
                    }

                    caseItem.Service_Type__c = serviceType;
                    caseItem.Voice_of_Customer__c = voiceOfCustomer;

                    // Insert the case
                    insert caseItem;
                } else {
                    response.statusCode = 202;
                    response.status = AM_Constants.FAILURE_STATUS;
                    response.message = AM_Constants.INVALID_MISSING_FIELD_STATUS;
                    createLog(COMPLAINT, request.requestBody.toString(), response.toString());
                    return response;
                }
            }

            // Query to check the case was inserted correctly
            QueryFilter caseFilter = QueryFilter.newFilter(CASE_ID, AM_Constants.EQUALS_OPERATOR, caseItem.Id);
            caseFilters.add(caseFilter);
            setQueryFilters(caseFilters);
            setExpression(EXPRESSION1);
            QueryBuilder qBuilder2 = QueryBuilder.newQueryBuilder(AM_Constants.CASE_API_NAME);
            buildQuery(qBuilder2, EXPRESSION1);
            String caseQuery = getQueryString();
            List<Case> getCaseList = Database.query(caseQuery);

            // Prepare response based on the result
            if (getCaseList.size() > 0) {
                response.statusCode = 200;
                response.status = AM_Constants.SUCCESS_STATUS;
                response.salesforceId = caseItem.Id;
                response.message = AM_Constants.CASE_CREATION_STATUS;
                response.complaintActivityId = getCaseList[0].Complaint_Activity_Id__c;
                createLog(COMPLAINT, request.requestBody.toString(), response.toString());
            } else {
                response.statusCode = 202;
                response.status = AM_Constants.FAILURE_STATUS;
                response.message = AM_Constants.CASE_FAILURE_STATUS;
                createLog(COMPLAINT, request.requestBody.toString(), response.toString());
            }

        } catch (Exception ex) {
            response.statusCode = 404;
            response.status = AM_Constants.FAILURE_STATUS;
            response.message = AM_Constants.UNEXPECTED_EXCEPTION + ex.getMessage();
            createLog(COMPLAINT, request.requestBody.toString(), response.toString());
        }
        return response;
    }
}