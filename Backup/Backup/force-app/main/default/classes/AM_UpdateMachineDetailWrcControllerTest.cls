@isTest
public with sharing class AM_UpdateMachineDetailWrcControllerTest {
    @testSetup
    static void setupData() {
        Account testAccount = TestDataFactory.buildAccount('Test WRC Account');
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

        Contact contactRecord = TestDataFactory.buildContact('WRC', 'Contact 1', 'wrc@wrctest.com', testAccount.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(testAccount.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        RecordType recordType1 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'JAW_AVJ' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcJc = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType1.Id);
        Insert wrcJc;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'wrcpdfuser2@example.com';
        String email = 'wrcpdfuser2@example.com';
        String alias = 'admin';
        String lastName = 'Admin';
        String timeZoneSidKey = 'America/Los_Angeles';
        String localeSidKey = 'en_US';
        String emailEncodingKey = 'UTF-8';
        String languageLocaleKey = 'en_US';
        
        User adminUser = TestDataFactory.buildUser(profileName,username,email,alias,lastName,timeZoneSidKey,localeSidKey,emailEncodingKey,languageLocaleKey);
        //insert adminUser;
        
        return adminUser;
    }

    @isTest
    static void testGetSelectedMachineTypes() {
        User u = createUser();
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test WRC Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1]; 
        
        Test.startTest();
        List<AM_UpdateMachineDetailWrcController.PickListWrapper> machineTypes;
        System.runAs(u){
            machineTypes = AM_UpdateMachineDetailWrcController.getMachineTypesByAccountIdAndPlantId(acc.Id, Plant.Id);
        }
        Test.stopTest();
        assert.areEqual('HYDRO CYCLONE', machineTypes[0].value);
    }

    @isTest
    static void testGetMachineModels() {
        User u = createUser();
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test WRC Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        String selectedMachineType ='HYDRO CYCLONE';
        
        Test.startTest();
        List<AM_UpdateMachineDetailWrcController.PickListWrapper> machineModels;
        System.runAs(u){
            machineModels = AM_UpdateMachineDetailWrcController.getMachineModels(acc.Id, Plant.Id, selectedMachineType);
        }
        Test.stopTest();
        
        assert.areEqual('HC100', machineModels[0].value);
    }

    @isTest
    static void testGetActivityMachineSerials() {
        User u = createUser();
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test WRC Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        
        String selectedMachineType ='HYDRO CYCLONE';
        String selectedMachineModels =  'HC100';
        List<Asset> assets = [SELECT Id, SerialNumber FROM Asset WHERE AccountId = :acc.Id AND Plant__c = :Plant.Id AND Machine_Type__c =:selectedMachineType AND Machine_Model__c =:selectedMachineModels];
        
        
        Test.startTest();
        List<AM_UpdateMachineDetailWrcController.PickListWrapper> machineSerials;
        System.runAs(u){
            machineSerials = AM_UpdateMachineDetailWrcController.getMachineSerials(acc.Id, Plant.Id, selectedMachineType, selectedMachineModels);
        }
        Test.stopTest();
        
        assert.areEqual('HC10000', machineSerials[0].value);
    }

    @isTest
    static void testupdateWrc() {
        User u = createUser();
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test WRC Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        Case c = [SELECT Id FROM Case WHERE AccountId = :acc.Id];
        Warranty_Registration_Certificate__c wrc = [SELECT Id FROM Warranty_Registration_Certificate__c WHERE Activity__c = :c.Id];
         
        Test.startTest();
        Warranty_Registration_Certificate__c w = new Warranty_Registration_Certificate__c(Id = wrc.Id, Machine_Type_Name__c = 'HYDRO CYCLONE', Machine_Model_Name__c = 'HC100', Machine_Serial_Number__c = 'HC10000');
        LWCServerCalloutWrapper wrapper;
        System.runAs(u){
            wrapper = AM_UpdateMachineDetailWrcController.updateWrc(w, acc.Id, Plant.Id);
        }
        Test.stopTest();
        
        assert.areEqual(true, wrapper.isSuccess);
    }
}