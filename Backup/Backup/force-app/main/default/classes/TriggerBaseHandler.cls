/**
* TriggerBaseHandler.cls
* 
* Base class to handle the Trigger execution.
*/
public with sharing abstract class TriggerBaseHandler {
    /**
* finds the lowest level of Org_Level_Settings__c instance based on the running user.
* @return Boolean,
*/
    // private Boolean isApexTriggersActive() {
    //     return (Org_Level_Settings__c.getInstance().Deactive_Apex_Triggers__c == false);
    // }
    //List to hold the records in trigger context.
    protected List<SObject> sObjectRecords;
    //public List<SObject> sObjectRecords;
    //SobjectType to hold the schema of the SObject in trigger context
    protected Schema.SObjectType sObjectType;
    //TriggerController to hold the active state of the trigger handler in trigger context
    public static TriggerBaseHandler activeHandler;
    /**
* Generic method to start the trigger execution.
*/
    public static void execute(TriggerBaseHandler handler) {
        if (TriggerBaseHandler.activeHandler == null) {
            handler.execute();
        } else {
            TriggerBaseHandler.activeHandler.inProgressEntry(handler);
        }
    }
    /**
* Method to execute chained trigger making sure the active handler is always
* pointing to the correct trigger handler
*/
    private void inProgressEntry(TriggerBaseHandler handler) {
        //execute new trigger handler
        handler.execute();
        //Reset the activeHandler so that it points to the current class
        TriggerBaseHandler.activeHandler = this;
    }
    /**
* Method to execute the required trigger methods based on the triggers context
*/
    private void execute() {
        //Trigger won't execute if the global setting is set to true to disable the Apex Trigger at Org level.
        // if (isApexTriggersActive() == false) {
        //     return;
        // }
        //set the active Handler so that it references the trigger handler in context
        TriggerBaseHandler.activeHandler = this;
        if (Trigger.isBefore) {
            if (Trigger.isInsert) {
                this.constructHandler(Trigger.new).onBeforeInsert();
            } 
            else if (Trigger.isUpdate) {
                this.constructHandler(Trigger.new).onBeforeUpdate(Trigger.oldMap);
            } else if (Trigger.isDelete) {
                this.constructHandler(Trigger.oldMap.values()).onBeforeDelete();
            }
        } else if (Trigger.isAfter) {
            if (Trigger.isInsert) {
                this.constructHandler(Trigger.new).onAfterInsert();
            } 
            else if (Trigger.isUpdate) {
                this.constructHandler(Trigger.new).onAfterUpdate(Trigger.oldMap);
            } else if (Trigger.isDelete) {
                this.constructHandler(Trigger.oldMap.values()).onAfterDelete();
            } else if (Trigger.isUndelete) {
                this.constructHandler(Trigger.new).onAfterUndelete();
            }
        }
    }
    /**
* generic method to build the handler state to make sure
* all the trigger handlers are instanciated with their default constructor.
*
* @return TriggerBaseHandler
*/
    private TriggerBaseHandler constructHandler(final List<SObject> records) {
        this.sObjectRecords = records;
        this.sObjectType = sObjectRecords.getSObjectType();
        return this;
    }
    //Method executed to perform BEFORE_INSERT operations, override if applicable
    protected virtual void onBeforeInsert() {
    }
    //Method executed to perform AFTER_INSERT operations, override if applicable
    protected virtual void onAfterInsert() {
    }
    //Method executed to perform BEFORE_UPDATE operations, override if applicable
    protected virtual void onBeforeUpdate(final Map<Id, sObject> oldMap) {
    }
    //Method executed to perform AFTER_UPDATE operations, override if applicable
    protected virtual void onAfterUpdate(final Map<Id, sObject> oldMap) {
    }
    //Method executed to perform BEFORE_DELETE operations, override if applicable
    protected virtual void onBeforeDelete() {
    }
    //Method executed to perform AFTER_DELETE operations, override if applicable
    protected virtual void onAfterDelete() {
    }
    //Method executed to perform AFTER_UNDELETE operations, override if applicable
    protected virtual void onAfterUndelete() {
    }
}