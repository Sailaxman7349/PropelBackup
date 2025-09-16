public with sharing class AM_CrPdfEmailController {
    @AuraEnabled  
    public static AM_UtilClass.EmailDetails getLatestDocumentForSendingAnEmail(String caseId){
        AM_UtilClass.EmailDetails em = new AM_UtilClass.EmailDetails();
        em = AM_UtilClass.getLatestDocument(caseId, Constants.caseCrEmailTemplate, 'Erection Report is not available', Constants.crPdfType);
        return em;
    }
    
    @AuraEnabled  
    public static AM_UtilClass.EmailResponse sendingAnEmailFromMobile(String caseId){
        AM_UtilClass.EmailResponse response = new AM_UtilClass.EmailResponse();
        response = AM_UtilClass.sendEmailFromMobile(caseId, Constants.caseCrEmailTemplate, 'Erection Report is not available', Constants.crPdfType);
        return response;
    }
}