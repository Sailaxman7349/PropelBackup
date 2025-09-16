public with sharing class HourlyPlantStatusController {
    @AuraEnabled(cacheable=true)
    public static List<Hourly_Line_Item__c> getHourlyDetails(String recordId) {
        return [SELECT Id, Time_Slots__c , Plant_Status__c ,Remarks__c,Inactive_Minutes__c,Active_Minutes__c FROM Hourly_Line_Item__c WHERE Hour_to_Hour_Progress_Report__c =: recordId ORDER BY Time_Slots__c ASC];
    }
    
    @AuraEnabled
    public static String updateHours(List<Hourly_Line_Item__c> hrs){
        try {
            update hrs;
            return 'ok';
            
        }catch (Exception e) {
            if (e.getMessage() != null) {
                // Splitting the error message by 'first error:'
                List<String> messageParts = e.getMessage().split('first error:');
                if (messageParts.size() > 1) {
                    return messageParts[1].trim(); // Returns the part after 'first error:'
                } else {
                    return e.getMessage(); // Return full message if 'first error:' is not found
                }
            } else {
                return 'An unexpected error occurred';
            }
        }
            
    }
}