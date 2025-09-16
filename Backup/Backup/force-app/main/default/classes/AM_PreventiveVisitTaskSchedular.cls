global class AM_PreventiveVisitTaskSchedular implements Schedulable {    
    global void execute(SchedulableContext SC) {
        AM_PreventiveVisitTaskSchedularBatch batch = new AM_PreventiveVisitTaskSchedularBatch();
        Database.executeBatch(batch, 50); // The batch size can be adjusted as needed
    }
}