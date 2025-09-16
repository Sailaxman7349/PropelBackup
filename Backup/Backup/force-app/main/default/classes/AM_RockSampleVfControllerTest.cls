@isTest
public with sharing class AM_RockSampleVfControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('RSC PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('RSC', 'RSC PDF Contact 1', 'rscpdf@rscpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        Rock_Sample_Collection_Report__c rscRecord = new Rock_Sample_Collection_Report__c(Case__c = caseRecord.Id, Output_machine_1__c = 'AVC200');
        Insert rscRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'rscpdfuser2@example.com';
        String email = 'rscpdfuser2@example.com';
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
    static void rockSampleVfControllerTest(){
        User u = createUser();
        PageReference pageRef = Page.AM_RockSampleReport;
        Test.setCurrentPage(pageRef);
        Test.setCurrentPageReference(pageRef);

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'RSC PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        test.startTest();
        AM_RockSampleVfController controller;
        System.runAs(u){
            ApexPages.currentPage().getParameters().put('id', caseRecord.Id);
            controller = new AM_RockSampleVfController();
        }
        test.stopTest();
        
        System.assertEquals(true, controller.rscRecord != null, 'RSC record should be initialized');
        System.assertEquals(true, controller.samplesListWrapper != null, 'Fields should be initialized');
        System.assertEquals(true, controller.samplesListWrapper.size() > 0, 'Fields should contain elements');
    }
}