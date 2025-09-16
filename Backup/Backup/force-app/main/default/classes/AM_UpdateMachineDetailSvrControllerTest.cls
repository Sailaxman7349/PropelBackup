@isTest
public with sharing class AM_UpdateMachineDetailSvrControllerTest {
    @testSetup
    static void setupData() {
        Account testAccount = TestDataFactory.buildAccount('Test ESR Account');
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

        Contact contactRecord = TestDataFactory.buildContact('ESR', 'Contact 1', 'esr@esrtest.com', testAccount.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(testAccount.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        Service_Visit_Report__c svReport = TestDataFactory.buildSVR(caseRecord.Id);
        Insert svReport;

        RecordType recordTypesOfJc = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Jaw_Crusher' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord1 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord1.RecordTypeId = recordTypesOfJc.Id;
        ueMpRecord1.Model__c = 'Jaw Crusher';
        Insert ueMpRecord1;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'svrpdfuser2@example.com';
        String email = 'svrpdfuser2@example.com';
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
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test ESR Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1]; 
        
        Test.startTest();
        List<AM_UpdateMachineDetailSvrController.PickListWrapper> machineTypes;
        System.runAs(u){
            machineTypes = AM_UpdateMachineDetailSvrController.getMachineTypesByAccountIdAndPlantId(acc.Id, Plant.Id);
        }
        Test.stopTest();
        assert.areEqual('HYDRO CYCLONE', machineTypes[0].value);
    }

    @isTest
    static void testGetMachineModels() {
        User u = createUser();
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test ESR Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        String selectedMachineType ='HYDRO CYCLONE';
        
        Test.startTest();
        List<AM_UpdateMachineDetailSvrController.PickListWrapper> machineModels;
        System.runAs(u){
            machineModels = AM_UpdateMachineDetailSvrController.getMachineModels(acc.Id, Plant.Id, selectedMachineType);
        }
        Test.stopTest();
        
        assert.areEqual('HC100', machineModels[0].value);
    }

    @isTest
    static void testGetActivityMachineSerials() {
        User u = createUser();
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test ESR Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        
        String selectedMachineType ='HYDRO CYCLONE';
        String selectedMachineModels =  'HC100';
        List<Asset> assets = [SELECT Id, SerialNumber FROM Asset WHERE AccountId = :acc.Id AND Plant__c = :Plant.Id AND Machine_Type__c =:selectedMachineType AND Machine_Model__c =:selectedMachineModels];
        
        
        Test.startTest();
        List<AM_UpdateMachineDetailSvrController.PickListWrapper> machineSerials;
        System.runAs(u){
            machineSerials = AM_UpdateMachineDetailSvrController.getMachineSerials(acc.Id, Plant.Id, selectedMachineType, selectedMachineModels);
        }
        Test.stopTest();
        
        assert.areEqual('HC10000', machineSerials[0].value);
    }

    @isTest
    static void testupdateEsr() {
        User u = createUser();
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test ESR Account' LIMIT 1];
        Case c = [SELECT Id FROM Case WHERE AccountId = :acc.Id];
        Service_Visit_Report__c svr = [SELECT Id FROM Service_Visit_Report__c WHERE Case__c =:c.Id];
        UE_and_MP_Service_Report__c esr = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Service_Visit_Report__c = :svr.Id];
         
        Test.startTest();
        UE_and_MP_Service_Report__c e = new UE_and_MP_Service_Report__c(Id = esr.Id, Type__c = 'HYDRO CYCLONE', Model__c = 'HC100', Serial_Number__c = 'HC10000');
        LWCServerCalloutWrapper wrapper;
        System.runAs(u){
            wrapper = AM_UpdateMachineDetailSvrController.updateEsr(e);
        }
        Test.stopTest();
        
        assert.areEqual(true, wrapper.isSuccess);
    }
}