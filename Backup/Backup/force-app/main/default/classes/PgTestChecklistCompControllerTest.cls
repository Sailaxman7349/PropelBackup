@isTest
public with sharing class PgTestChecklistCompControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('PPR Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('PPR', 'PPR Contact 1', 'ppr@pprtest.com', accountRecord.Id);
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
        String username = 'ppruser2@example.com';
        String email = 'ppruser2@example.com';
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
    static void upsertChecklistRecordsTest(){
        User u = createUser();
        List<Plant_Performance_Report__c> pprRecords = [SELECT Id, Model__c FROM Plant_Performance_Report__c WHERE Model__c = 'Stationary'];


        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = PgTestChecklistCompController.getChecklistRecords(pprRecords.get(0).Id);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }

    @isTest
    static void getChecklistRecordsTest(){
        User u = createUser();
        List<Plant_Performance_Report__c> pprRecords = [SELECT Id, Model__c FROM Plant_Performance_Report__c WHERE Model__c = 'Stationary'];
        

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            List<Plant_Performance_Report_LineItem__c> pprList = new List<Plant_Performance_Report_LineItem__c>();
            Plant_Performance_Report_LineItem__c pprLineItemTestRecord = new Plant_Performance_Report_LineItem__c(BC_Number__c = 'ABC', Plant_Performance_Report__c = pprRecords.get(0).Id);
            pprList.add(pprLineItemTestRecord);
            wrapper = PgTestChecklistCompController.upsertChecklistRecords(pprList);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records Inserted');
    }

    @isTest
    static void getChecklistRecordsErrorTest(){
        User u = createUser();
        List<Plant_Performance_Report__c> pprRecords = [SELECT Id, Model__c FROM Plant_Performance_Report__c WHERE Model__c = 'Stationary'];
        

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            List<Plant_Performance_Report_LineItem__c> pprList = new List<Plant_Performance_Report_LineItem__c>();
            Plant_Performance_Report_LineItem__c pprLineItemTestRecord = new Plant_Performance_Report_LineItem__c(BC_Number__c = 'ABC', Speed__c = 11111111111111111111111111111111111111111.1, Plant_Performance_Report__c = pprRecords.get(0).Id);
            pprList.add(pprLineItemTestRecord);
            wrapper = PgTestChecklistCompController.upsertChecklistRecords(pprList);
        }
        test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Record not Inserted');
    }
}