global class AM_SAPCustomerCalloutBatchScheduler {
	public void execute(SchedulableContext SC) {
        AM_SAPCustomerCalloutBatch batch = new AM_SAPCustomerCalloutBatch();
        Database.executeBatch(batch, 50); // The batch size can be adjusted as needed
    }
}