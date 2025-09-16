public with sharing class wrcController {

    @AuraEnabled
    public static List<sObject> fetchDescriptionFromCustomSettings(String recordTypeName){
        try {
            
            String recordTypeNameCleaned = recordTypeName.replaceAll('\\s+', ''); // Remove all spaces
            recordTypeNameCleaned = recordTypeNameCleaned.replace('-', '_');    // Replace hyphens with underscores
            recordTypeNameCleaned = recordTypeNameCleaned.replace('"', ''); // Remove any double quotes
            String customSettingName = recordTypeNameCleaned + '_wrc__c';
            
            System.debug('customSettingName: ' + customSettingName);
            
            Schema.SObjectType customSettingType = Schema.getGlobalDescribe().get(customSettingName);
            
            // Ensure the custom setting exists
            if (customSettingType != null) {
                SObject customSettingSObject = customSettingType.newSObject();
                return  Database.query('SELECT Name, Description__c ,SL_No__c,Field_Api_Name__c FROM ' + customSettingName + ' Order by SL_No__c ASC');
            } else {
                return null;
            }
        }
        catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Boolean updateWrc(Warranty_Registration_Certificate__c wrc){
        try {
            update wrc;
            return true;
            
        } catch (Exception e) {
            System.debug('e'+e.getMessage());
            return false;
        }
    }

    @AuraEnabled
    public static Warranty_Registration_Certificate__c getWarrantyRegistrationData(String recordId) {
        if (String.isBlank(recordId)) {
            throw new AuraHandledException('Record ID cannot be null or empty.');
        }
        
        try {
            List<Warranty_Registration_Certificate__c> wcr = [Select Id,
            WRC_Status_1__c,WRC_Status_2__c,WRC_Status_3__c,WRC_Status_4__c,WRC_Status_5__c,WRC_Status_6__c,WRC_Status_7__c,WRC_Status_8__c,
            CL_1_Status__c,CL_2_Status__c,CL_3_Status__c,CL_4_Status__c,CL_5_Status__c,CL_6_Status__c,CL_7_Status__c,CL_8_Status__c,CL_9_Status__c
            ,CL_10_Status__c,CL_11_Status__c,CL_12_Status__c,CL_13_Status__c,CL_14_Status__c FROM Warranty_Registration_Certificate__c WHERE Id = :recordId];
            return wcr.size() > 0 ? wcr[0] : null;
        } catch (Exception e) {
            throw new AuraHandledException('An error occurred: ' + e.getMessage());
        }
    }
}