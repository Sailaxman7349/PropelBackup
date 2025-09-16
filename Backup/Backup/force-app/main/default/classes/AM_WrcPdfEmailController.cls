public with sharing class AM_WrcPdfEmailController {
    @AuraEnabled  
    public static AM_UtilClass.EmailDetails getLatestDocumentForSendingAnEmail(String caseId){
        AM_UtilClass.EmailDetails em = new AM_UtilClass.EmailDetails();
        em = AM_UtilClass.getLatestDocument(caseId, Constants.caseWrcEmailTemplate, 'Warranty Registration Certificate is not available', Constants.wrcPdfType);
        return em;
    }
    
    @AuraEnabled  
    public static AM_UtilClass.EmailResponse sendingAnEmailFromMobile(String caseId){
        AM_UtilClass.EmailResponse response = new AM_UtilClass.EmailResponse();
        response = AM_UtilClass.sendEmailFromMobile(caseId, Constants.caseWrcEmailTemplate, 'Warranty Registration Certificate is not available', Constants.wrcPdfType);
        return response;
    }
}