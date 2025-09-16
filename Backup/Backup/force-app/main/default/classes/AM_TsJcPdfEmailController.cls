public with sharing class AM_TsJcPdfEmailController {
    @AuraEnabled  
    public static AM_UtilClass.EmailDetails getLatestDocumentForSendingAnEmail(String caseId){
        AM_UtilClass.EmailDetails em = new AM_UtilClass.EmailDetails();
        em = AM_UtilClass.getLatestDocument(caseId, Constants.caseTjcEmailTemplate, 'Tertiary Station - Joint Commissioning Report is not available', Constants.tjcPdfType);
        return em;
    }
    
    @AuraEnabled
    public static AM_UtilClass.EmailResponse sendingAnEmailFromMobile(String caseId){
        AM_UtilClass.EmailResponse response = new AM_UtilClass.EmailResponse();
        response = AM_UtilClass.sendEmailFromMobile(caseId, Constants.caseTjcEmailTemplate, 'Tertiary Station - Joint Commissioning Report is not available', Constants.tjcPdfType);
        return response;
    }
}