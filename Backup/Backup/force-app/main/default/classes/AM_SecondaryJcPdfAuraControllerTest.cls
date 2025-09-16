@isTest
public with sharing class AM_SecondaryJcPdfAuraControllerTest {
    @TestSetup
    static void setup(){
        Account accountRecord = TestDataFactory.buildAccount('JC SECONDARY AURA PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('JC SECONDARY', 'AURA PDF Contact 1', 'sjc@sjcpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        RecordType recordTypesOfSecondary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Secondary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];
        Joint_Commissioning_Report__c jcRecordSecondary = new Joint_Commissioning_Report__c(Case__c = caseRecord.Id, RecordTypeId = recordTypesOfSecondary.Id);
        Insert jcRecordSecondary;

        Secondary_Station_JC__c secondaryCs = new Secondary_Station_JC__c(Name = 'CL-1', SL_No__c = 1, UOM__c = 'mm', Description__c = 'Test CS', Specification__c = 'Yes/No', Checking_Method__c = 'Visual', Type_of_Work__c = 'Mechanical', Responsibility__c = 'Project Engineer');
        Insert secondaryCs;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'sjcaurapdfuser2@example.com';
        String email = 'sjcaurapdfuser2@example.com';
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
    public static void checkSecondaryJcReportTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'JC SECONDARY AURA PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Boolean showPdf;

        test.startTest();
        System.runAs(u){
            showPdf = AM_SecondaryJcPdfAuraController.checkSecondaryJcReport(caseRecord.Id);
        }
        test.stopTest();

        System.assertEquals(true, showPdf, 'Secondary Jc Report Available');
    }

    @isTest
    static void testGenerateAndSavePdf(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'JC SECONDARY AURA PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Id contentVersionId;

        Test.startTest();
            System.runAs(u){
                contentVersionId = AM_SecondaryJcPdfAuraController.generateAndSavePdf(caseRecord.Id);
            }
        Test.stopTest();

        ContentVersion contentVersion = [SELECT Id, Title, PathOnClient, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        System.assertNotEquals(null, contentVersion, 'ContentVersion should have been created.');
        System.assertEquals('Secondary Station - Joint Commissioning Report', contentVersion.Title, 'ContentVersion title should be "Secondary Station - Joint Commissioning Report".');
        System.assertEquals('Secondary Station - Joint Commissioning Report.pdf', contentVersion.PathOnClient, 'ContentVersion path should be "Secondary Station - Joint Commissioning Report.pdf".');

        ContentDocumentLink contentDocumentLink = [SELECT Id, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId = :contentVersion.ContentDocumentId LIMIT 1];
        System.assertNotEquals(null, contentDocumentLink, 'ContentDocumentLink should have been created.'); 
    }
}