trigger AM_ExpenseTrigger on AM_Expense__c (before insert, before update) {
    AM_ExpenseTriggerHandler handler = new AM_ExpenseTriggerHandler(Trigger.isInsert,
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
}