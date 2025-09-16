public with sharing class AM_SecondaryJcPdfAuraController {
    @AuraEnabled(cacheable=true)
    public static Boolean checkSecondaryJcReport(Id caseId){
        Boolean showPdf = false;
        Id secondaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = :Constants.sjcRecordTypeName].Id;
        List<Joint_Commissioning_Report__c> pjcList = [SELECT Id FROM Joint_Commissioning_Report__c WHERE Case__c =: caseId AND RecordTypeId = :secondaryRecordTypeId];
        if(!pjcList.isEmpty() && pjcList.size() > 0){
            showPdf = true;
        }
        return showPdf;
    }

    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId) {
        Id contentId = AM_UtilClass.downloadPdfForJc(caseId, Constants.sjcRecordTypeName, Constants.sjcHeaderName, Constants.sjcVfPageName, Constants.sjcPdfTitle, Constants.sjcPdfPathOnClient);
        return contentId;      
    }
}