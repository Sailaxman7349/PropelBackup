@isTest
public class AM_UserLocationControllerTest {

    static User createUser(String userName) {
        User u = new User(
            FirstName = 'acd',
            LastName = 'User',
            Email = 'acdUser@example.com',
            Username = 'acdUser987@example.com',
            Alias = 'acdUser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'SUP123',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User'].Id,
            LanguageLocaleKey = 'en_US',
            UserPermissionsInteractionUser = true
        );
        insert u;
        return u;
    }

    static User_Location__c createUserLocation(User user, String latitude, String longitude, String timestamp) {
        User_Location__c location = new User_Location__c(
            User__c = user.Id,
            Latitude__c = latitude,
            Longitude__c = longitude,
            Timestamp__c = DateTime.valueOf(timestamp)
        );
        insert location;
        return location;
    }

    @isTest
    static void testUpdateUserCurrentLocation() {
        User user = createUser('TestUser');
        
        Test.startTest();
        AM_UserLocationController.updateUserCurrentLocation(
            user.Id, 
            '34.0522', 
            '-118.2437', 
            'TestUser', 
            '2024-11-07 12:00:00'
        );
        Test.stopTest();
        
        User_Location__c location = [SELECT User__c, Latitude__c, Longitude__c, Timestamp__c 
                                     FROM User_Location__c 
                                     WHERE User__c = :user.Id 
                                     ORDER BY CreatedDate DESC LIMIT 1];
        
        System.assertNotEquals(null, location, 'User location should be inserted.');
        System.assertEquals('34.0522', location.Latitude__c, 'Latitude should be 34.0522');
        System.assertEquals('-118.2437', location.Longitude__c, 'Longitude should be -118.2437');
        System.assertEquals(DateTime.valueOf('2024-11-07 12:00:00'), location.Timestamp__c, 'Timestamp should match.');
    }

    @isTest
    static void testGetLocationById() {
        User user = createUser('TestUserForLocation');
        
        User_Location__c location = createUserLocation(user, '34.0522', '-118.2437', '2024-11-07 12:00:00');
        
        Test.startTest();
        User_Location__c retrievedLocation = AM_UserLocationController.getLocationById(location.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, retrievedLocation, 'Location should be retrieved.');
        System.assertEquals(location.Latitude__c, retrievedLocation.Latitude__c, 'Latitude should match.');
        System.assertEquals(location.Longitude__c, retrievedLocation.Longitude__c, 'Longitude should match.');
    }

    @isTest
    static void testGetUserTravelHistory() {
        User user = createUser('TestUserHistory');
        
        createUserLocation(user, '34.0522', '-118.2437', '2024-11-07 12:00:00');
        createUserLocation(user, '36.7783', '-119.4179', '2024-11-07 14:00:00');
        
        String dateParam = '2024-11-07';

        Test.startTest();
        List<User_Location__c> history = AM_UserLocationController.getUserTravelHistory(user.Id, dateParam);
        Test.stopTest();
        
        System.assertEquals(2, history.size(), 'There should be 2 travel history records.');
        System.assertEquals('34.0522', history[0].Latitude__c, 'First location latitude should match.');
        System.assertEquals('36.7783', history[1].Latitude__c, 'Second location latitude should match.');
        System.assertEquals(user.Id, history[0].User__c, 'User ID should match.');
    }
}