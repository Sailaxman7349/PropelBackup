public with sharing class AM_RecordTypeFactory {
    // Record Types Related Utilities - SOQL
    private static map<string, map<Id, RecordType>> mapAllRecordTypes;
 
    private static map<string, map<Id, RecordType>> loadRecordTypes(string objectName) {
        if(mapAllRecordTypes == null) {
            mapAllRecordTypes = new map<string, map<Id, RecordType>>();
        }
    
        if(!mapAllRecordTypes.containsKey(objectName)) {
            map<Id, Schema.RecordType> mapRecordType = new map<Id, Schema.RecordType>();
            for(RecordType recType : [select Id, Name, DeveloperName, SobjectType from RecordType where sObjectType = :objectName]) {
                mapRecordType.put(recType.Id, recType);
            }
            mapAllRecordTypes.put(objectName, mapRecordType);
        }
        return mapAllRecordTypes;
    }
    
    public static map<Id, RecordType> getRecordTypes(string objectName) {
        return (loadRecordTypes(objectName)).get(objectName);
    }
    
    public static set<Id> getRecordTypeIds(string objectName) {
        set<Id> setRecordTypeIds = new set<Id>();
        for(RecordType recType : (loadRecordTypes(objectName)).get(objectName).values()) {
            setRecordTypeIds.add(recType.Id);
        }
        return setRecordTypeIds;
    }
    
    public static set<string> getRecordTypeNames(string objectName) {
        set<string> setRecordTypeNames = new set<string>();
        for(RecordType recType : (loadRecordTypes(objectName)).get(objectName).values()) {
            setRecordTypeNames.add(recType.Name);
        }
        return setRecordTypeNames;
    }
    
    public static Id getRecordTypeIdByName(string objectName, string recordTypeName) {
        Id recordTypeId;
        for(RecordType recType : (loadRecordTypes(objectName)).get(objectName).values()) {
             if(recType.Name == recordTypeName) {
                recordTypeId = recType.Id;
                break;
            }
        }
        return recordTypeId;
    }
    
    public static Id getRecordTypeIdByDevName(string objectName, string recordTypeName) {
        Id recordTypeId;
        for(RecordType recType : (loadRecordTypes(objectName)).get(objectName).values()) {
            if(recType.DeveloperName == recordTypeName) {
                recordTypeId = recType.Id;
                break;
            }
        }
        return recordTypeId;
    }
        
    public static set<Id> getRecordTypeIdsByNames(string objectName, set<string> setRecordTypeNames) {
        set<Id> setRecordTypeIds = new set<Id>();
        for(RecordType recType : (loadRecordTypes(objectName)).get(objectName).values()) {
            if(setRecordTypeNames.contains(recType.Name)) {
                setRecordTypeIds.add(recType.Id);
            }
        }
        return setRecordTypeIds;
    }
    
    public static set<Id> getRecordTypeIdsByDevNames(string objectName, set<string> setRecordTypeDevNames) {
        set<Id> setRecordTypeIds = new set<Id>();
        for(RecordType recType : (loadRecordTypes(objectName)).get(objectName).values()) {
            if(setRecordTypeDevNames.contains(recType.DeveloperName)) {
                setRecordTypeIds.add(recType.Id);
            }
        }
        return setRecordTypeIds;
    }
        
    public static map<Id, string> getRecordTypeIdNameMapByNames(string objectName, set<string> setRecordTypeNames) {
        map<Id, string> mapRecordTypes = new map<Id, string>();
        for(RecordType recType : (loadRecordTypes(objectName)).get(objectName).values()) {
            if(setRecordTypeNames.contains(recType.Name)) {
                mapRecordTypes.put(recType.Id, recType.Name);
            }
        }
        return mapRecordTypes;
    }
    
    public static map<string, Id> getRecordTypeNameIdMapByNames(string objectName, set<string> setRecordTypeNames) {
        map<string, Id> mapRecordTypes = new map<string, Id>();
        for(RecordType recType : (loadRecordTypes(objectName)).get(objectName).values()) {
            if(setRecordTypeNames.contains(recType.Name)) {
                mapRecordTypes.put(recType.Name, recType.Id);
            }
        }
        return mapRecordTypes;
    }    
}