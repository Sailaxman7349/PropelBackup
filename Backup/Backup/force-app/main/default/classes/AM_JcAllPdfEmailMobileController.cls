public with sharing class AM_JcAllPdfEmailMobileController {
    @AuraEnabled  
    public static AM_UtilClass.EmailResponse sendingAnEmailFromMobile(String caseId){
        AM_UtilClass.EmailResponse response = new AM_UtilClass.EmailResponse();
        response = AM_UtilClass.sendEmailFromMobileForJcAll(caseId, Constants.caseJcEmailTemplate, 'Joint Commissioning Reports is not available', Constants.pjcPdfType, Constants.sjcPdfType, Constants.tjcPdfType);
        return response;
    }
}