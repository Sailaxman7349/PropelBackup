public with sharing class AM_TertiaryJcPdfAuraController {
    @AuraEnabled(cacheable=true)
    public static Boolean checkTertiaryJcReport(Id caseId){
        Boolean showPdf = false;
        Id tertiaryRecordTypeId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE DeveloperName = :Constants.tjcRecordTypeName].Id;
        List<Joint_Commissioning_Report__c> tjcList = [SELECT Id FROM Joint_Commissioning_Report__c WHERE Case__c =: caseId AND RecordTypeId = :tertiaryRecordTypeId];
        if(!tjcList.isEmpty() && tjcList.size() > 0){
            showPdf = true;
        }
        return showPdf;
    }

    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId) {
        Id contentId = AM_UtilClass.downloadPdfForJc(caseId, Constants.tjcRecordTypeName, Constants.tjcHeaderName, Constants.tjcVfPageName, Constants.tjcPdfTitle, Constants.tjcPdfPathOnClient);
        return contentId;      
    }
}