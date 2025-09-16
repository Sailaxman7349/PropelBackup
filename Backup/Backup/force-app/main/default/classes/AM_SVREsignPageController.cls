global with sharing class AM_SVREsignPageController {

    public static ID objParentId{get;set;}
    public Static String imageURL{get;set;}
    public static Boolean isTest = false;

    public AM_SVREsignPageController() {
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
    }
    
    @RemoteAction
    global static Id saveAsPDF(String signatureId, Id parentId) {

        Id contentId = AM_UtilClass.saveVfAsPdf(signatureId, parentId, Constants.svrVfPageName, Constants.svrPdfType, Constants.svrPdfPathOnClient, Constants.svrPdfTitle);
        return contentId;
    }
}