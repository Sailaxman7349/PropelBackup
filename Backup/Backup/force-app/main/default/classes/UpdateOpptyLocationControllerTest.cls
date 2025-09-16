@isTest
private with sharing class UpdateOpptyLocationControllerTest {
    @TestSetup
    static void setup(){
        Account accountRecord = TestDataFactory.buildAccount('Test account 23');
        Insert accountRecord;

        Date oppCloseDate = System.Today() + 60;
        Opportunity opportunityRecord = TestDataFactory.buildOpportunity('Test Opp 23', oppCloseDate, accountRecord.Id, 'New');
        opportunityRecord.Country__c = 'India';
        opportunityRecord.Product_Group__c='Combination';
        Insert opportunityRecord;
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
        User userRec = createUser();

        Opportunity opportunityRecord = [SELECT Id FROM Opportunity WHERE Name = 'Test Opp 23' LIMIT 1];
        
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        String latitude = '11.0928385';
        String longitude = '76.9988557';

        test.startTest();
        System.runAs(userRec){
            wrapper = UpdateOpptyLocationController.updateGeoLocation(opportunityRecord.Id, latitude, longitude);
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

        Opportunity opportunityRecord = [SELECT Id FROM Opportunity WHERE Name = 'Test Opp 23' LIMIT 1];

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        String latitude = '11.092838a';
        String longitude = '76.9988557';

        test.startTest();
        System.runAs(userRec){
            wrapper = UpdateOpptyLocationController.updateGeoLocation(opportunityRecord.Id, latitude, longitude);
        }
        test.stopTest();

        Boolean Success = false;
        if(wrapper.isSuccess == true){
            Success = true;
        }

        Assert.areEqual(false, Success, 'Record not updated');
    }
}