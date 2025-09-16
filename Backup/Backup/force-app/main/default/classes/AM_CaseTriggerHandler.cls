public with sharing class AM_CaseTriggerHandler extends TriggerBaseHandler {
    public override void onBeforeInsert() {
        AM_CaseOwnerAssignment_FieldAssignment.projectManagersFieldAssignment((List<Case>)Trigger.new, new Map<Id, Case>());
        AM_CaseOwnerAssignment_FieldAssignment.assignCaseOwnersBeforeInsert((List<Case>)Trigger.new);
    }

    public override void onBeforeUpdate(Map<Id, sObject> oldMap) {
        AM_CaseOwnerAssignment_FieldAssignment.caseManagersFieldAssignment((List<Case>)Trigger.new, (Map<Id, Case>)oldMap);
        AM_CaseOwnerAssignment_FieldAssignment.assignCaseOwnersBeforeUpdate((Map<Id, Case>)oldMap, (List<Case>)Trigger.new);
        AM_CaseOwnerAssignment_FieldAssignment.assignAndUpdateRMUserForJCPCase((Map<Id, Case>)oldMap, (List<Case>)Trigger.new);
    }
    
    public override void onAfterInsert() {
         Map<Id, Case> caseMap = (Map<Id, Case>) Trigger.newMap;
        AM_CaseEventBuilder caseEventBuilder = new AM_CaseEventBuilder(
            true, 
            false,
            null, 
            (List<Case>)Trigger.new, 
            caseMap, 
            null 
        );
        caseEventBuilder.onAfterInsert();
    }
   
}