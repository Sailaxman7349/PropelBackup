public without sharing  class AM_FileUploadController {
    @AuraEnabled
    public static Boolean uploadFile(String base64, String fileTitle, String pathOnClient, String recordId,boolean primary){
        try {
            ContentVersion cv = new ContentVersion ();
            cv.VersionData = EncodingUtil.base64Decode(base64);
            cv.Title = fileTitle;
            cv.PathOnClient = pathOnClient;
            cv.FirstPublishLocationId = recordId;
            cv.Primary__c = primary;

            Insert cv;

            return true;
        } 
        catch (Exception e) {
            System.debug('Error in upload : ' + e.getMessage());
            return null;
            // throw new AuraHandledException(e.getMessage());
        }
    }
}