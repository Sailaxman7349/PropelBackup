@isTest
public with sharing class UeCheckpointsControllerTest {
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

        Service_Visit_Report__c svReport = TestDataFactory.buildSVR(caseRecord.Id);
        Insert svReport;

        RecordType recordTypesOfJc = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Jaw_Crusher' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord1 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord1.RecordTypeId = recordTypesOfJc.Id;
        ueMpRecord1.Model__c = 'Jaw Crusher';
        Insert ueMpRecord1;

        RecordType recordTypesOfConeAvc = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Cone_AVC_Sand_Master' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord2 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord2.RecordTypeId = recordTypesOfConeAvc.Id;
        ueMpRecord2.Model__c = 'Cone AVC Sand Master';
        Insert ueMpRecord2;

        RecordType recordTypesOfSmAvcIl = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'AVC_Sand_Master_Interlocking' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord3 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord3.RecordTypeId = recordTypesOfSmAvcIl.Id;
        ueMpRecord3.Model__c = 'AVC Sand Master Interlocking';
        Insert ueMpRecord3;

        RecordType recordTypesOfConeQmPm = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'CONE_QM_PM' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord4 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord4.RecordTypeId = recordTypesOfConeQmPm.Id;
        ueMpRecord4.Model__c = 'Cone QM PM';
        Insert ueMpRecord4;

        RecordType recordTypesOfQmPmIl = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'QM_PM_Interlocking' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord5 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord5.RecordTypeId = recordTypesOfQmPmIl.Id;
        ueMpRecord5.Model__c = 'QM PM Interlocking';
        Insert ueMpRecord5;

        RecordType recordTypesOfVsi = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'VSI' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord6 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord6.RecordTypeId = recordTypesOfVsi.Id;
        ueMpRecord6.Model__c = 'VSI';
        Insert ueMpRecord6;

        RecordType recordTypesOfFeeder = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Feeder' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord7 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord7.RecordTypeId = recordTypesOfFeeder.Id;
        ueMpRecord7.Model__c = 'Feeder';
        Insert ueMpRecord7;

        RecordType recordTypesOfScreen1 = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Screen_1' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord8 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord8.RecordTypeId = recordTypesOfScreen1.Id;
        ueMpRecord8.Model__c = 'Screen-1';
        Insert ueMpRecord8;

        RecordType recordTypesOfSandWasher = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Sand_Washer' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord9 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord9.RecordTypeId = recordTypesOfSandWasher.Id;
        ueMpRecord9.Model__c = 'Sand Washer';
        Insert ueMpRecord9;

        RecordType recordTypesOfEcowash = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Ecowash' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord10 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord10.RecordTypeId = recordTypesOfEcowash.Id;
        ueMpRecord10.Model__c = 'Ecowash';
        Insert ueMpRecord10;

        RecordType recordTypesOfProwash = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Prowash' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord11 = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord11.RecordTypeId = recordTypesOfProwash.Id;
        ueMpRecord11.Model__c = 'Prowash';
        Insert ueMpRecord11;

        Jaw_Crusher__c jcRecord = TestDataFactory.buildJawCrusherRecord('CP-1');
        jcRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        jcRecord.Evaluation_Method__c = 'Visual & Photos';
        jcRecord.Parameter__c = 'Loose / Tight';
        jcRecord.SL_No__c = 1;
        Insert jcRecord;

        Cone_AVC_and_Sand_Master__c coneAvcSmRecord = TestDataFactory.buildConeAvcSandMasterRecord('CP-1');
        coneAvcSmRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        coneAvcSmRecord.Evaluation_Method__c = 'Visual & Photos';
        coneAvcSmRecord.Parameter__c = 'Loose / Tight';
        coneAvcSmRecord.SL_No__c = 1;
        Insert coneAvcSmRecord;

        AVC_and_Sand_Master_Interlocking__c avcSandMasterIlRecord = TestDataFactory.buildAvcSmInterlockingRecord('CP-1');
        avcSandMasterIlRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        avcSandMasterIlRecord.Evaluation_Method__c = 'Visual & Photos';
        avcSandMasterIlRecord.Parameter__c = 'Loose / Tight';
        avcSandMasterIlRecord.SL_No__c = 1;
        Insert avcSandMasterIlRecord;

        Cone_QM_and_PM__c coneQmPmRecord = TestDataFactory.buildConeQmPmRecord('CP-1');
        coneQmPmRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        coneQmPmRecord.Evaluation_Method__c = 'Visual & Photos';
        coneQmPmRecord.Parameter__c = 'Loose / Tight';
        coneQmPmRecord.SL_No__c = 1;
        Insert coneQmPmRecord;

        QM_and_PM_Interlocking__c qmPmIlRecord = TestDataFactory.buildQmPInterlockingRecord('CP-1');
        qmPmIlRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        qmPmIlRecord.Evaluation_Method__c = 'Visual & Photos';
        qmPmIlRecord.Parameter__c = 'Loose / Tight';
        qmPmIlRecord.SL_No__c = 1;
        Insert qmPmIlRecord;

        VSI__c vsiRecord = TestDataFactory.buildvsiRecord('CP-1');
        vsiRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        vsiRecord.Evaluation_Method__c = 'Visual & Photos';
        vsiRecord.Parameter__c = 'Loose / Tight';
        vsiRecord.SL_No__c = 1;
        Insert vsiRecord;

        Feeder__c feederRecord = TestDataFactory.buildfeederRecord('CP-1');
        feederRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        feederRecord.Evaluation_Method__c = 'Visual & Photos';
        feederRecord.Parameter__c = 'Loose / Tight';
        feederRecord.SL_No__c = 1;
        Insert feederRecord;

        Screen_1__c screen1Record = TestDataFactory.buildscreen1Record('CP-1');
        screen1Record.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        screen1Record.Evaluation_Method__c = 'Visual & Photos';
        screen1Record.Parameter__c = 'Loose / Tight';
        screen1Record.SL_No__c = 1;
        Insert screen1Record;

        Sand_Washer__c sandWasherRecord = TestDataFactory.buildsandWasherRecord('CP-1');
        sandWasherRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        sandWasherRecord.Evaluation_Method__c = 'Visual & Photos';
        sandWasherRecord.Parameter__c = 'Loose / Tight';
        sandWasherRecord.SL_No__c = 1;
        Insert sandWasherRecord;

        Ecowash__c ecowashRecord = TestDataFactory.buildecowashRecord('CP-1');
        ecowashRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        ecowashRecord.Evaluation_Method__c = 'Visual & Photos';
        ecowashRecord.Parameter__c = 'Loose / Tight';
        ecowashRecord.SL_No__c = 1;
        Insert ecowashRecord;

        Prowash__c prowashRecord = TestDataFactory.buildprowashRecord('CP-1');
        prowashRecord.Check_Points__c = 'Condition of Antivibration Pad & Foundation Bolts';
        prowashRecord.Evaluation_Method__c = 'Visual & Photos';
        prowashRecord.Parameter__c = 'Loose / Tight';
        prowashRecord.SL_No__c = 1;
        Insert prowashRecord;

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
    static void getRecTypeAndJcCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Jaw Crusher' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndConeAvcCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Cone AVC Sand Master' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndAvcSmIlCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'AVC Sand Master Interlocking' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndConeQmPmCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Cone QM PM' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndQmPMIlCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'QM PM Interlocking' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndVsiCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'VSI' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndFeederCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Feeder' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndScreen1CustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Screen-1' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndSandWasherCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Sand Washer' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndEcowashCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Ecowash' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getRecTypeAndProwashCustomRecordsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Prowash' LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.getRecTypeAndCustomRecords(ueMpId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void updateUeMpRecordTestJc(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Jaw Crusher' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }

    @isTest
    static void updateUeMpRecordTestConeAvc(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Cone AVC Sand Master' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }

    @isTest
    static void updateUeMpRecordTestAvcSm(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'AVC Sand Master Interlocking' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }

    @isTest
    static void updateUeMpRecordTestConeQmPm(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Cone QM PM' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }

    @isTest
    static void updateUeMpRecordTestQmPmIl(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'QM PM Interlocking' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }

    @isTest
    static void updateUeMpRecordTestVsi(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'VSI' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }

    @isTest
    static void updateUeMpRecordTestFeeder(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Feeder' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }


    @isTest
    static void updateUeMpRecordTestScreen1(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Screen-1' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }

    @isTest
    static void updateUeMpRecordTestSandWasher(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Sand Washer' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }

    @isTest
    static void updateUeMpRecordTestEcowash(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Ecowash' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }
    @isTest
    static void updateUeMpRecordTestProwash(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMpRecord = [SELECT Id, CP_1_Status__c, CP_1_Remarks__c FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Prowash' LIMIT 1];
        ueMpRecord.CP_1_Status__c = true;
        ueMpRecord.CP_1_Remarks__c = 'Test 1';

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = UeCheckpointsController.updateUeMpRecord(ueMpRecord);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record updated');
    }
}