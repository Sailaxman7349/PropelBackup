public class AM_LeavesEndManagementController {
    public void removeSubstitutesForEndingLeaves() {
        Date today = Date.today();
        
        List<Leaves__c> leavesList = [SELECT Id, End_Date__c, Service_Engineer__c FROM Leaves__c WHERE End_Date__c = :today];

        Set<Id> rmUserIds = new Set<Id>();
        
        for (Leaves__c leave : leavesList) {
            if (leave.Service_Engineer__c != null) {
                rmUserIds.add(leave.Service_Engineer__c);
            }
        }
        
        List<Service_Territory_User_Mapping__c> stumRecords = [SELECT Id, Substitute_RM__c, Regional_Manager__c FROM Service_Territory_User_Mapping__c WHERE Regional_Manager__c IN :rmUserIds];
        
        for (Service_Territory_User_Mapping__c stum : stumRecords) {
            if (stum.Substitute_RM__c != null) {
                stum.Substitute_RM__c = null;
            }
        }
        
        if (!stumRecords.isEmpty()) {
            update stumRecords;
        }
    }
}