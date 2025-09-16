@isTest
public with sharing class JcChecklistControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('SVR Account 2');
        accountRecord.Type = 'Existing Customer';
        accountRecord.Billing_Address_1__c = '123, new fair lane';
        accountRecord.Billing_Address_2__c = '2nd street';
        accountRecord.BillingCountry__c = 'India';
        accountRecord.BillingState__c = 'Tamil Nadu';
        accountRecord.Billing_District__c = 'Coimbatore';
        accountRecord.Billing_Area__c = 'Coimbatore South';
        accountRecord.Billing_Postal_Code__c = '635001';
        accountRecord.Billing_District_Class__c = 'B';
        Insert accountRecord;

        Contact contactRecord = TestDataFactory.buildContact('SVR', 'Conect 1', 'svr@svrtest.com', accountRecord.Id);
        Insert contactRecord;
        
        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        List<RecordType> primaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = 'Primary_Station'];
        Joint_Commissioning_Report__c primaryJcRecord = new Joint_Commissioning_Report__c(Case__c = caseRecord.Id, RecordTypeId = primaryRecordTypeId.get(0).Id);
        Insert primaryJcRecord;

        List<RecordType> secondaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = 'Secondary_Station'];
        Joint_Commissioning_Report__c secondaryJcRecord = new Joint_Commissioning_Report__c(Case__c = caseRecord.Id, RecordTypeId = secondaryRecordTypeId.get(0).Id);
        Insert secondaryJcRecord;

        List<RecordType> tertiaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = 'Tertiary_Station'];
        Joint_Commissioning_Report__c tertiaryJcRecord = new Joint_Commissioning_Report__c(Case__c = caseRecord.Id, RecordTypeId = tertiaryRecordTypeId.get(0).Id);
        Insert tertiaryJcRecord;

        Primary_Station_JC__c primaryCs = new Primary_Station_JC__c(Name = 'CL-1', SL_No__c = 1, UOM__c = 'mm', Description__c = 'Test CS', Specification__c = 'Yes/No', Checking_Method__c = 'Visual', Responsibility__c = 'Project Engineer');
        Insert primaryCs;

        Secondary_Station_JC__c secondaryCs = new Secondary_Station_JC__c(Name = 'CL-1', SL_No__c = 1, UOM__c = 'mm', Description__c = 'Test CS', Specification__c = 'Yes/No', Checking_Method__c = 'Visual', Type_of_Work__c = 'Mechanical', Responsibility__c = 'Project Engineer');
        Insert secondaryCs;

        Tertiary_Station_JC__c tertiaryCs = new Tertiary_Station_JC__c(Name = 'CL-1', SL_No__c = 1, UOM__c = 'mm', Description__c = 'Test CS', Specification__c = 'Yes/No', Checking_Method__c = 'Visual', Type_of_Work__c = 'Mechanical', Responsibility__c = 'Project Engineer');
        Insert tertiaryCs;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'svruser2@example.com';
        String email = 'svruser2@example.com';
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
    static void getRecTypeAndJcCustomRecords1Test(){
        User u = createUser();
        Id primaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = 'Primary_Station'].Id;
        Id jcRecordId = [SELECT Id FROM Joint_Commissioning_Report__c WHERE RecordTypeId = :primaryRecordTypeId LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = JcChecklistController.getRecTypeAndCustomSettingsRecords(jcRecordId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndJcCustomRecords2Test(){
        User u = createUser();
        Id secondaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = 'Secondary_Station'].Id;
        Id jcRecordId = [SELECT Id FROM Joint_Commissioning_Report__c WHERE RecordTypeId = :secondaryRecordTypeId LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = JcChecklistController.getRecTypeAndCustomSettingsRecords(jcRecordId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndJcCustomRecords3Test(){
        User u = createUser();
        Id tertiaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = 'Tertiary_Station'].Id;
        Id jcRecordId = [SELECT Id FROM Joint_Commissioning_Report__c WHERE RecordTypeId = :tertiaryRecordTypeId LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = JcChecklistController.getRecTypeAndCustomSettingsRecords(jcRecordId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void updateJcRecordTest(){
        User u = createUser();
        Id primaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = 'Primary_Station'].Id;
        Joint_Commissioning_Report__c jcRecord = [SELECT Id FROM Joint_Commissioning_Report__c WHERE RecordTypeId = :primaryRecordTypeId LIMIT 1];
        jcRecord.PE_Observation_1__c = 'Test 1';
        jcRecord.SE_and_QE_Observation_1__c = 'Test 2';
        jcRecord.Remarks_1__c = 'Test 3';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = JcChecklistController.updateJcRecord(jcRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }
}