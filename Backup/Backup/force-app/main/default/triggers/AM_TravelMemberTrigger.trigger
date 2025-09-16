trigger AM_TravelMemberTrigger on AM_TravelMember__c (after insert, after update, after delete) {

	if (Trigger.isInsert) {
        TravelMemberHelper.isTravelMemberInsert = true;
    }

    AM_TravelMemberTriggerHandler handler = new AM_TravelMemberTriggerHandler(Trigger.isInsert,
                                                                    Trigger.isUpdate,
                                                                    Trigger.old,
                                                                    Trigger.new,
                                                                    Trigger.newMap,
                                                                    Trigger.oldMap);
    
        
    if(Trigger.isAfter && Trigger.isInsert) {
        handler.afterInsert();
		TravelMemberHelper.isTravelMemberInsert = false;
    }
    if(Trigger.isAfter && Trigger.isUpdate) {
        handler.afterUpdate();
    }
    if(Trigger.isAfter && Trigger.isDelete) {
        handler.afterDelete();
    }
}