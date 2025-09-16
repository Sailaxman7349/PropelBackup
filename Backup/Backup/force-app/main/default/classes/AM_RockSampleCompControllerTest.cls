@isTest
public with sharing class AM_RockSampleCompControllerTest {
    @TestSetup
    static void setup(){
        Account accountRecord = TestDataFactory.buildAccount('RSC Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('RSC', 'Contact 1', 'rsc@rscpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        Rock_Sample_Collection_Report__c rscrRecord = new Rock_Sample_Collection_Report__c(Case__c = caseRecord.Id);
        Insert rscrRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'rscuser2@example.com';
        String email = 'rscuser2@example.com';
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
    public static void getRockSampleRecordTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'RSC Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        Rock_Sample_Collection_Report__c rscrRecord = [SELECT Id FROM Rock_Sample_Collection_Report__c WHERE Case__c = :caseRecord.Id];

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = AM_RockSampleCollectionCompController.getRockSampleRecord(rscrRecord.Id);
        }
        test.stopTest();

        System.assertEquals(true, wrapper.isSuccess, 'Rock Sample Collection Available');
    }

    @isTest
    public static void updateRockSampleRecordTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'RSC Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        Rock_Sample_Collection_Report__c rscrRecord = [SELECT Id, Output_machine_1__c, Rock_sample_type_1__c FROM Rock_Sample_Collection_Report__c WHERE Case__c = :caseRecord.Id];
        rscrRecord.Output_machine_1__c = 'AVC220';
        rscrRecord.Rock_sample_type_1__c = '20mm';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = AM_RockSampleCollectionCompController.updateRockSampleRecord(rscrRecord);
        }
        test.stopTest();

        System.assertEquals(true, wrapper.isSuccess, 'Rock Sample Collection updated');
    }

    @isTest
    public static void updateRockSampleRecordWrongTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'RSC Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        Rock_Sample_Collection_Report__c rscrRecord = [SELECT Id, Output_machine_1__c, Rock_sample_type_1__c FROM Rock_Sample_Collection_Report__c WHERE Case__c = :caseRecord.Id];
        rscrRecord.Output_machine_1__c = 'AVC220';
        rscrRecord.Rock_sample_type_1__c = '20mm';
        rscrRecord.No_of_sample_1__c = 111111111111111111111.1;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = AM_RockSampleCollectionCompController.updateRockSampleRecord(rscrRecord);
        }
        test.stopTest();

        System.assertEquals(false, wrapper.isSuccess, 'Rock Sample Collection not updated');
    }
}