@RestResource(urlMapping='/assetDetails/*')
global with sharing class AM_AssetRESTService extends RestBaseHandler {
    
    @HttpGet
    global static ResponseHandler doGet() {
        AM_AssetRESTService service = new AM_AssetRESTService();
        return service.processGet();
    }

    public ResponseHandler processGet() {
        String machineType = request.params.get(AM_Constants.MACHINETYPE_VAR);
        String machineModel = request.params.get(AM_Constants.MACHINEMODEL_VAR);
        String serialNumber = request.params.get(AM_Constants.SERIALNUMBER_VAR);
        
        ResponseHandler response = new ResponseHandler();
        if (String.isEmpty(machineType) || String.isEmpty(machineModel) || String.isEmpty(serialNumber)) {
            response.status = AM_Constants.RESPONSE_CODE_400;
            response.statusCode = AM_Constants.RESPONSE_CODE_400_I;
            RestContext.response.statusCode = AM_Constants.RESPONSE_CODE_400_I;
            response.message = AM_Constants.RESPONSE_CODE_400_ERROR_MSG;
            return response;
        }

        List<Asset> assetRecords;
        try {
            assetRecords = [SELECT Id, Name, Customer_Name__c, Customer_Primary_Contact_Phone_Number__c,
                                   Customer_Primary_Contact_E_Mail__c, PlantName__c, PlantCity__c,
                                   PlantState__c, PlantCountry__c, Machine_Type__c, Machine_Model__c,
                                   SerialNumber, Manufacturing_Year__c, Date_of_Commission__c,
                                   AMC_Date__c, Next_Service_Due_Date__c,
                                   Service_Engineer_Last_Visit_Date__c, Service_Region__c,
                                   Service_Engineer_Name__c, Service_Engineer_Mobile_Number__c,
                                   Regional_Manager_Name__c, Regional_Manager_Mobile_No__c,
                                   Area_ManagerName__c, Area_Manager_Mobile_Number__c 
                            FROM Asset 
                            WHERE Machine_Type__c = :machineType 
                            AND Machine_Model__c = :machineModel 
                            AND SerialNumber = :serialNumber Limit 1];
        } catch (QueryException e) {
            response.status = AM_Constants.RESPONSE_CODE_500;
            response.statusCode = AM_Constants.RESPONSE_CODE_500_I;
            RestContext.response.statusCode = AM_Constants.RESPONSE_CODE_500_I;
            response.message = AM_Constants.RESPONSE_CODE_500_ERROR_MSG; + e.getMessage();
            return response;
        }

        if (assetRecords.isEmpty()) {
            response.status = AM_Constants.RESPONSE_CODE_404;
            response.statusCode = AM_Constants.RESPONSE_CODE_404_I;
            RestContext.response.statusCode = AM_Constants.RESPONSE_CODE_404_I;
            response.message = AM_Constants.RESPONSE_CODE_404_ERROR_MSG;
            return response;
        }

        response.status = AM_Constants.RESPONSE_CODE_200;
        response.statusCode = AM_Constants.RESPONSE_CODE_200_I;
        RestContext.response.statusCode = AM_Constants.RESPONSE_CODE_200_I;
        response.message = AM_Constants.RESPONSE_CODE_200_SUCCESS_MSG;
        response.salesforceId = assetRecords[0].Id;
        response.assets = assetRecords;
        return response;
    }
}