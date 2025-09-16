public with sharing class AM_RockSamplePdfAuraController {
    @AuraEnabled(cacheable=true)
    public static Boolean checkRockSampleReport(Id caseId){
        Boolean showPdf = false;
        List<Rock_Sample_Collection_Report__c> rscList = [SELECT Id FROM Rock_Sample_Collection_Report__c WHERE Case__c =: caseId];
        if(!rscList.isEmpty() && rscList.size() > 0){
            showPdf = true;
        }
        return showPdf;
    }

    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId) {
        Id contentId = AM_UtilClass.generateAndSavePdf(caseId, Constants.rscVfPageName, Constants.rscPdfTitle, Constants.rscPdfPathOnClient);
        return contentId;      
    }
}