@isTest
public with sharing class AssetHoursReadingControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('Hours Account 1');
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

        Plant__c plantRecord = new Plant__c(Customer__c = accountRecord.Id, Name = 'AM');
        Insert plantRecord;

        Asset assetRecord1 = new Asset(AccountId = accountRecord.Id, Name = 'Asset 1', Plant__c = plantRecord.Id);
        Insert assetRecord1;

        // Asset assetRecord2 = new Asset(AccountId = accountRecord.Id, Name = 'Asset 2', Plant__c = plantRecord.Id);
        // Insert assetRecord2;

        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;

        Hours_Record__c hoursRecord = [SELECT Id FROM Hours_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id And Asset__c = :assetRecord1.Id];
        hoursRecord.Cum_Till_Date_start__c = 100;
        Update hoursRecord;

        Hours_Reading__c hrRecord1 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 100, Stop__c = 150, Date__c = Date.newInstance(System.today().year(), System.today().month(), 28));
        Insert hrRecord1;

        Hours_Reading__c hrRecord2 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 100, Stop__c = 150, Date__c = hrRecord1.Date__c + 1);
        Insert hrRecord2;

        Hours_Reading__c hrRecord3 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 100, Stop__c = 150, Date__c = hrRecord2.Date__c + 1);
        Insert hrRecord3;

        Hours_Reading__c hrRecord4 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 100, Stop__c = 150, Date__c = hrRecord3.Date__c + 1);
        Insert hrRecord4;

        Hours_Reading__c hrRecord5 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 100, Stop__c = 150, Date__c = hrRecord4.Date__c + 1);
        Insert hrRecord5;

        Hours_Reading__c hrRecord6 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 100, Stop__c = 150, Date__c = hrRecord5.Date__c + 1);
        Insert hrRecord6;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'hoursuser2@example.com';
        String email = 'hoursuser2@example.com';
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
    static void getHoursRecordsTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Id plantAmcOmcId = [SELECT Id FROM Plant_AMC_OMC__c WHERE Plant__r.Customer__c = :accountRecord.Id LIMIT 1].Id;
        
        AssetHoursReadingController.HoursWrapper wrapper = new AssetHoursReadingController.HoursWrapper();
        Integer month = System.today().month();
        Integer year = System.today().year();

        test.startTest();
        System.runAs(u){
            wrapper = AssetHoursReadingController.getHoursRecords(plantAmcOmcId, month, year);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getHoursRecordsWithoutChildTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;
        
        AssetHoursReadingController.HoursWrapper wrapper = new AssetHoursReadingController.HoursWrapper();
        Integer month = System.today().month();
        Integer year = System.today().year();

        test.startTest();
        System.runAs(u){
            wrapper = AssetHoursReadingController.getHoursRecords(amcRecord.Id, month, year);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getHoursRecordsWithoutParentTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;

        List<Hours_Record__c> hoursRecordToDelete = [SELECT Id FROM Hours_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id];
        Delete hoursRecordToDelete;
        
        AssetHoursReadingController.HoursWrapper wrapper = new AssetHoursReadingController.HoursWrapper();
        Integer month = System.today().month();
        Integer year = System.today().year();

        test.startTest();
        System.runAs(u){
            wrapper = AssetHoursReadingController.getHoursRecords(amcRecord.Id, month, year);
        }
        test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Records not found');
    }

    @isTest
    static void createHoursReadingTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Id plantAmcOmcId = [SELECT Id FROM Plant_AMC_OMC__c WHERE Plant__r.Customer__c = :accountRecord.Id LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = AssetHoursReadingController.createHoursReading(plantAmcOmcId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record Created');
    }

    @isTest
    static void createHoursReadingWithoutChildTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;
        Asset assetRecord = [SELECT Id FROM Asset WHERE Plant__c = :plantRecord.Id];

        Hours_Record__c hoursRecord = [SELECT Id FROM Hours_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id And Asset__c = :assetRecord.Id];
        hoursRecord.Cum_Till_Date_start__c = 100;
        Update hoursRecord;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = AssetHoursReadingController.createHoursReading(amcRecord.Id);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record Created');
    }

    @isTest
    static void createHoursReadingAmcExpiredTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Integer startDay = System.today().day() - 1;
        Integer endDay = System.today().day();
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), endDay));
        Insert amcRecord;
        Asset assetRecord = [SELECT Id FROM Asset WHERE Plant__c = :plantRecord.Id];

        Hours_Record__c hoursRecord = [SELECT Id FROM Hours_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id And Asset__c = :assetRecord.Id];
        hoursRecord.Cum_Till_Date_start__c = 100;
        Update hoursRecord;

        Hours_Reading__c hrRecord1 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 100, Stop__c = 150, Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay));
        Insert hrRecord1;

        Hours_Reading__c hrRecord2 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 150, Stop__c = 200, Date__c = hrRecord1.Date__c + 1);
        Insert hrRecord2;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = AssetHoursReadingController.createHoursReading(amcRecord.Id);
        }
        test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Record not Created');
        Assert.areEqual('AMC & OMC Expired', wrapper.errorMsg, 'Record not Created');
    }

    @isTest
    static void createHoursReadingWithoutTillDateStartTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;
        Asset assetRecord = [SELECT Id FROM Asset WHERE Plant__c = :plantRecord.Id];

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = AssetHoursReadingController.createHoursReading(amcRecord.Id);
        }
        test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Record not Created');
        Assert.areEqual('Cum Till Date is Empty. Can\'t create record', wrapper.errorMsg, 'Record not Created');
    }

    // @isTest
    // static void createHoursReadingWithoutParentTest(){
    //     User u = createUser();
    //     Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
    //     Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
    //     Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
    //     Insert amcRecord;

    //     List<Hours_Record__c> hoursRecordToDelete = [SELECT Id FROM Hours_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id];
    //     Delete hoursRecordToDelete;
        
    //     LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

    //     test.startTest();
    //     System.runAs(u){
    //         wrapper = AssetHoursReadingController.createHoursReading(amcRecord.Id);
    //     }
    //     test.stopTest();

    //     Assert.areEqual(false, wrapper.isSuccess, 'Record not Created');
    // }

    @isTest
    static void updateHoursReadingTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Integer startDay = System.today().day() - 1;
        Integer endDay = System.today().day();
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), endDay));
        Insert amcRecord;
        Asset assetRecord = [SELECT Id FROM Asset WHERE Plant__c = :plantRecord.Id];

        Hours_Record__c hoursRecord = [SELECT Id FROM Hours_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id And Asset__c = :assetRecord.Id];
        hoursRecord.Cum_Till_Date_start__c = 100;
        Update hoursRecord;

        Hours_Reading__c hrRecord1 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 100, Stop__c = 150, Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay));
        Insert hrRecord1;

        Hours_Reading__c hrRecord2 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 150, Stop__c = 200, Date__c = hrRecord1.Date__c + 1);
        Insert hrRecord2;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            List<Hours_Reading__c> hoursReadingToUpdate = new List<Hours_Reading__c>();
            hrRecord2.Stop__c = 220;
            hoursReadingToUpdate.add(hrRecord2);
            hrRecord1.Start__c = 80;
            hoursReadingToUpdate.add(hrRecord1);
            
            wrapper = AssetHoursReadingController.updateHoursReading(hoursReadingToUpdate);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records updated');
    }

    @isTest
    static void updateHoursReadingSingleTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Integer startDay = System.today().day() - 1;
        Integer endDay = System.today().day();
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), endDay));
        Insert amcRecord;
        Asset assetRecord = [SELECT Id FROM Asset WHERE Plant__c = :plantRecord.Id];

        Hours_Record__c hoursRecord = [SELECT Id FROM Hours_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id And Asset__c = :assetRecord.Id];
        hoursRecord.Cum_Till_Date_start__c = 100;
        Update hoursRecord;

        Hours_Reading__c hrRecord1 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 100, Stop__c = 150, Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay));
        Insert hrRecord1;

        Hours_Reading__c hrRecord2 = new Hours_Reading__c(Hours_Record__c = hoursRecord.Id, Start__c = 150, Stop__c = 200, Date__c = hrRecord1.Date__c + 1);
        Insert hrRecord2;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            List<Hours_Reading__c> hoursReadingToUpdate = new List<Hours_Reading__c>();
            hrRecord1.Start__c = 80;
            hoursReadingToUpdate.add(hrRecord1);
            
            wrapper = AssetHoursReadingController.updateHoursReading(hoursReadingToUpdate);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records updated');
    }
}