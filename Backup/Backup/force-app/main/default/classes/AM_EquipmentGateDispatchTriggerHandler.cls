public with sharing class AM_EquipmentGateDispatchTriggerHandler extends TriggerBaseHandler {

    public override void onBeforeInsert() {
        //Call this method on Update
        AM_HandleDateTimeUpdate.execute((List<Equipment_Gate_Dispatch__c>) Trigger.new);
    }

    public override void onBeforeUpdate(Map<Id, sObject> oldMap) {
        AM_HandleDateTimeUpdate.execute((Map<Id, Equipment_Gate_Dispatch__c>) oldMap, (Map<Id, Equipment_Gate_Dispatch__c>) Trigger.newMap);
    }
    
    public override void onAfterInsert() {
        AM_CreateCasesFromEquipmentDispatches.execute((List<Equipment_Gate_Dispatch__c>) Trigger.new);
    }
    
}