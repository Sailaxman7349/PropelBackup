trigger AM_OrderTrigger on Order (after insert, before update, after update) {

    List<System_Configuration_Values__c> triggerConfigList = [ 
        SELECT Id, Value__c 
        FROM System_Configuration_Values__c 
        WHERE Name = 'DontRunTriggers'
    ];

    Boolean shouldSkipTrigger = false;
    if (!triggerConfigList.isEmpty()) {
        System_Configuration_Values__c triggerConfig = triggerConfigList[0];
        if (triggerConfig != null && triggerConfig.Value__c != null &&
            triggerConfig.Value__c.equalsIgnoreCase('true')) {
            shouldSkipTrigger = true;
        }
    }

    AM_OrderTriggerHandler handler = new AM_OrderTriggerHandler(Trigger.new, Trigger.oldMap);

    if (Trigger.isBefore && Trigger.isUpdate) {
        if (shouldSkipTrigger) {
            return;
        }
        handler.beforeUpdate();
    }

    if (Trigger.isAfter && Trigger.isUpdate) {
        if (shouldSkipTrigger) {
            return;
        }
        handler.afterUpdate();
    }

    if (Trigger.isAfter && Trigger.isInsert) {
        if (shouldSkipTrigger) {
            return;
        }
        handler.afterInsert();
    }
}