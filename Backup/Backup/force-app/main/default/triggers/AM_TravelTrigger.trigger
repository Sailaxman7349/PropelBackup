trigger AM_TravelTrigger on AM_Travel__c (after insert, before insert, before update,before delete,after update) {
    AM_TravelTriggerHandler handler = new AM_TravelTriggerHandler(Trigger.isInsert,
                                                                    Trigger.isUpdate,
                                                                    Trigger.old,
                                                                    Trigger.new,
                                                                    Trigger.newMap,
                                                                    Trigger.oldMap);
    
        
    if(Trigger.isBefore && Trigger.isInsert) {
        handler.beforeInsert();
    }
    if(Trigger.isBefore && Trigger.isUpdate) {
        handler.beforeUpdate();
    }
    if(Trigger.isAfter && Trigger.isUpdate) {
        handler.afterUpdate();
    }
    if(Trigger.isAfter && Trigger.isInsert) {
        handler.afterInsert();
    }
    if(Trigger.isBefore && Trigger.isDelete) {
        handler.beforeDelete();
    }
}