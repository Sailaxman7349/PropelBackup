global without sharing  class AM_ESignPageController {
    
    public static ID objParentId{get;set;}
    public Static String imageURL{get;set;}
    public static Boolean isTest = false;
    
    public AM_ESignPageController(){
        Id caseId = apexpages.currentpage().getparameters().get('Id');
        Case serviceCase = new Case();
        serviceCase = [SELECT Id from Case Where Id =:caseId];
        objParentId = caseId;
    }
    
    @RemoteAction 
    global static String saveSignature(String signatureBody, id parentId){
        
        Attachment a = AM_UtilClass.buildAttachment(signatureBody, parentId);
        
        try{
            insert a;
        }
        catch(exception e){
            system.debug('Line '+e.getLineNumber() + ' Cause '+e.getCause());
        }
        
        return a.id;
        
        /*Attachment a = new Attachment();
        a.ParentId = parentId;
        a.Body = EncodingUtil.base64Decode(signatureBody);
        a.ContentType = 'image/png';
        a.Name = 'Signature';
        a.IsPrivate = False;
        
        try{
            insert a;
        }
        catch(exception e){
            system.debug('Line '+e.getLineNumber() + ' Cause '+e.getCause());
        }
        
        Attachment Signature = [select id,name from Attachment where id = : a.id ];
        return a.id;*/
    }
    
    @RemoteAction
    global static Id saveAsPDF(String signatureId, Id parentId) {

        Id contentId = AM_UtilClass.saveVfAsPdf(signatureId, parentId, 'AM_CustomerTraining', 'Field Training Report', Constants.TrainingPdf, Constants.TrainingReport);
        return contentId;
        
       /* Case caseRec = [Select Id, CaseNumber FROM Case Where Id = :parentId];
       
        System.debug('Entering saveAsPDF method');
        Attachment signature = [SELECT Id, Name FROM Attachment WHERE Id = :signatureId];
        
        imageURL = '/servlet/servlet.FileDownload?file=' + signature.Id;
        System.debug('Image URL: ' + imageURL);
        
        Blob pdfContent;
            PageReference pdfPage = Page.AM_CustomerTraining;
            pdfPage.getParameters().put('Id', parentId);
            pdfPage.getParameters().put('imageURL', imageURL);
            try {
                //pdfContent = 
                Blob body = Test.isRunningTest() ? Blob.valueOf('Test Body') : pdfPage.getContentAsPDF();
                
                List<Id> cdList = new List<Id>();
                List<ContentDocumentLink> cdLink = [SELECT Id, LinkedEntityId, ContentDocumentId, ShareType, Visibility FROM ContentDocumentLink Where LinkedEntityId = :parentId];
                for(ContentDocumentLink c: cdLink){
                    cdList.add(c.ContentDocumentId);
                }
                List<ContentVersion> CvList = [SELECT Id, Title, PDF_Type__c, FirstPublishLocationId, ContentDocumentId FROM ContentVersion Where ContentDocumentId In :cdList AND PDF_Type__c = 'Field Training Report' ];
                Integer version = CvList.size() + 1;
                ContentVersion fileToUpload = new ContentVersion();
                fileToUpload.FirstPublishLocationId = parentId;
                fileToUpload.PathOnClient = Constants.TrainingPdf;
                fileToUpload.VersionData = body;
                fileToUpload.PDF_Type__c = 'Field Training Report';
                if(CvList.size() >= 1){
                    fileToUpload.Title = Constants.TrainingReport +' - V' +version+ ' : ' + caseRec.CaseNumber;
                }
                else{
                    fileToUpload.Title = Constants.TrainingReport +' - V1 : ' + caseRec.CaseNumber;
                }
                insert fileToUpload;
                return fileToUpload.Id;
            } catch (Exception ex) {
                System.debug('Exception: ' + ex);
                return null;    
            }
        }*/
    }
}