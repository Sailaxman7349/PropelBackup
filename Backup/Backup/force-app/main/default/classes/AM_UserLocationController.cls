public with sharing class AM_UserLocationController {
    @AuraEnabled
    public static void updateUserCurrentLocation(String userId, String latitude, String longitude, String userName, String timestamp) {
        User_Location__c userLocation = new User_Location__c();
        userLocation.User__c = userId;
        userLocation.Latitude__c = latitude;
        userLocation.Longitude__c = longitude;
        userLocation.Timestamp__c = DateTime.valueOf(timestamp);
        insert userLocation;
    }

    @AuraEnabled(cacheable=true)
    public static List<User> getUsers() {
        return [SELECT Id, Name FROM User ORDER BY Name];
    }
    
    @AuraEnabled(cacheable=true)
    public static User_Location__c getLocationById(Id recordId) {
        return [SELECT Latitude__c, Longitude__c FROM User_Location__c WHERE Id = :recordId LIMIT 1];
    }

    @AuraEnabled
    public static List<User_Location__c> getUserTravelHistory(String userId, String dateparam) {
        Date selectedDate = Date.valueOf(dateparam);
        DateTime startDateTime = DateTime.newInstance(selectedDate, Time.newInstance(0, 0, 0, 0));
        DateTime endDateTime = DateTime.newInstance(selectedDate, Time.newInstance(23, 59, 59, 999));

        return [SELECT Latitude__c, Longitude__c, Timestamp__c,User__r.Name 
                FROM User_Location__c 
                WHERE User__c = :userId 
                AND Timestamp__c >= :startDateTime 
                AND Timestamp__c <= :endDateTime
                ORDER BY CreatedDate ASC];
    }
}