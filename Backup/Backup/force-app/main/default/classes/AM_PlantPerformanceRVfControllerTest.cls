@isTest
public with sharing class AM_PlantPerformanceRVfControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('PPR PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('PPR', 'PPR PDF Contact 1', 'pprpdf@pprpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        Plant_Performance_Report__c pprRecord = new Plant_Performance_Report__c(Model__c = 'Stationary', Case__c = caseRecord.Id);
        Insert pprRecord;

        Plant_Performance_Report_LineItem__c pprLineItemRecord = new Plant_Performance_Report_LineItem__c(BC_Number__c = 'ABC', Plant_Performance_Report__c = pprRecord.Id);
        Insert pprLineItemRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'pprpdfuser2@example.com';
        String email = 'pprpdfuser2@example.com';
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
    static void pprVfControllerTest(){
        User u = createUser();
        PageReference pageRef = Page.AM_PlantPerformanceReport;
        Test.setCurrentPage(pageRef);
        Test.setCurrentPageReference(pageRef);

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'PPR PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        test.startTest();
        AM_PlantPerformanceRVfController controller;
        System.runAs(u){
            ApexPages.currentPage().getParameters().put('id', caseRecord.Id);
            controller = new AM_PlantPerformanceRVfController();
        }
        test.stopTest();
        
        System.assertEquals(true, controller.pprRecord != null, 'SVR record should be initialized');
        System.assertEquals(true, controller.pprLineItemList != null, 'Child pages should be initialized');
        System.assertEquals(true, controller.pprLineItemList.size() > 0, 'Child pages should contain elements');
    }
}