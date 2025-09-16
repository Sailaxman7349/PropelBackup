public without sharing class AM_CaseActionController {
    public class PickListWrapper {
        @AuraEnabled
        public String label { get; set; }
        @AuraEnabled
        public String value { get; set; }
    }
    
    // @AuraEnabled(cacheable=true)
    // public static List<PickListWrapper> getRecordTypes(String sObjectName) {
    //     List<PickListWrapper> recordTypeList = new List<PickListWrapper>();
    //     try {
    //         Schema.SObjectType sObjectType = Schema.getGlobalDescribe().get(sObjectName);
    //         if (sObjectType != null) {
    //             Map<String, Schema.RecordTypeInfo> recordTypesMap = sObjectType.getDescribe().getRecordTypeInfosByName();
    //             for (String recordTypeName : recordTypesMap.keySet()) {
    //                 Schema.RecordTypeInfo recordTypeInfo = recordTypesMap.get(recordTypeName);
    //                 if (recordTypeInfo.isAvailable() && recordTypeInfo.isActive()) {
    //                     PickListWrapper recordTypeInfoWrapper = new PickListWrapper();
    //                     recordTypeInfoWrapper.label = recordTypeInfo.getName();
    //                     recordTypeInfoWrapper.value = recordTypeInfo.getRecordTypeId();
    //                     recordTypeList.add(recordTypeInfoWrapper);
    //                 }
    //             }
    //         }
    //     } catch (Exception e) {
    //         // Handle the exception as needed
    //     }
    //     return recordTypeList;
    // }

    @AuraEnabled
    public static boolean checkPlantisAmcOrOmc(String plantId) {
    try {
        Plant__c plant = [SELECT Service_Type__c FROM Plant__c WHERE Id = :plantId LIMIT 1];
        return plant.Service_Type__c == 'AMC' || plant.Service_Type__c == 'OMC';
    } catch (Exception e) {
        System.debug('Error: ' + e.getMessage());
        return false; // Return false in case of an exception
    }
}
    @AuraEnabled
    public static List<PickListWrapper> getAssetsByAccountId(String accountId) {
        List<PickListWrapper> plantNames = new List<PickListWrapper>();
        try {
            for(Plant__c pl : [SELECT Id, Name FROM Plant__c WHERE Customer__c = :accountId]){
                PickListWrapper plantName = new PickListWrapper();
                plantName.label = pl.Name;
                plantName.value = pl.Id;
                plantNames.add(plantName);
            }
        } catch (Exception e) {
            // Optionally log the exception
            System.debug('Error: ' + e.getMessage());
        }
        return plantNames;
    }
    @AuraEnabled
    public static List<PickListWrapper> getMachineTypesByAccountIdAndPlantName(String accountId, String plantName) {
        List<PickListWrapper> machineTypes = new List<PickListWrapper>();
        Set<String> machineTypesName = new Set<String>();
        try {
            for (Asset ass : [SELECT Id, Machine_Type__c FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantName]) {
                if(ass.Machine_Type__c != '' && !machineTypesName.contains(ass.Machine_Type__c)){
                    machineTypesName.add(ass.Machine_Type__c);
                    PickListWrapper machineType = new PickListWrapper();
                    machineType.label = ass.Machine_Type__c;
                    machineType.value = ass.Machine_Type__c;
                    machineTypes.add(machineType);
                }
                
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        return machineTypes;
    }
    @AuraEnabled
    public static List<PickListWrapper> getMachineModels(String accountId, String plantName, String machineType) {
        List<PickListWrapper> machineModels = new List<PickListWrapper>();
        Set<String> machineModelsName = new Set<String>();
        try {
            for (Asset ass : [SELECT Id, Machine_Model__c FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantName AND Machine_Type__c = :machineType]) {
                if(ass.Machine_Model__c != '' && !machineModelsName.contains(ass.Machine_Model__c)){
                    machineModelsName.add(ass.Machine_Model__c);
                    PickListWrapper machineModel = new PickListWrapper();
                    machineModel.label = ass.Machine_Model__c;
                    machineModel.value = ass.Machine_Model__c;
                    machineModels.add(machineModel);
                }
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        return machineModels;
    }
    @AuraEnabled
    public static List<PickListWrapper> getMachineSerials(String accountId, String plantName, String machineType, String machineModel) {
        List<PickListWrapper> machineSerials = new List<PickListWrapper>();
        Set<String> machineSerialsName = new Set<String>();
        try {
            for (Asset ass : [SELECT Id, SerialNumber FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantName AND Machine_Type__c = :machineType AND Machine_Model__c = :machineModel]) {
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
    public static LWCServerCalloutWrapper caseRecordDML(Case cs,Boolean isInsert,Boolean isUpdate){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        String assetLinks = ''; 
        List<Activity_Case_Asset__c> ActivityCaseAssetList = new List<Activity_Case_Asset__c>();
        
        try {
            
            List<String> machineTypes = new List<String>();
            List<String> machineModels = new List<String>();
            List<String> machineSerials = new List<String>();
            
            if (cs.RecordTypeId == UtilDAR.getRecordTypeIdByName('Case', 'Activity')) { 
                if (cs.Machine_Type_Name__c != null) {
                    machineTypes = cs.Machine_Type_Name__c.split(',');
                }
                if (cs.Machine_Model_Name__c != null) {
                    machineModels = cs.Machine_Model_Name__c.split(',');
                }
                if (cs.Machine_Serial_Number__c != null) {
                    machineSerials = cs.Machine_Serial_Number__c.split(',');
                }
                
                for (Integer i = 0; i < machineTypes.size(); i++) {
                    machineTypes[i] = machineTypes[i].trim();
                }
                
                for (Integer i = 0; i < machineModels.size(); i++) {
                    machineModels[i] = machineModels[i].trim();
                }
                
                for (Integer i = 0; i < machineSerials.size(); i++) {
                    machineSerials[i] = machineSerials[i].trim();
                }
                
                Set<Id> assetIds = new Set<Id>();
                
                List<Asset> assetList = [SELECT Id, Name FROM Asset WHERE 
                                         Plant__c = :cs.Plant__c AND 
                                         Machine_Type__c IN :machineTypes AND 
                                         Machine_Model__c IN :machineModels AND 
                                         SerialNumber IN :machineSerials];
                system.debug('Assets:' + assetList);
                
                if (assetList.size() > 0) {
                        cs.AssetId = assetList[0].Id;
                    }
                
                for (Asset asset : assetList) {
                    assetIds.add(asset.Id);
                    Activity_Case_Asset__c caseAsset = new Activity_Case_Asset__c(
                        Case__c = cs.Id,
                        Asset__c = asset.Id
                    );
                    ActivityCaseAssetList.add(caseAsset);
                    //String baseUrl = URL.getOrgDomainUrl().toExternalForm() + '/lightning/r/Asset/';
                    String baseUrl = URL.getOrgDomainUrl().toExternalForm() + '/';
                    //assetLinks += '<a href="' + baseUrl + asset.Id + '" target="_blank">' + asset.Name + ' (' + asset.Id + ')</a><br/>';
                    assetLinks += '<a href="' + baseUrl + asset.Id + '" target="_blank">' + asset.Name + '</a><br/>';
                }
                if (!ActivityCaseAssetList.isEmpty()) {
                    insert ActivityCaseAssetList;
                }
                
            } else if (cs.RecordTypeId == UtilDAR.getRecordTypeIdByName('Case', 'Complaint')){     
                List<Case> csRec = [SELECT Id, Plant__c, Machine_Model_Name__c, Machine_Serial_Number__c, Machine_Type_Name__c 
                    FROM Case WHERE Id = :cs.Id];
                if (!csRec.isEmpty()) {
    				Case fetchedCase = csRec[0]; // Get the first record
    				cs.Plant__c = cs.Plant__c == null ? fetchedCase.Plant__c : cs.Plant__c;
    				cs.Machine_Model_Name__c = cs.Machine_Model_Name__c == null ? fetchedCase.Machine_Model_Name__c : cs.Machine_Model_Name__c;
    				cs.Machine_Serial_Number__c = cs.Machine_Serial_Number__c == null ? fetchedCase.Machine_Serial_Number__c : cs.Machine_Serial_Number__c;
    				cs.Machine_Type_Name__c = cs.Machine_Type_Name__c == null ? fetchedCase.Machine_Type_Name__c : cs.Machine_Type_Name__c;
                }
                if (cs.Plant__c != null && cs.Machine_Model_Name__c != null && cs.Machine_Serial_Number__c != null && cs.Machine_Type_Name__c != null) {
                    List<Asset> assetList = [SELECT Id FROM Asset WHERE Plant__c = :cs.Plant__c AND Machine_Model__c = :cs.Machine_Model_Name__c AND SerialNumber = :cs.Machine_Serial_Number__c AND Machine_Type__c = :cs.Machine_Type_Name__c];
                    System.debug('Asset List: ' + assetList);
                    
                    if (assetList.size() > 0) {
                        cs.AssetId = assetList[0].Id;
                    }
                }
            }
            cs.Activity_Asset_Ids__c = assetLinks;
            System.debug('Asset Links: ' + assetLinks);
            
            if(isInsert){
                if (cs.Activity_Description__c == 'Daily Plant Performance Monitoring'
                       				|| cs.Activity_Description__c == 'Spare Material Request' || cs.Activity_Description__c == 'Spare Consumption Request'	) {
                        String userId = UserInfo.getUserId();
                        List<User> us = [SELECT ID,Region__c FROM User WHERE Id = :userId];
                        cs.Complaint_Allocated_To_Region__c = us[0].Region__c;
                        cs.Engineer_allocation_for_Visit__c = UserInfo.getUserId();
                        if(cs.Activity_Description__c == 'Daily Plant Performance Monitoring'){
                            	cs.DPPM_Stage__c = 'New';
                               List<Plant_AMC_OMC__c> plant = [SELECT Id, Plant__c, Active__c FROM Plant_AMC_OMC__c WHERE Plant__c = :cs.Plant__c AND Active__c = true Limit 1];
                            	if(plant.size() > 0){
                                	cs.Plant_AMC_OMC__c = plant[0].Id;
                            	}
                        }else if(cs.Activity_Description__c == 'Spare Material Request' || cs.Activity_Description__c == 'Spare Consumption Request'){
                            cs.Spare_Stage__c = 'New';
                        }
                    } 
                Insert cs;
                if (cs.RecordTypeId == UtilDAR.getRecordTypeIdByName('Case', 'Activity')) { 
                    for(Activity_Case_Asset__c ca: ActivityCaseAssetList){
                        ca.Case__c = cs.Id;
                    }
                }
                update ActivityCaseAssetList;
                // Query the owner of the newly inserted case
                Case insertedCase = [SELECT OwnerId,Activity_Description__c FROM Case WHERE Id = :cs.Id LIMIT 1];
                system.debug('Inserted Case:'+insertedCase);
                
                // Check if the case owner is not the current user
                if (insertedCase.OwnerId != UserInfo.getUserId()) {
                    // Get the current user's role
                    User currentUser = [SELECT Id, UserRole.Name FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
                    system.debug('Current User:'+ currentUser);
                    
                    // Create a CaseShare record to provide appropriate access based on the user's role
                    CaseShare csShare = new CaseShare();
                    csShare.CaseId = cs.Id;
                    system.debug('Case Id:' +csShare.CaseId);
                    csShare.UserOrGroupId = UserInfo.getUserId(); // Assigning the current user
                    
                    // Check if the user has the 'SERVICE_ENGINEER_AMC' role
                    if (currentUser.UserRole.Name == 'SERVICE ENGINEER - AMC & OMC' || cs.Activity_Description__c == 'Daily Plant Performance Monitoring'
                       				|| cs.Activity_Description__c == 'Spare Material Request' || cs.Activity_Description__c == 'Spare Consumption Request'	) {
                        csShare.CaseAccessLevel = 'Edit'; // Provide edit access
                    } else {
                        csShare.CaseAccessLevel = 'Read'; // Provide read access
                    }
                    
                    // Insert the case share record
                    insert csShare;
                }
                
                
                wrapper.isSuccess = true;
                wrapper.result = cs;
            }else if(isUpdate){
                
                system.debug('Case Id:' + cs.Id);
                Case updatedCaseRecord = [SELECT Id, Plant__c,Machine_Type_Name__c, Machine_Model_Name__c, Machine_Serial_Number__c FROM Case Where Id = :cs.Id];
                
                List<String> updatedMachineTypes = new List<String>();
                List<String> updatedMachineModels = new List<String>();
                List<String> updatedMachineSerials = new List<String>();
                system.debug('Test');
                if (cs.RecordTypeId == UtilDAR.getRecordTypeIdByName('Case', 'Activity')) {
                    
                    if (cs.Machine_Type_Name__c != null) {
                        updatedMachineTypes = cs.Machine_Type_Name__c.split(',');
                    }
                    if (cs.Machine_Model_Name__c != null) {
                        updatedMachineModels = cs.Machine_Model_Name__c.split(',');
                    }
                    if (cs.Machine_Serial_Number__c != null) {
                        updatedMachineSerials = cs.Machine_Serial_Number__c.split(',');
                    }
                    
                    for (Integer i = 0; i < updatedMachineTypes.size(); i++) {
                        updatedMachineTypes[i] = updatedMachineTypes[i].trim();
                    }
                    for (Integer i = 0; i < updatedMachineModels.size(); i++) {
                        updatedMachineModels[i] = updatedMachineModels[i].trim();
                    }
                    for (Integer i = 0; i < updatedMachineTypes.size(); i++) {
                        updatedMachineSerials[i] = updatedMachineSerials[i].trim();
                    }
                     system.debug('Updated Machine Types:' + updatedMachineTypes);
                     system.debug('Updated Machine Models:' + updatedMachineModels);
                     system.debug('Updated Machine Serials:' + updatedMachineSerials);
                    
                    List<Asset> updatedAssetList = [SELECT Id, Name FROM Asset WHERE 
                                                    Plant__c = :updatedCaseRecord.Plant__c AND 
                                                    Machine_Type__c IN :updatedMachineTypes AND 
                                                    Machine_Model__c IN :updatedMachineModels AND 
                                                    SerialNumber IN :updatedMachineSerials];
                    system.debug('Assets:' + updatedAssetList);
                    
                    List<Activity_Case_Asset__c> existingJunctions = [
                        SELECT Id, Asset__c 
                        FROM Activity_Case_Asset__c 
                        WHERE Case__c = :cs.Id
                    ];
                    system.debug('Old Assets:'+ existingJunctions);
                    
                    List<Activity_Case_Asset__c> junctionsToDelete = new List<Activity_Case_Asset__c>();
                    
                    Set<Id> updatedAssetIds = new Set<Id>();
                    for (Asset asset : updatedAssetList) {
                        updatedAssetIds.add(asset.Id);
                    }
                    system.debug('Updated Assets:'+ updatedAssetIds);
                    for (Activity_Case_Asset__c junction : existingJunctions) {
                        if (!updatedAssetIds.contains(junction.Asset__c)) {
                            junctionsToDelete.add(junction);
                        }
                    }
                    if (!junctionsToDelete.isEmpty()) {
                        system.debug('Assets to Delete:'+ junctionsToDelete);
                        delete junctionsToDelete;
                    }
                    
                    List<Activity_Case_Asset__c> junctionsToInsert = new List<Activity_Case_Asset__c>();
                    
                    for (Asset asset : updatedAssetList) {
                        Boolean exists = false;
                        
                        for (Activity_Case_Asset__c junction : existingJunctions) {
                            if (junction.Asset__c == asset.Id) {
                                exists = true;
                                break;
                            }
                        }
                        
                        if (!exists) {
                            Activity_Case_Asset__c newJunction = new Activity_Case_Asset__c(
                                Case__c = cs.Id,
                                Asset__c = asset.Id
                            );
                            junctionsToInsert.add(newJunction);
                        }
                    }
                    if (!junctionsToInsert.isEmpty()) {
                        system.debug('Assets to Insert:'+ junctionsToInsert);
                        insert junctionsToInsert;
                    }
                    
                    String updatedAssetLinks = '';
                    String baseUrl = URL.getOrgDomainUrl().toExternalForm() + '/';
                    for (Asset asset : updatedAssetList) {
                        updatedAssetLinks += '<a href="' + baseUrl + asset.Id + '" target="_blank">' + asset.Name + '</a><br/>';
                    }
                    
                    system.debug('Asset Links: ' + updatedAssetLinks);
                    cs.Activity_Asset_Ids__c = updatedAssetLinks;
                }                
                
                User currentUser = [SELECT Id, UserRole.Name FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
                CaseShare csShare = new CaseShare();
                csShare.CaseId = cs.Id;
                system.debug('Case Id:' +csShare.CaseId);
                csShare.UserOrGroupId = UserInfo.getUserId();
                if (currentUser.UserRole.Name == 'AMC & OMC COORDINATOR') {
                    csShare.CaseAccessLevel = 'Edit'; 
                } 
                update cs;
                wrapper.isSuccess = true;
                wrapper.result = cs;
            } 
        }catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
            wrapper.isSuccess = false;
            throw new AuraHandledException('Operation failed: ' + e.getMessage());
        }
        return wrapper;
    }
}