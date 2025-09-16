trigger AM_AccountTrigger on Account (before update, after update) {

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

    AM_AccountTriggerHandler handler = new AM_AccountTriggerHandler((List<Account>) Trigger.new, (Map<Id, Account>) Trigger.oldMap);

    if (Trigger.isAfter && Trigger.isUpdate) {
        if (shouldSkipTrigger) {
            return;
        }
        handler.afterUpdate();
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        if (shouldSkipTrigger) {
            return;
        }
        handler.beforeUpdate();
    }
}