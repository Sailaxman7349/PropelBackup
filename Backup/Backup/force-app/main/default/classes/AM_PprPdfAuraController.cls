public with sharing class AM_PprPdfAuraController {
    @AuraEnabled(cacheable=true)
    public static Boolean checkPlantPerformanceReport(Id caseId){
        Boolean showPdf = false;
        List<Plant_Performance_Report__c> pprList = [SELECT Id FROM Plant_Performance_Report__c WHERE Case__c =: caseId];
        if(!pprList.isEmpty() && pprList.size() > 0){
            showPdf = true;
        }
        return showPdf;
    }

    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId) {
        Id contentId = AM_UtilClass.generateAndSavePdf(caseId, Constants.pprVfPageName, Constants.pprPdfTitle, Constants.pprPdfPathOnClient);
        return contentId;      
    }
}