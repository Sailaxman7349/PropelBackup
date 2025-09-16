@isTest
private class AM_CaseActionControllerTest {
    @testSetup
    static void setupData() {
        
        Account testAccount = TestDataFactory.buildAccount('Test Account');
        insert testAccount;
        
        Plant__c testPlant = new Plant__c(
            Name = 'Plant 1',
            Customer__c = testAccount.Id
        );
        insert testPlant;
        
        Asset asset1 = new Asset(
            AccountId = testAccount.Id, 
            Name = 'Asset1',
            Machine_Type__c = 'HYDRO CYCLONE',
            Machine_Model__c = 'HC100',
            SerialNumber = 'HC10000',
            Plant__c = testPlant.Id
        );
        
        insert asset1;
    }
    @isTest
    static void testGetAssetsByAccountId() {
        
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        Test.startTest();
        List<AM_CaseActionController.PickListWrapper> plantNames = AM_CaseActionController.getAssetsByAccountId(acc.Id);
        Test.stopTest();
        assert.areEqual('Plant 1', plantNames[0].label);
    }
    @isTest
    static void testGetSelectedMachineTypes() {
        
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1]; 
        
        Test.startTest();
        List<AM_CaseActionController.PickListWrapper> machineTypes = AM_CaseActionController.getMachineTypesByAccountIdAndPlantName(acc.Id, Plant.Id);
        Test.stopTest();
        assert.areEqual('HYDRO CYCLONE', machineTypes[0].value);
    }
    
    @isTest
    static void testGetMachineModels() {
        
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        String selectedMachineType ='HYDRO CYCLONE';
        
        Test.startTest();
        List<AM_CaseActionController.PickListWrapper> machineModels = AM_CaseActionController.getMachineModels(acc.Id, Plant.Id, selectedMachineType);
        Test.stopTest();
        
        assert.areEqual('HC100', machineModels[0].value);
    }
    
    @isTest
    static void testGetActivityMachineSerials() {
        
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        system.debug('AccountId:' + acc.Id);
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        system.debug('PlantId:' + Plant.Id);
        
        String selectedMachineType ='HYDRO CYCLONE';
        String selectedMachineModels =  'HC100';
        List<Asset> assets = [SELECT Id, SerialNumber FROM Asset WHERE AccountId = :acc.Id AND Plant__c = :Plant.Id AND Machine_Type__c =:selectedMachineType AND Machine_Model__c =:selectedMachineModels];
        
        
        Test.startTest();
        List<AM_CaseActionController.PickListWrapper> machineSerials = AM_CaseActionController.getMachineSerials(acc.Id, Plant.Id, selectedMachineType, selectedMachineModels);
        Test.stopTest();
        
        assert.areEqual('HC10000', machineSerials[0].value);
        
    }
    
    @isTest
    static void testCaseRecordDML_InsertActivity() {
        // Insert Account
        Account acc = TestDataFactory.buildAccount('Test Account');
        insert acc;
        
        // Insert Plant
        Plant__c plant = new Plant__c(Name = 'Test Plant', Customer__c = acc.Id);
        insert plant;
        
        // Insert Assets associated with the Account and Plant
        List<Asset> assets = new List<Asset>{
            new Asset(AccountId = acc.Id, Name = 'Asset 1', Plant__c = plant.Id, Machine_Type__c = 'HYDRO CYCLONE', Machine_Model__c = 'HC100', SerialNumber = 'HC10000'),
                new Asset(AccountId = acc.Id, Name = 'Asset 2', Plant__c = plant.Id, Machine_Type__c = 'AIR CLASSIFIER', Machine_Model__c = 'AVAC100', SerialNumber = 'SN002')
                };
                    insert assets;
        
        String selectedMachineTypes = 'HYDRO CYCLONE, AIR CLASSIFIER';
        String selectedMachineModels = 'HC100, AVAC100';
        String selectedMachineSerialNumber = 'HC10000, SN002';
        
        Case activityCase = new Case(
            RecordTypeId = UtilDAR.getRecordTypeIdByName('Case', 'Activity'),
            Activity_Description__c = 'Civil Marking',
            AccountId = acc.Id,
            Plant__c = plant.Id,
            Machine_Type_Name__c = selectedMachineTypes,
            Machine_Model_Name__c = selectedMachineModels,
            Machine_Serial_Number__c = selectedMachineSerialNumber  
        );
        
        Test.startTest();
        LWCServerCalloutWrapper result = AM_CaseActionController.caseRecordDML(activityCase, true, false);
        Test.stopTest();
        
        System.assert(result.isSuccess, 'Insert should be successful.');
    }
    @isTest
    static void testCaseRecordDML_UpdateActivity() {
        // Insert Account
        Account acc = TestDataFactory.buildAccount('Test Account');
        insert acc;
        
        // Insert Plant
        Plant__c plant = new Plant__c(Name = 'Test Plant', Customer__c = acc.Id);
        insert plant;
        
        // Insert Assets associated with the Account and Plant
        List<Asset> assets = new List<Asset>{
            new Asset(AccountId = acc.Id, Name = 'Asset 1', Plant__c = plant.Id, Machine_Type__c = 'HYDRO CYCLONE', Machine_Model__c = 'HC100', SerialNumber = 'HC10000'),
                new Asset(AccountId = acc.Id, Name = 'Asset 2', Plant__c = plant.Id, Machine_Type__c = 'AIR CLASSIFIER', Machine_Model__c = 'AVAC100', SerialNumber = 'SN002')
                };
                    insert assets;
        
        // Insert an initial Case record
        String initialMachineTypes = 'HYDRO CYCLONE';
        String initialMachineModels = 'HC100';
        String initialMachineSerialNumber = 'HC10000';
        
        Case activityCase = new Case(
            RecordTypeId = UtilDAR.getRecordTypeIdByName('Case', 'Activity'),
            Activity_Description__c = 'Civil Marking',
            AccountId = acc.Id,
            Plant__c = plant.Id,
            Machine_Type_Name__c = initialMachineTypes,
            Machine_Model_Name__c = initialMachineModels,
            Machine_Serial_Number__c = initialMachineSerialNumber
        );
        insert activityCase;
        
        // Update Case fields
        activityCase.Machine_Type_Name__c = 'HYDRO CYCLONE, AIR CLASSIFIER';
        activityCase.Machine_Model_Name__c = 'HC100, AVAC100';
        activityCase.Machine_Serial_Number__c = 'HC10000, SN002';
        
        // Execute the method for update operation
        Test.startTest();
        LWCServerCalloutWrapper result = AM_CaseActionController.caseRecordDML(activityCase, false, true);
        Test.stopTest();
        
        // Assertions
        System.assert(result.isSuccess, 'Update should be successful.');
        
        // Verify updated values in the database
        Case updatedCase = [SELECT Machine_Type_Name__c, Machine_Model_Name__c, Machine_Serial_Number__c 
                            FROM Case WHERE Id = :activityCase.Id];
        System.assertEquals('HYDRO CYCLONE, AIR CLASSIFIER', updatedCase.Machine_Type_Name__c, 'Machine Type should be updated');
        System.assertEquals('HC100, AVAC100', updatedCase.Machine_Model_Name__c, 'Machine Model should be updated');
        System.assertEquals('HC10000, SN002', updatedCase.Machine_Serial_Number__c, 'Machine Serial Number should be updated');
    }
    @isTest
    static void testCaseRecordDML_Insert() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        system.debug('AccountId:' + acc.Id);
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        system.debug('PlantId:' + Plant.Id);
        
        String selectedMachineType ='HYDRO CYCLONE';
        String selectedMachineModels =  'HC100';
        
        // Create a new Case
        Case newCase = new Case(
            RecordTypeId = UtilDAR.getRecordTypeIdByName('Case', 'Complaint'),
            AccountId = acc.Id,
            Plant__c = plant.Id,
            Machine_Model_Name__c = selectedMachineModels,
            Machine_Serial_Number__c = '12345',
            Machine_Type_Name__c = selectedMachineType
        );
        
        // Insert case using the method
        LWCServerCalloutWrapper result = AM_CaseActionController.caseRecordDML(newCase, true, false);
        
        // Assertions
        System.assert(result.isSuccess, 'Case should be inserted successfully.');
    }
    
    @isTest
    static void testCaseRecordDML_Update() {
        // Retrieve the created setup data
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        system.debug('AccountId:' + acc.Id);
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        system.debug('PlantId:' + Plant.Id);
        
        String selectedMachineType ='HYDRO CYCLONE';
        String selectedMachineModels =  'HC100';
        
        // Create a new Case
        Case newCase = new Case(
            RecordTypeId = UtilDAR.getRecordTypeIdByName('Case', 'Complaint'),
            AccountId = acc.Id,
            Plant__c = plant.Id,
            Machine_Model_Name__c = selectedMachineModels,
            Machine_Serial_Number__c = '12345',
            Machine_Type_Name__c = selectedMachineType
        );
        insert newCase;
        
        // Update case using the method
        newCase.Machine_Serial_Number__c = '7809';
        LWCServerCalloutWrapper result = AM_CaseActionController.caseRecordDML(newCase, false, true);
        
        // Assertions
        System.assert(result.isSuccess, 'Case should be updated successfully.');
    }
}