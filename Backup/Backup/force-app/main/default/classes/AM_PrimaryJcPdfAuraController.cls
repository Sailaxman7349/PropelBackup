public with sharing class AM_PrimaryJcPdfAuraController {
    @AuraEnabled(cacheable=true)
    public static Boolean checkPrimaryJcReport(Id caseId){
        Boolean showPdf = false;
        Id primaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = :Constants.pjcRecordTypeName].Id;
        List<Joint_Commissioning_Report__c> pjcList = [SELECT Id FROM Joint_Commissioning_Report__c WHERE Case__c =: caseId AND RecordTypeId = :primaryRecordTypeId];
        if(!pjcList.isEmpty() && pjcList.size() > 0){
            showPdf = true;
        }
        return showPdf;
    }

    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId) {
        Id contentId = AM_UtilClass.downloadPdfForJc(caseId, Constants.pjcRecordTypeName, Constants.pjcHeaderName, Constants.pjcVfPageName, Constants.pjcPdfTitle, Constants.pjcPdfPathOnClient);
        return contentId;      
    }
}