public class AM_LeaveManagementController {

    public void processLeaves() {
        Date today = Date.today();

        List<Leaves__c> todayLeaves = [SELECT Id, Service_Engineer__c FROM Leaves__c WHERE Start_Date__c = :today];
        if (todayLeaves.isEmpty()) {
            System.debug('No Leaves Found Today');
        }

        Set<Id> leaveUserIds = new Set<Id>();
        for (Leaves__c leave : todayLeaves) {
            leaveUserIds.add(leave.Service_Engineer__c);
        }

        Map<Id, Service_Territory_User_Mapping__c> stumMap = new Map<Id, Service_Territory_User_Mapping__c>(
            [SELECT Id, Regional_Manager__c, Substitute_RM__c FROM Service_Territory_User_Mapping__c WHERE Regional_Manager__c IN :leaveUserIds]
        );

        if (stumMap.isEmpty()) {
			system.debug('No Service Territory User Mapping Records ');
        }

        Set<Id> rmOwnerIds = new Set<Id>();
        Id substituteUserId;

        for (Service_Territory_User_Mapping__c stum : stumMap.values()) {
            substituteUserId = stum.Substitute_RM__c;

            if (substituteUserId == null || String.isBlank(stum.Substitute_RM__c)) {
                System.debug('Substitute RM is not available for the RM ' + stum.Regional_Manager__c + ', please contact your system admin ');
                continue;
            }

            if (leaveUserIds.contains(stum.Regional_Manager__c)) {
                rmOwnerIds.add(stum.Regional_Manager__c);
            }

        }

        if (!rmOwnerIds.isEmpty() && substituteUserId != null ) {
            updateCasesAndTasks(rmOwnerIds, substituteUserId);
        }

    }

    private void updateCasesAndTasks(Set<Id> rmOwnerIds, Id substituteUserId) {
        List<Case> casesToUpdate = [SELECT Id, OwnerId FROM Case WHERE OwnerId IN :rmOwnerIds AND Status != 'Closed'];
        List<Task> tasksToUpdate = [SELECT Id, OwnerId FROM Task WHERE OwnerId IN :rmOwnerIds AND Status != 'Completed'];
        List<ProcessInstanceWorkitem> pendingApprovals = [SELECT Id, ActorId, ProcessInstance.TargetObjectId FROM ProcessInstanceWorkitem WHERE ActorId IN :rmOwnerIds AND ProcessInstance.Status = 'Pending'];

        for (Case caseRecord : casesToUpdate) {
            caseRecord.OwnerId = substituteUserId;
        }

        for (Task taskRecord : tasksToUpdate) {
            taskRecord.OwnerId = substituteUserId;
        }

        for (ProcessInstanceWorkitem approval : pendingApprovals) {
            approval.ActorId = substituteUserId;
        }

        if (!pendingApprovals.isEmpty()) {
            update pendingApprovals;
        }

        if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }

        if (!tasksToUpdate.isEmpty()) {
            update tasksToUpdate;
        }
    }

}