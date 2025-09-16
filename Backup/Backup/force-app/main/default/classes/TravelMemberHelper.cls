public class TravelMemberHelper {

	public static Boolean isTravelMemberInsert = false;
    public static void createTravelMembers(List<AM_Travel__c> newTravelList) {
        List<AM_TravelMember__c> travelMembersToInsert = new List<AM_TravelMember__c>();
        Set<String> userNames = new Set<String>(); 
		

        // Gather user names from Joint_Visit_Users__c
        for (AM_Travel__c travel : newTravelList) {
            if (travel.Joint_Visit__c == 'Yes' && String.isNotBlank(travel.Joint_Visit_Users__c)) {
                List<String> members = travel.Joint_Visit_Users__c.split(',');
                for (String member : members) {
                    if (String.isNotBlank(member)) {
                        userNames.add(member.trim());
                    }
                }
            }
        }

        // Create a map of user names to user IDs
        Map<String, Id> userMap = new Map<String, Id>();
        if (!userNames.isEmpty()) {
            for (User user : [SELECT Id, Name FROM User WHERE Name IN :userNames]) {
                userMap.put(user.Name, user.Id);
            }
        }

        // Create travel member records
        for (AM_Travel__c travel : newTravelList) {
            if (travel.Joint_Visit__c == 'Yes' && String.isNotBlank(travel.Joint_Visit_Users__c)) {
                List<String> members = travel.Joint_Visit_Users__c.split(',');
                for (String member : members) {
                    String trimmedMember = member.trim();
                    if (String.isNotBlank(trimmedMember) && userMap.containsKey(trimmedMember)) {
                        travelMembersToInsert.add(new AM_TravelMember__c(
                            Travel__c = travel.Id,
                            User__c = userMap.get(trimmedMember)
                        ));
                    }
                }
            }
        }

        // Insert the new Travel Member records
        if (!travelMembersToInsert.isEmpty()) {
            insert travelMembersToInsert;
        }
    }
}