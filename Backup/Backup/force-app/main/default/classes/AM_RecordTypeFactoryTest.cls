@isTest
private class AM_RecordTypeFactoryTest {
    
    static testMethod void testGetRecordTypes() {

        Case testCase = new Case(Status = 'New');
        insert testCase;
        
        Map<Id, RecordType> recordTypesMap = AM_RecordTypeFactory.getRecordTypes('Case');
        
        System.assertNotEquals(null, recordTypesMap);
        System.assertNotEquals(0, recordTypesMap.size());
    }
    
    static testMethod void testGetRecordTypeIds() {

        Case testCase = new Case(Status = 'New');
        insert testCase;
        
        Set<Id> recordTypeIds = AM_RecordTypeFactory.getRecordTypeIds('Case');
        
        System.assertNotEquals(null, recordTypeIds);
        System.assertNotEquals(0, recordTypeIds.size());
    }
    
    static testMethod void testGetRecordTypeNames() {

        Case testCase = new Case(Status = 'New');
        insert testCase;
        
        Set<String> recordTypeNames = AM_RecordTypeFactory.getRecordTypeNames('Case');
        
        System.assertNotEquals(null, recordTypeNames);
        System.assertNotEquals(0, recordTypeNames.size());
    }
    
    static testMethod void testGetRecordTypeIdByName() {
        String recordTypeName = 'Activity';
        Id recordTypeId = AM_RecordTypeFactory.getRecordTypeIdByName('Case', recordTypeName);

        Case testCase = new Case(Status = 'New',RecordTypeId=recordTypeId);
        insert testCase;

        System.assertNotEquals(null, recordTypeId);
    }
    
    static testMethod void testGetRecordTypeIdByDevName() {
        String recordTypeDevName = 'Activity';
        Id recordTypeId = AM_RecordTypeFactory.getRecordTypeIdByDevName('Case', recordTypeDevName);

        Case testCase = new Case(Status = 'New',RecordTypeId=recordTypeId);
        insert testCase;
        System.assertNotEquals(null, recordTypeId);
    }
        
    static testMethod void testGetRecordTypeIdsByNames() {

        Case testCase = new Case(Status = 'New');
        insert testCase;
        
        Set<String> recordTypeNames = new Set<String>{'Activity'};

        Set<Id> recordTypeIds = AM_RecordTypeFactory.getRecordTypeIdsByNames('Case', recordTypeNames);
        
        System.assertNotEquals(null, recordTypeIds);
        System.assertNotEquals(0, recordTypeIds.size());
    }
    
    static testMethod void testGetRecordTypeIdsByDevNames() {

        Case testCase = new Case(Status = 'New');
        insert testCase;

        Set<String> recordTypeDevNames = new Set<String>{'Activity'}; 
        
        Set<Id> recordTypeIds = AM_RecordTypeFactory.getRecordTypeIdsByDevNames('Case', recordTypeDevNames);
        
        System.assertNotEquals(null, recordTypeIds);
        System.assertNotEquals(0, recordTypeIds.size());
    }
        
    static testMethod void testGetRecordTypeIdNameMapByNames() {

        Case testCase = new Case(Status = 'New');
        insert testCase;

        Set<String> recordTypeNames = new Set<String>{'Activity'};
        
        Map<Id, String> recordTypeIdNameMap = AM_RecordTypeFactory.getRecordTypeIdNameMapByNames('Case', recordTypeNames);
        
        System.assertNotEquals(null, recordTypeIdNameMap);
        System.assertNotEquals(0, recordTypeIdNameMap.size());
    }
    
    static testMethod void testGetRecordTypeNameIdMapByNames() {

        Case testCase = new Case(Status = 'New');
        insert testCase;

        Set<String> recordTypeNames = new Set<String>{'Activity'}; 
        
        Map<String, Id> recordTypeNameIdMap = AM_RecordTypeFactory.getRecordTypeNameIdMapByNames('Case', recordTypeNames);
        
        System.assertNotEquals(null, recordTypeNameIdMap);
        System.assertNotEquals(0, recordTypeNameIdMap.size());
    }
}