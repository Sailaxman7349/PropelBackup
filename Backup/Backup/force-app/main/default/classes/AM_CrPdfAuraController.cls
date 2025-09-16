public with sharing class AM_CrPdfAuraController {
    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId) {
        Id contentId = AM_UtilClass.generateAndSavePdf(caseId, Constants.crVfPageName, Constants.crPdfTitle, Constants.crPdfPathOnClient);
        return contentId;      
    }
}