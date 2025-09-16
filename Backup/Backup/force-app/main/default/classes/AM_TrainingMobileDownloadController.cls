global with sharing class AM_TrainingMobileDownloadController {
    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId) {
        System.debug(caseId);
        Case caseRec = [SELECT Id, CaseNumber FROM Case WHERE Id = :caseId LIMIT 1];
        System.debug('Entering generateAndSavePdf method');

        Blob pdfContent;
        PageReference pdfPage = Page.AM_CustomerTraining; 
        pdfPage.getParameters().put('id', caseId);
        try{
            Blob body = Test.isRunningTest() ? Blob.valueOf('Test Body') : pdfPage.getContentAsPDF();

        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = 'Training Report';
        contentVersion.PathOnClient = 'TrainingReport.pdf';
        contentVersion.VersionData = body;
        contentVersion.IsMajorVersion = true;
        insert contentVersion;

        ContentDocumentLink link = new ContentDocumentLink();
        link.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1].ContentDocumentId;
        link.LinkedEntityId = caseId;
        insert link;

        return contentVersion.Id;
        }
        catch (Exception ex) {
            System.debug('Exception: ' + ex);
            return null;
        }        
    }
    @AuraEnabled(cacheable=true)
    public static Boolean checkTrainingReport(Id caseId){
        Boolean showPdf = false;
        List<Trainee_Details__c> trainingReportList = [SELECT Id FROM Trainee_Details__c WHERE Case__c = :caseId];
        if(!trainingReportList.isEmpty() && trainingReportList.size() > 0){
            showPdf = true;
        }
        return showPdf;
    }
}