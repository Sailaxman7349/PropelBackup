public with sharing class AM_RockSampleCollectionCompController {
    @AuraEnabled(cacheable=true)
    public static LWCServerCalloutWrapper getRockSampleRecord(String recId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        Rock_Sample_Collection_Report__c rscr = [SELECT Id, Name, Case__c, Output_machine_1__c, Output_machine_2__c, Output_machine_3__c, Output_machine_4__c, Output_machine_5__c, Output_machine_6__c, Output_machine_7__c, Output_machine_8__c, Output_machine_9__c, Output_machine_10__c, Rock_sample_type_1__c, Rock_sample_type_2__c, Rock_sample_type_3__c, Rock_sample_type_4__c, Rock_sample_type_5__c, Rock_sample_type_6__c, Rock_sample_type_7__c, Rock_sample_type_8__c, Rock_sample_type_9__c, Rock_sample_type_10__c, No_of_sample_1__c, No_of_sample_2__c, No_of_sample_3__c, No_of_sample_4__c, No_of_sample_5__c, No_of_sample_6__c, No_of_sample_7__c, No_of_sample_8__c, No_of_sample_9__c, No_of_sample_10__c, Weight_of_the_sample_1__c, Weight_of_the_sample_2__c, Weight_of_the_sample_3__c, Weight_of_the_sample_4__c, Weight_of_the_sample_5__c, Weight_of_the_sample_6__c, Weight_of_the_sample_7__c, Weight_of_the_sample_8__c, Weight_of_the_sample_9__c, Weight_of_the_sample_10__c FROM Rock_Sample_Collection_Report__c WHERE Id = :recId];
        wrapper.isSuccess = true;
        wrapper.result = rscr;
        return wrapper;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper updateRockSampleRecord(Rock_Sample_Collection_Report__c updatedDetails){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            Update updatedDetails;
            wrapper.isSuccess = true;
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            // throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }
}