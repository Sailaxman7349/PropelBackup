public with sharing class FileUploadViewController {
    @AuraEnabled
    public static LWCServerCalloutWrapper uploadUeMpFile(String base64, String fileTitle, String pathOnClient, String ueMpId, String currentRowName){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            ContentVersion cv = new ContentVersion ();
            cv.VersionData = EncodingUtil.base64Decode(base64);
            cv.Title = fileTitle;
            cv.PathOnClient = pathOnClient;
            cv.FirstPublishLocationId = ueMpId;
            cv.CP_Row_Name_fileupload__c = currentRowName;

            Database.SaveResult sr = Database.insert(cv, false);

            if(sr.isSuccess()){
                wrapper.isSuccess = true;
                wrapper.result = cv;
            }
            else{
                wrapper.isSuccess = false;
                System.debug('Error in upload : ' + sr.getErrors());
            }
        } 
        catch (Exception e) {
            System.debug('Error in upload : ' + e.getMessage());
            // throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled
    public static List<ContentDocument> getAttachments(String ueMpId, String currentRowName){
        List<ContentDocument> cdList = new List<ContentDocument>();
        try {
            List<ContentVersion> cvList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE FirstPublishLocationId =: ueMpId AND CP_Row_Name_fileupload__c =: currentRowName];
            // List<ContentDocumentLink> cdlList =  [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: ueMpId];
            System.debug('cdlList : ' + cvList);

            if(cvList.size() > 0 && !cvList.isEmpty()){
                Set<Id> cdIds = new Set<Id>();
                for(ContentVersion cv : cvList){
                    cdIds.add(cv.ContentDocumentId);
                }

                cdList = [SELECT Id, Title, FileExtension FROM ContentDocument WHERE Id IN :cdIds];
            }
        } 
        catch (Exception e) {
            System.debug('Error in upload : ' + e.getMessage());
            // throw new AuraHandledException(e.getMessage());
        }
        return cdList;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper deleteAttachment(String contentDocId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            List<ContentDocument> cdList =  [SELECT Id FROM ContentDocument WHERE Id =: contentDocId];
            wrapper.isSuccess = false;
            if(cdList.size() > 0 && !cdList.isEmpty()){
                delete cdList;
                wrapper.isSuccess = true;
            }
        } 
        catch (Exception e) {
            System.debug('Error in upload : ' + e.getMessage());
            // throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }
}