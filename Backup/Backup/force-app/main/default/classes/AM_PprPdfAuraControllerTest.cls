@isTest
public with sharing class AM_PprPdfAuraControllerTest {
    @TestSetup
    static void setup(){
        Account accountRecord = TestDataFactory.buildAccount('PPR AURA PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('PPR', 'AURA PDF Contact 1', 'ppr@pprpdftest.com', accountRecord.Id);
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
        String username = 'ppraurapdfuser2@example.com';
        String email = 'ppraurapdfuser2@example.com';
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
    public static void checkPlantPerformanceReportTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'PPR AURA PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Boolean showPdf;

        test.startTest();
        System.runAs(u){
            showPdf = AM_PprPdfAuraController.checkPlantPerformanceReport(caseRecord.Id);
        }
        test.stopTest();

        System.assertEquals(true, showPdf, 'Plant Performance Visit Available');
    }

    @isTest
    static void testGenerateAndSavePdf(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'PPR AURA PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Id contentVersionId;

        Test.startTest();
            System.runAs(u){
                contentVersionId = AM_PprPdfAuraController.generateAndSavePdf(caseRecord.Id);
            }
        Test.stopTest();

        ContentVersion contentVersion = [SELECT Id, Title, PathOnClient, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        System.assertNotEquals(null, contentVersion, 'ContentVersion should have been created.');
        System.assertEquals('Plant Performance Report', contentVersion.Title, 'ContentVersion title should be "Plant Performance Report".');
        System.assertEquals('Plant Performance Report.pdf', contentVersion.PathOnClient, 'ContentVersion path should be "Plant Performance Report.pdf".');

        ContentDocumentLink contentDocumentLink = [SELECT Id, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId = :contentVersion.ContentDocumentId LIMIT 1];
        System.assertNotEquals(null, contentDocumentLink, 'ContentDocumentLink should have been created.'); 

    }
}