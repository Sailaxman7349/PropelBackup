@isTest
public with sharing class AM_RockSamplePdfAuraControllerTest {
    @TestSetup
    static void setup(){
        Account accountRecord = TestDataFactory.buildAccount('RSC AURA PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('RSC', 'AURA PDF Contact 1', 'rsc@rscpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        Rock_Sample_Collection_Report__c rscRecord = new Rock_Sample_Collection_Report__c(Case__c = caseRecord.Id);
        Insert rscRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'rscaurapdfuser2@example.com';
        String email = 'rscaurapdfuser2@example.com';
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
    public static void checkRockSampleReportTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'RSC AURA PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Boolean showPdf;

        test.startTest();
        System.runAs(u){
            showPdf = AM_RockSamplePdfAuraController.checkRockSampleReport(caseRecord.Id);
        }
        test.stopTest();

        System.assertEquals(true, showPdf, 'Rock Sample Collection Available');
    }

    @isTest
    static void testGenerateAndSavePdf(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'RSC AURA PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Id contentVersionId;

        Test.startTest();
            System.runAs(u){
                contentVersionId = AM_RockSamplePdfAuraController.generateAndSavePdf(caseRecord.Id);
            }
        Test.stopTest();

        ContentVersion contentVersion = [SELECT Id, Title, PathOnClient, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        System.assertNotEquals(null, contentVersion, 'ContentVersion should have been created.');
        System.assertEquals('Rock Sample Collection Report', contentVersion.Title, 'ContentVersion title should be "Rock Sample Collection Report".');
        System.assertEquals('RockSample Collection Report.pdf', contentVersion.PathOnClient, 'ContentVersion path should be "RockSample Collection Report.pdf".');

        ContentDocumentLink contentDocumentLink = [SELECT Id, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId = :contentVersion.ContentDocumentId LIMIT 1];
        System.assertNotEquals(null, contentDocumentLink, 'ContentDocumentLink should have been created.'); 
    }
}