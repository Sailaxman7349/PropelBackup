public with sharing class SsEsignCompController {
    
    @AuraEnabled(cacheable=true)
    public static AM_UtilClass.SignUrlWrapper getAllSignUrl(String caseId, String recordTypeName){
        AM_UtilClass.SignUrlWrapper wrapper = new AM_UtilClass.SignUrlWrapper();
        wrapper = AM_UtilClass.getAllSignUrlForJc(caseId, recordTypeName);
        return wrapper;
    }

    @AuraEnabled
    public static String uploadSignFile(String imageURL, String name, String caseId) {
        String signUrl = AM_UtilClass.uploadSignFileForJc(imageURL, name, caseId);
        return signUrl;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper deleteSignUrl(String caseId, String signTitle){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        wrapper = AM_UtilClass.deleteSignUrlForJc(caseId, signTitle);
        return wrapper;
    }

    @AuraEnabled
    public static Id saveAsPDF(String caseId, String peSign, String qeSign, String seSign) {
        Id contentId = AM_UtilClass.saveJcPdf(caseId, peSign, qeSign, seSign, Constants.sjcRecordTypeName, Constants.sjcHeaderName, Constants.sjcVfPageName, Constants.sjcPdfType, Constants.sjcPdfPathOnClient, Constants.sjcPdfTitle);
        return contentId;
    }
}