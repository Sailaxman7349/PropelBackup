trigger AM_EquipmentGateDispatchTrigger on Equipment_Gate_Dispatch__c (before insert,
                                                                       before update,
                                                                       before delete, 
																	   after insert,
                                                                       after update,
                                                                       after delete,
                                                                       after undelete) {
    TriggerBaseHandler.execute(new AM_EquipmentGateDispatchTriggerHandler());
}