trigger AM_CaseTrigger on Case (before insert,
                                before update,
                                before delete, 
								after insert,
                                after update,
                                after delete,
                                after undelete) {
TriggerBaseHandler.execute(new AM_CaseTriggerHandler());
}