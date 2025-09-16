@isTest
private with sharing class UpdateCompanyLocationControllerTest {
    @TestSetup
    static void setup(){
        Account accountRecord = TestDataFactory.buildAccount('Test account 23');
        Insert accountRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'testuser123@123email.com.test';
        String email = 'testuser123@123email.com';
        String alias = 'admin';
        String lastName = 'Admin';
        String timeZoneSidKey = 'America/Los_Angeles';
        String localeSidKey = 'en_US';
        String emailEncodingKey = 'UTF-8';
        String languageLocaleKey = 'en_US';
        
        User adminUser = TestDataFactory.buildUser(profileName,username,email,alias,lastName,timeZoneSidKey,localeSidKey,emailEncodingKey,languageLocaleKey);
        return adminUser;
    }

    @isTest
    private static void updateGeoLocationTest(){
        List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
        
        User userRec = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test account 23' LIMIT 1];

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        String latitude = '11.0928385';
        String longitude = '76.9988557';

        test.startTest();
        System.runAs(userRec){
            wrapper = UpdateCompanyLocationController.updateGeoLocation(accountRecord.Id, latitude, longitude);
        }
        test.stopTest();

        Boolean Success = false;
        if(wrapper.isSuccess == true){
            Success = true;
        }

        Assert.areEqual(true, Success, 'Record updated');
    }

    @isTest
    private static void checkErrorTest(){
        User userRec = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test account 23' LIMIT 1];

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        String latitude = '11.092838a';
        String longitude = '76.9988557';

        test.startTest();
        System.runAs(userRec){
            wrapper = UpdateCompanyLocationController.updateGeoLocation(accountRecord.Id, latitude, longitude);
        }
        test.stopTest();

        Boolean Success = false;
        if(wrapper.isSuccess == true){
            Success = true;
        }

        Assert.areEqual(false, Success, 'Record not updated');
    }
}