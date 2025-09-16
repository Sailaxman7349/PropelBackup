@isTest
public with sharing class AM_JcReportVfControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('JC PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('JC', 'PC PDF Contact 1', 'jcpdf@jcpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        RecordType recordTypesOfPrimary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Primary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];
        Joint_Commissioning_Report__c jcRecordPrimary = new Joint_Commissioning_Report__c(Case__c = caseRecord.Id, RecordTypeId = recordTypesOfPrimary.Id);
        Insert jcRecordPrimary;

        RecordType recordTypesOfSecondary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Secondary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];
        Joint_Commissioning_Report__c jcRecordSecondary = new Joint_Commissioning_Report__c(Case__c = caseRecord.Id, RecordTypeId = recordTypesOfSecondary.Id);
        Insert jcRecordSecondary;

        RecordType recordTypesOfTertiary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Tertiary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];
        Joint_Commissioning_Report__c jcRecordTertiary = new Joint_Commissioning_Report__c(Case__c = caseRecord.Id, RecordTypeId = recordTypesOfTertiary.Id);
        Insert jcRecordTertiary;

        Primary_Station_JC__c primaryCs = new Primary_Station_JC__c(Name = 'CL-1', SL_No__c = 1, UOM__c = 'mm', Description__c = 'Test CS', Specification__c = 'Yes/No', Checking_Method__c = 'Visual', Responsibility__c = 'Project Engineer');
        Insert primaryCs;

        Secondary_Station_JC__c secondaryCs = new Secondary_Station_JC__c(Name = 'CL-1', SL_No__c = 1, UOM__c = 'mm', Description__c = 'Test CS', Specification__c = 'Yes/No', Checking_Method__c = 'Visual', Type_of_Work__c = 'Mechanical', Responsibility__c = 'Project Engineer');
        Insert secondaryCs;

        Tertiary_Station_JC__c tertiaryCs = new Tertiary_Station_JC__c(Name = 'CL-1', SL_No__c = 1, UOM__c = 'mm', Description__c = 'Test CS', Specification__c = 'Yes/No', Checking_Method__c = 'Visual', Type_of_Work__c = 'Mechanical', Responsibility__c = 'Project Engineer');
        Insert tertiaryCs;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'jcpdfuser2@example.com';
        String email = 'jcpdfuser2@example.com';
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
    static void jcPrimaryReportVfControllerTest(){
        User u = createUser();
        PageReference pageRef = Page.AM_JointCommissioingReport;
        Test.setCurrentPage(pageRef);
        Test.setCurrentPageReference(pageRef);

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'JC PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        RecordType recordTypesOfPrimary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Primary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];

        test.startTest();
        AM_JcReportVfController controller;
        System.runAs(u){
            ApexPages.currentPage().getParameters().put('id', caseRecord.Id);
            ApexPages.currentPage().getParameters().put('recordTypeName', recordTypesOfPrimary.DeveloperName);
            ApexPages.CurrentPage().getParameters().put('headerName', 'Primary Station');

            controller = new AM_JcReportVfController();
        }
        test.stopTest();
        
        System.assertEquals(true, controller.jcRecord != null, 'JC Primary record should be initialized');
        System.assertEquals(true, controller.jcChecklist != null, 'Checklists should be initialized');
        System.assertEquals(true, controller.jcChecklist.size() > 0, 'Checklists should contain elements');
    }

    @isTest
    static void jcSecondaryReportVfControllerTest(){
        User u = createUser();
        PageReference pageRef = Page.AM_JointCommissioingReport;
        Test.setCurrentPage(pageRef);
        Test.setCurrentPageReference(pageRef);

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'JC PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        RecordType recordTypesOfSecondary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Secondary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];

        test.startTest();
        AM_JcReportVfController controller;
        System.runAs(u){
            ApexPages.currentPage().getParameters().put('id', caseRecord.Id);
            ApexPages.currentPage().getParameters().put('recordTypeName', recordTypesOfSecondary.DeveloperName);
            ApexPages.CurrentPage().getParameters().put('headerName', 'Secondary Station');

            controller = new AM_JcReportVfController();
        }
        test.stopTest();
        
        System.assertEquals(true, controller.jcRecord != null, 'JC Primary record should be initialized');
        System.assertEquals(true, controller.jcChecklist != null, 'Checklists should be initialized');
        System.assertEquals(true, controller.jcChecklist.size() > 0, 'Checklists should contain elements');
    }

    @isTest
    static void jcTertiaryReportVfControllerTest(){
        User u = createUser();
        PageReference pageRef = Page.AM_JointCommissioingReport;
        Test.setCurrentPage(pageRef);
        Test.setCurrentPageReference(pageRef);

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'JC PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        RecordType recordTypesOfTertiary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Tertiary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];

        test.startTest();
        AM_JcReportVfController controller;
        System.runAs(u){
            ApexPages.currentPage().getParameters().put('id', caseRecord.Id);
            ApexPages.currentPage().getParameters().put('recordTypeName', recordTypesOfTertiary.DeveloperName);
            ApexPages.CurrentPage().getParameters().put('headerName', 'Tertiary Station');

            controller = new AM_JcReportVfController();
        }
        test.stopTest();
        
        System.assertEquals(true, controller.jcRecord != null, 'JC Primary record should be initialized');
        System.assertEquals(true, controller.jcChecklist != null, 'Checklists should be initialized');
        System.assertEquals(true, controller.jcChecklist.size() > 0, 'Checklists should contain elements');
    }
}