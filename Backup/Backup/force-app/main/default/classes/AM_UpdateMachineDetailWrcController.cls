public with sharing class AM_UpdateMachineDetailWrcController {

    @AuraEnabled
    public static List<PickListWrapper> getMachineTypesByAccountIdAndPlantId(String accountId, String plantId) {
        List<PickListWrapper> machineTypes = new List<PickListWrapper>();
        Set<String> machineTypesName = new Set<String>();
        try {
            List<Asset> assetList = [SELECT Id, Machine_Type__c FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantId];
            if(assetList.size() > 0 && !assetList.isEmpty()){
                for (Asset ass : assetList) {
                    if(ass.Machine_Type__c != '' && !machineTypesName.contains(ass.Machine_Type__c)){
                        machineTypesName.add(ass.Machine_Type__c);
                        PickListWrapper machineType = new PickListWrapper();
                        machineType.label = ass.Machine_Type__c;
                        machineType.value = ass.Machine_Type__c;
                        machineTypes.add(machineType);
                    }
                }
            }
        } 
        catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        return machineTypes;
    }

    @AuraEnabled
    public static List<PickListWrapper> getMachineModels(String accountId, String plantId, String machineType) {
        List<PickListWrapper> machineModels = new List<PickListWrapper>();
        Set<String> machineModelsName = new Set<String>();
        try {
            List<Asset> assetList = [SELECT Id, Machine_Model__c FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantId AND Machine_Type__c = :machineType];
            if(assetList.size() > 0 && !assetList.isEmpty()){
                for (Asset ass : assetList) {
                    if(ass.Machine_Model__c != '' && !machineModelsName.contains(ass.Machine_Model__c)){
                        machineModelsName.add(ass.Machine_Model__c);
                        PickListWrapper machineModel = new PickListWrapper();
                        machineModel.label = ass.Machine_Model__c;
                        machineModel.value = ass.Machine_Model__c;
                        machineModels.add(machineModel);
                    }
                }
            }
        } 
        catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        return machineModels;
    }

    @AuraEnabled
    public static List<PickListWrapper> getMachineSerials(String accountId, String plantId, String machineType, String machineModel) {
        List<PickListWrapper> machineSerials = new List<PickListWrapper>();
        Set<String> machineSerialsName = new Set<String>();
        try {
            List<Asset> assetList = [SELECT Id, SerialNumber FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantId AND Machine_Type__c = :machineType AND Machine_Model__c = :machineModel];
            for (Asset ass : assetList) {
                if(ass.SerialNumber != '' && !machineSerialsName.contains(ass.SerialNumber)){
                    machineSerialsName.add(ass.SerialNumber);
                    PickListWrapper machineSerial = new PickListWrapper();
                    machineSerial.label = ass.SerialNumber;
                    machineSerial.value = ass.SerialNumber;
                    machineSerials.add(machineSerial);
                }
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        return machineSerials;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper updateWrc(Warranty_Registration_Certificate__c wrcRecord, String accountId, String plantId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            List<Asset> assetList = [SELECT Id, Machine_Year__c FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantId AND Machine_Type__c = :wrcRecord.Machine_Type_Name__c AND Machine_Model__c = :wrcRecord.Machine_Model_Name__c AND SerialNumber =:wrcRecord.Machine_Serial_Number__c];
            wrcRecord.Machine_Year__c = assetList.get(0).Machine_Year__c;
            Update wrcRecord;
            wrapper.isSuccess = true;
        } 
        catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
        }
        return wrapper;
    }

    public class PickListWrapper {
        @AuraEnabled public String label { get; set; }
        @AuraEnabled public String value { get; set; }
    }
}