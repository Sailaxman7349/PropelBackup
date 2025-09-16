/**
 * Created by jahangirmohammad on 29/01/2024.
 */

trigger AM_LeadTrigger on Lead (after update) {
    AM_LeadTriggerHandler handler = new AM_LeadTriggerHandler((Map<Id, Lead>) Trigger.oldMap,
            (Map<Id,Lead>) Trigger.newMap);
    if(Trigger.isUpdate & Trigger.isAfter) {
        handler.afterUpdate();
    }
}