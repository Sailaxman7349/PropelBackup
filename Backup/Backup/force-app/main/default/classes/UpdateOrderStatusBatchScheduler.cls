global without sharing class UpdateOrderStatusBatchScheduler implements Schedulable {
    global void execute(SchedulableContext SC) {
        Database.executeBatch(new UpdateOrderStatusBatch());
    }
}