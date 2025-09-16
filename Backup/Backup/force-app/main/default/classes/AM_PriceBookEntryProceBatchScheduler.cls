global class AM_PriceBookEntryProceBatchScheduler implements Schedulable {
    global void execute(SchedulableContext SC) {
        AM_PriceBookEntryProcessingBatch batch = new AM_PriceBookEntryProcessingBatch();
        Database.executeBatch(batch, 50); // The batch size can be adjusted as needed
    }
}