public with sharing class PgTestChecklistCompController {
    @AuraEnabled(cacheable=true)
    public static LWCServerCalloutWrapper getChecklistRecords(String pprId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        List<Plant_Performance_Report_LineItem__c> checklistRecords = new List<Plant_Performance_Report_LineItem__c>();
        checklistRecords = [SELECT Id, Name, BC_Number__c, Conveyor_Identification__c, Sample_Product_Name__c, Speed__c, Material_Weight_Sample_1__c, Material_Weight_Sample_2__c, Material_Weight_Sample_3__c, Material_Weight_Sample_4__c, Capacity_Gradation__c, Capacity_TPH__c, Capacity_Percentage__c, Sample_1_tph__c, Sample_1_Percentage__c, Sample_2_tph__c, Sample_2_Percentage__c, Plant_Performance_Report__c FROM Plant_Performance_Report_LineItem__c WHERE Plant_Performance_Report__c =: pprId ORDER BY CreatedDate ASC];
        wrapper.isSuccess = true;
        wrapper.resultList = checklistRecords;
        return wrapper;
    }

    @AuraEnabled(cacheable=false)
    public static LWCServerCalloutWrapper upsertChecklistRecords(List<Plant_Performance_Report_LineItem__c> recordList){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            list<Database.UpsertResult> srList = Database.upsert(recordList, true);
            wrapper.isSuccess = true;
            System.debug('srList : ' + srList);
            for(Database.UpsertResult sr : srList){
                if(!sr.isSuccess()){
                    System.debug('sr : ' + sr);
                    wrapper.isSuccess = false;
                }
            }
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            System.debug('Error in expense update : ' + e.getMessage());
        }
        return wrapper;
    }
}