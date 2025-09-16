public with sharing class AM_SvrPdfAuraController {
    @AuraEnabled(cacheable=true)
    public static Boolean checkServiceVisitReport(Id caseId){
        Boolean showPdf = false;
        List<Service_Visit_Report__c> svrList = [SELECT Id FROM Service_Visit_Report__c WHERE Case__c =: caseId];
        if(!svrList.isEmpty() && svrList.size() > 0){
            showPdf = true;
        }
        return showPdf;
    }

    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId) {
        Id contentId = AM_UtilClass.generateAndSavePdf(caseId, Constants.svrVfPageName, Constants.svrPdfTitle, Constants.svrPdfPathOnClient);
        return contentId;      
    }
}