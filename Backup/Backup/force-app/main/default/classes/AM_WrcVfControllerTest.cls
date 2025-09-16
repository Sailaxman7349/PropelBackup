@isTest
public with sharing class AM_WrcVfControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('WRC PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('WRC', 'PDF Contact 1', 'wrc@wrcpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;

        Trainee_Details__c td = new Trainee_Details__c(Case__c = caseRecord.Id, Trainee_Name__c = 'Test 1', Designation__c = 'Manager');
        Insert td;

        RecordType recordType1 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'JAW_AVJ' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcJc = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType1.Id);
        Insert wrcJc;

        RecordType recordType2 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'CONE_AVC_F' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcConeAvj = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType2.Id);
        Insert wrcConeAvj;

        RecordType recordType3 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'CONE_QM_PM' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcConeAmQm = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType3.Id);
        Insert wrcConeAmQm;

        RecordType recordType4 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'VSI_AVVI' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcVsi = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType4.Id);
        Insert wrcVsi;

        RecordType recordType5 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'VIBRATING_SCREEN' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcVs = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType5.Id);
        Insert wrcVs;

        RecordType recordType6 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'SAND_WASHER' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcSw = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType6.Id);
        Insert wrcSw;

        RecordType recordType7 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'GRIZZLY_FEEDER' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcFeeder = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType7.Id);
        Insert wrcFeeder;

        RecordType recordType8 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'SEMI_MOBILE' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcSemi = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType8.Id);
        Insert wrcSemi;

        RecordType recordType9 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'STATIONARY' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcsta = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType9.Id);
        Insert wrcsta;

        RecordType recordType10 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'ECO_WASH' AND SobjectType = 'Warranty_Registration_Certificate__c' LIMIT 1];
        Warranty_Registration_Certificate__c wrcEcowash = new Warranty_Registration_Certificate__c(Activity__c = caseRecord.Id, RecordTypeId = recordType10.Id);
        Insert wrcEcowash;

        JAWAVJ_Wrc__c cs1 = new JAWAVJ_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs1;

        ConeAvc_F_Wrc__c cs2 = new ConeAvc_F_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs2;

        CONEQM_PM_Wrc__c cs3 = new CONEQM_PM_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs3;

        VSIAVVI_Wrc__c cs4 = new VSIAVVI_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs4;

        VIBRATINGSCREEN_Wrc__c cs5 = new VIBRATINGSCREEN_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs5;

        SANDWASHER_Wrc__c cs6 = new SANDWASHER_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs6;

        GRIZZLYFEEDER_Wrc__c cs7 = new GRIZZLYFEEDER_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs7;

        SEMIMOBILE_Wrc__c cs8 = new SEMIMOBILE_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs8;

        STATIONARY_Wrc__c cs9 = new STATIONARY_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs9;

        ECOWASH_Wrc__c cs10 = new ECOWASH_Wrc__c(Name = 'CS1', Description__c = 'CS1', SL_No__c = 1, Field_Api_Name__c = 'CL_1_Status__c');
        Insert cs10;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'wrcpdfuser2@example.com';
        String email = 'wrcpdfuser2@example.com';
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
    static void wrcVfControllerTest(){
        User u = createUser();
        PageReference pageRef = Page.AM_WarrantyRegCertificate;
        Test.setCurrentPage(pageRef);
        Test.setCurrentPageReference(pageRef);

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'WRC PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        test.startTest();
        AM_WrcVfController controller;
        System.runAs(u){
            ApexPages.currentPage().getParameters().put('id', caseRecord.Id);
            controller = new AM_WrcVfController();
        }
        test.stopTest();
        
        System.assertEquals(true, controller.allWrcPages != null, 'allWrcPages should be initialized');
        System.assertEquals(true, controller.traineeDetails != null, 'traineeDetails should be initialized');
        System.assertEquals(true, controller.allWrcPages.size() > 0, 'allWrcPages should contain elements');
        System.assertEquals(true, controller.traineeDetails.size() > 0, 'traineeDetails should contain elements');
    }
}