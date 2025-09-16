public with sharing class AM_WrcPdfAuraController {
    @AuraEnabled(cacheable=true)
    public static Boolean checkWrcReport(Id caseId){
        Boolean showPdf = false;
        List<Warranty_Registration_Certificate__c> wrcList = [SELECT Id FROM Warranty_Registration_Certificate__c WHERE Activity__c =: caseId];
        if(!wrcList.isEmpty() && wrcList.size() > 0){
            showPdf = true;
        }
        return showPdf;
    }

    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId) {
        Id contentId = AM_UtilClass.generateAndSavePdf(caseId, Constants.wrcVfPageName, Constants.wrcPdfTitle, Constants.wrcPdfPathOnClient);
        return contentId;      
    }
}