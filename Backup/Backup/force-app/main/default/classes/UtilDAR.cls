public without sharing class UtilDAR {
    public static Id getRecordTypeIdByName(String sObjectApiName, String recordTypeName) {
        // Ensure the sObjectApiName and recordTypeName are not null or empty
        if (String.isBlank(sObjectApiName)) {
            throw new IllegalArgumentException('SObject API Name cannot be null or empty');
        }
        if (String.isBlank(recordTypeName)) {
            throw new IllegalArgumentException('Record Type Name cannot be null or empty');
        }
        
        // Query the RecordType object to get the Id of the specified record type
        try {
            RecordType rt = [
                SELECT Id 
                FROM RecordType 
                WHERE SObjectType = :sObjectApiName 
                AND Name = :recordTypeName 
                LIMIT 1
            ];
            return rt.Id;
        } catch (Exception e) {
            // Handle the case where no RecordType is found
            throw new IllegalArgumentException('No Record Type found for the specified name: ' + recordTypeName + ' for the object: ' + sObjectApiName);
        }
    }
    @AuraEnabled
    public static String getRecordTypeName(Id recordTypeId, String sObjectName) {
        String recordTypeName = '';
        if(recordTypeId == null){
            List<Schema.RecordTypeInfo> recordTypeInfoList = Case.SObjectType.getDescribe().getRecordTypeInfos();
            String defaultRecordTypeId = '';
            for(RecordTypeInfo info: recordTypeInfoList) {
                if(info.isDefaultRecordTypeMapping()){
                    defaultRecordTypeId = info.getRecordTypeId();
                    recordTypeName = info.getName();
                    break;
                }
            }
            System.debug('DefaultRecordTypeId-' + defaultRecordTypeId); 
            System.debug('RecordTypeName:' + recordTypeName); 
        }
        else{
            system.debug('recordType'+recordTypeId);
            system.debug('sObjectName'+sObjectName);
            try {
                // Query the RecordType object to get the Record Type Name
                RecordType recordType = [SELECT Name FROM RecordType WHERE Id = :recordTypeId AND SObjectType = :sObjectName LIMIT 1];
                
                // Set the Record Type Name to the return variable
                recordTypeName = recordType.Name;
                system.debug(recordTypeName);
            } catch (Exception e) {
                // Handle any exceptions
                System.debug('Error: ' + e.getMessage());
            }
        }
        // Return the Record Type Name
        return recordTypeName;
    }

 @AuraEnabled
    public static String getDARRecordTypeName(Id recordTypeId, String sObjectName) {
        String recordTypeName = '';
        if(recordTypeId == null){
            List<Schema.RecordTypeInfo> recordTypeInfoList = AM_Travel__c.SObjectType.getDescribe().getRecordTypeInfos();
            String defaultRecordTypeId = '';
            for(RecordTypeInfo info: recordTypeInfoList) {
                if(info.isDefaultRecordTypeMapping()){
                    defaultRecordTypeId = info.getRecordTypeId();
                    recordTypeName = info.getName();
                    break;
                }
            }
            System.debug('DefaultRecordTypeId-' + defaultRecordTypeId); 
            System.debug('RecordTypeName:' + recordTypeName); 
        }
        else{
            system.debug('recordType'+recordTypeId);
            system.debug('sObjectName'+sObjectName);
            try {
                // Query the RecordType object to get the Record Type Name
                RecordType recordType = [SELECT Name FROM RecordType WHERE Id = :recordTypeId AND SObjectType = :sObjectName LIMIT 1];
                
                // Set the Record Type Name to the return variable
                recordTypeName = recordType.Name;
                system.debug(recordTypeName);
            } catch (Exception e) {
                // Handle any exceptions
                System.debug('Error: ' + e.getMessage());
            }
        }
        // Return the Record Type Name
        return recordTypeName;
    }
    /*@AuraEnabled(cacheable=true)
    public static List<RecordType> getDefaultRecordType(String objectApiName) {
        return [SELECT Id, Name FROM RecordType WHERE SObjectType = :objectApiName AND isActive = true];
    }*/
	
    @AuraEnabled(cacheable=true)
    public static List<RecordType> getDefaultRecordType(String objectApiName) {
        // Fetch all active record types for the given object
        List<RecordType> allRecordTypes = [SELECT Id, Name FROM RecordType WHERE SObjectType = :objectApiName AND isActive = true];
        
        // Describe the object to get user-accessible record types
        Map<Id, Schema.RecordTypeInfo> recordTypeInfoMap = Schema.getGlobalDescribe()
            .get(objectApiName)
            .getDescribe()
            .getRecordTypeInfosById();
        
        // Filter the record types based on user access
        List<RecordType> accessibleRecordTypes = new List<RecordType>();
        for (RecordType rt : allRecordTypes) {
            Schema.RecordTypeInfo rtInfo = recordTypeInfoMap.get(rt.Id);
            if (rtInfo != null && rtInfo.isAvailable()) {
                accessibleRecordTypes.add(rt);
            }
        }
        
        return accessibleRecordTypes;
    }

}