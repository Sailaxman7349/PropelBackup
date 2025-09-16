public without sharing class AM_OrderItemTriggerHandler {
    public static void execute() {
        List<OrderItem> oldItems = Trigger.old;
        List<OrderItem> newItems = Trigger.new;
        if(Trigger.isDelete) {
                for(OrderItem oItem : oldItems) {
                    oItem.addError('You dont have permission to delete Order Product');
                }
        }
            if(Trigger.isUpdate) {
                for(OrderItem oItem : newItems) {
                    if(!oItem.ForceUpdate__c) {
                        oItem.addError('You dont have permission to edit Order Product');
                    } else {
                        oItem.ForceUpdate__c = false;
                    }
                }
            }
        }


}