trigger AM_OrderItemTrigger on OrderItem (before update, before delete) {
    AM_OrderItemTriggerHandler.execute();
}