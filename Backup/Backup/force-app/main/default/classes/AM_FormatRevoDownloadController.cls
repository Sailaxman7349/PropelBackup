public with sharing class AM_FormatRevoDownloadController {
    @AuraEnabled
    public static Id generateAndSavePdf(Id amcOmcId, String startDate, String endDate ) {

        System.debug('Entering generateAndSavePdf method');

        Blob pdfContent;
        PageReference pdfPage = new PageReference('/apex/AM_FormatRevoPdfPage'); 
        pdfPage.getParameters().put('amcOmcId', amcOmcId);
        pdfPage.getParameters().put('startDate', startDate);
        pdfPage.getParameters().put('endDate', endDate);
        try{
            Blob body = Test.isRunningTest() ? Blob.valueOf('Test Body') : pdfPage.getContentAsPDF();
            Date sDate;
            Date eDate;
            String title;
            String pathOnClient;

            if(startDate != null && endDate != null){
                sDate = date.valueOf(startDate);
                eDate = date.valueOf(endDate);
                title = sDate.format() + ' - ' + eDate.format() + ' - FormatRevo';
                pathOnClient =  sDate.format() + ' - ' + eDate.format() + ' - FormatRevo.pdf';
            } else {
                title = 'FormatRevo';
                pathOnClient = 'FormatRevo.pdf';
            }
            
            
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = title;
            contentVersion.PathOnClient = pathOnClient;
            contentVersion.VersionData = body;
            contentVersion.IsMajorVersion = true;
            insert contentVersion;
            
            ContentDocumentLink link = new ContentDocumentLink();
            link.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1].ContentDocumentId;
            link.LinkedEntityId = amcOmcId;
            insert link;
            
            return contentVersion.Id;
        }
        catch (Exception ex) {
            System.debug('Exception: ' + ex);
            return null;
        }        
    }
}