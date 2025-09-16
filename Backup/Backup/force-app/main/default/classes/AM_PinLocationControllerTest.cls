@isTest
private with sharing class AM_PinLocationControllerTest {
    @TestSetup
    static void setup(){
        createUser();
        
        Account accountRecord = TestDataFactory.buildAccount('Test account 23');
        Insert accountRecord;

        Id serviceDARRecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Service');
        DateTime fromDate = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
        DateTime toDate = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
        String address1 = '123 Test Street';
        String country = 'India';
        String state = 'Tamil Nadu';
        String city = 'Coimbatore';
        String districtClass = 'A';
        String postalCode = '12345';
        
        AM_Travel__c dar  = TestDataFactory.buildServiceDAR(serviceDARRecordTypeId, fromDate, toDate, address1, country, state, city, districtClass, postalCode);
        insert dar;
    }

    @future
    private static void createUser(){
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
        Insert adminUser;
    }
    
    @isTest
    private static void getLocationDetailsTest(){
        User userRec = [SELECT Id FROM User WHERE Username = 'testuser123@123email.com.test'];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test account 23' LIMIT 1];

        AM_Travel__c teSampleRecord = new AM_Travel__c();
        System.runAs(userRec){
            teSampleRecord = TestDataFactory.createTravelRecord(accountRecord.Id);
            teSampleRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            teSampleRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            teSampleRecord.To_Date__c = toDateTime;
            teSampleRecord.TravelUser__c = userRec.Id;
            teSampleRecord.CurrencyIsoCode ='USD';
            Insert teSampleRecord;
        }
        
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(userRec){
            wrapper = AM_PinLocationController.getLocationDetails(teSampleRecord.Id);
        }
        test.stopTest();

        Boolean notNull = false;
        if(wrapper.result != null){
            notNull = true;
        }

        Assert.areEqual(true, notNull, 'getLocationDetails returning a record');
    }

    @isTest
    private static void getLocationDetailsWithWrongIdTest(){
        User userRec = [SELECT Id FROM User WHERE Username = 'testuser123@123email.com.test'];
        
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(userRec){
            wrapper = AM_PinLocationController.getLocationDetails('a041dfbdkfdbkjkfdv');
        }
        test.stopTest();

        Boolean notNull = false;
        if(wrapper.result != null){
            notNull = true;
        }

        Assert.areEqual(false, notNull, 'getLocationDetails returning a record');
    }

    @isTest
    private static void updateLocationTest(){
        User userRec = [SELECT Id FROM User WHERE Username = 'testuser123@123email.com.test'];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test account 23' LIMIT 1];

        AM_Travel__c teSampleRecord = new AM_Travel__c();
        System.runAs(userRec){
            teSampleRecord = TestDataFactory.createTravelRecord(accountRecord.Id);
            teSampleRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            teSampleRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            teSampleRecord.To_Date__c = toDateTime;
            teSampleRecord.TravelUser__c = userRec.Id;
            tesamplerecord.CurrencyIsoCode ='USD';
            Insert teSampleRecord;
        }

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(userRec){
            wrapper = AM_PinLocationController.updateLocation(teSampleRecord.Id, 11.0928385, 76.9988557);
        }
        test.stopTest();

        Boolean updated = false;
        if(wrapper.isSuccess == true){
            updated = true;
        }

        Assert.areEqual(true, updated, 'Record updated');
    }

    @isTest
    private static void updateLocationWrongIdTest(){
        User userRec = [SELECT Id FROM User WHERE Username = 'testuser123@123email.com.test'];
        
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(userRec){
            wrapper = AM_PinLocationController.updateLocation('a041dfbdkfdbkjkfdv', 11.0928385, 76.9988557);
        }
        test.stopTest();

        Boolean updated = false;
        if(wrapper.isSuccess == true){
            updated = true;
        }

        Assert.areEqual(false, updated, 'Record not updated');
    }
    @isTest
    static void testUpdateEntryLocation() {
        // Step 1: Set up test data
        List<AM_Travel__c> travelList = [SELECT Id FROM AM_Travel__c];
        Decimal latitude = 37.7749;
        Decimal longitude = -122.4194;
        
        // Step 2: Call the method under test
        Test.startTest();
        LWCServerCalloutWrapper result = AM_PinLocationController.updateEntryLocation(travelList[0].Id, latitude, longitude);
        Test.stopTest();
        
        // Step 3: Verify the results
        System.assert(result.isSuccess, 'Expected updateEntryLocation to succeed');
        
        // Query the updated record
        AM_Travel__c updatedTravel = [SELECT Entry_Location__Latitude__s, Entry_Location__Longitude__s, Entry_DateTime__c FROM AM_Travel__c WHERE Id = :travelList[0].Id];
        System.assertEquals(latitude, updatedTravel.Entry_Location__Latitude__s, 'Entry latitude should be updated');
        System.assertEquals(longitude, updatedTravel.Entry_Location__Longitude__s, 'Entry longitude should be updated');
    }
    @isTest
    private static void updateEntryLocationWrongIdTest(){
        User userRec = [SELECT Id FROM User WHERE Username = 'testuser123@123email.com.test'];
        
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(userRec){
            try{
                wrapper = AM_PinLocationController.updateEntryLocation('abc', 11.0928385, 76.9988557);
            }catch(exception e){
                Assert.areEqual('Invalid id: abc',e.getMessage());
            }
        }
        test.stopTest();

    }
    @isTest
    static void testUpdateExitLocation() {
        // Step 1: Set up test data
        List<AM_Travel__c> travelList = [SELECT Id FROM AM_Travel__c];
        AM_Travel__c testTravel =travelList[0];
        
        Decimal latitude = 34.0522;
        Decimal longitude = -118.2437;
        
        // Step 2: Call the method under test
        Test.startTest();
        LWCServerCalloutWrapper result = AM_PinLocationController.updateExitLocation(testTravel.Id, latitude, longitude);
        Test.stopTest();
        
        // Step 3: Verify the results
        System.assert(result.isSuccess, 'Expected updateExitLocation to succeed');
        
        // Query the updated record
        AM_Travel__c updatedTravel = [SELECT Exit_Location__Latitude__s, Exit_Location__Longitude__s, Exit_DateTime__c FROM AM_Travel__c WHERE Id = :testTravel.Id];
        System.assertEquals(latitude, updatedTravel.Exit_Location__Latitude__s, 'Exit latitude should be updated');
        System.assertEquals(longitude, updatedTravel.Exit_Location__Longitude__s, 'Exit longitude should be updated');
    }
    @isTest
    private static void updateExitLocationWrongIdTest(){
        User userRec = [SELECT Id FROM User WHERE Username = 'testuser123@123email.com.test'];
        
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(userRec){
            try{
                wrapper = AM_PinLocationController.updateExitLocation('abc', 11.0928385, 76.9988557);
            }catch(exception e){
                Assert.areEqual('Invalid id: abc',e.getMessage());
            }
            
        }
        test.stopTest();

        
    }
    @isTest
    static void testGetLocationDetailsForService() {
        // Step 1: Set up test data
        List<AM_Travel__c> travelList = [SELECT Id FROM AM_Travel__c];
        AM_Travel__c testTravel =travelList[0];
        testTravel.Location__Latitude__s = 37.7749;
        testTravel.Location__Longitude__s = -122.4194;
        testTravel.Entry_DateTime__c = System.now().addDays(-1);
        testTravel.Exit_DateTime__c = System.now();
        testTravel.Entry_Location__Latitude__s = 37.7749;
        testTravel.Entry_Location__Longitude__s = -122.4194;
        testTravel.Exit_Location__Latitude__s = 34.0522;
        testTravel.Exit_Location__Longitude__s = -118.2437;
        UPDATE testTravel;
        
        // Step 2: Call the method under test
        Test.startTest();
        LWCServerCalloutWrapper result = AM_PinLocationController.getLocationDetailsForService(testTravel.Id);
        Test.stopTest();
        
        // Step 3: Verify the results
        System.assert(result.isSuccess, 'Expected getLocationDetailsForService to succeed');
        
        AM_Travel__c returnedTravel = (AM_Travel__c)result.result;
        
        System.assertEquals(37.7749, returnedTravel.Location__Latitude__s, 'Location latitude should match');
        System.assertEquals(-122.4194, returnedTravel.Location__Longitude__s, 'Location longitude should match');
        System.assertEquals(testTravel.Entry_DateTime__c, returnedTravel.Entry_DateTime__c, 'Entry datetime should match');
        System.assertEquals(testTravel.Exit_DateTime__c, returnedTravel.Exit_DateTime__c, 'Exit datetime should match');
        System.assertEquals(37.7749, returnedTravel.Entry_Location__Latitude__s, 'Entry location latitude should match');
        System.assertEquals(-122.4194, returnedTravel.Entry_Location__Longitude__s, 'Entry location longitude should match');
        System.assertEquals(34.0522, returnedTravel.Exit_Location__Latitude__s, 'Exit location latitude should match');
        System.assertEquals(-118.2437, returnedTravel.Exit_Location__Longitude__s, 'Exit location longitude should match');
    }
    @isTest
    private static void getDetailsWrongIdTest(){
        User userRec = [SELECT Id FROM User WHERE Username = 'testuser123@123email.com.test'];
        
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(userRec){
            try{
                wrapper = AM_PinLocationController.getLocationDetailsForService('abc');
            }catch(exception e){
                Assert.areEqual('Invalid id: abc',e.getMessage());
            }
            
        }
        test.stopTest();
    }
}