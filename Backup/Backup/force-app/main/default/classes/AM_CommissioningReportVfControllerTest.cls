@isTest
public with sharing class AM_CommissioningReportVfControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('CR PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('CR', 'CR PDF Contact 1', 'crpdf@crpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        caseRecord.Project_Engineer_Name__c = 'Test Engineer';
        Insert caseRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'crpdfuser2@example.com';
        String email = 'crpdfuser2@example.com';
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
    static void crVfControllerTest(){
        User u = createUser();
        PageReference pageRef = Page.AM_CommissioningReport;
        Test.setCurrentPage(pageRef);
        Test.setCurrentPageReference(pageRef);

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'CR PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        test.startTest();
        AM_CommissioningReportVfController controller;
        System.runAs(u){
            ApexPages.currentPage().getParameters().put('id', caseRecord.Id);
            controller = new AM_CommissioningReportVfController();
        }
        test.stopTest();
        
        System.assertEquals(true, controller.caseRecord != null, 'Case record should be initialized');
    }
}