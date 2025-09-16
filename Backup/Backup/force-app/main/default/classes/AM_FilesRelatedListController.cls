/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 01-14-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public without sharing  class AM_FilesRelatedListController {
    @AuraEnabled(Cacheable=false)
    public static List<Map<String, String>>  updateFile(Id recordId, Map<String, String> file, Boolean makePrimary) {
        ContentVersion contentVersionU = new ContentVersion(Id = file.get('Id'), Primary__c = makePrimary);
        update contentVersionU;
        System.debug('@@@@ Updated Content Version @@@@@ '+contentVersionU);
        return getRelatedFiles(recordId);
    }
    @AuraEnabled(Cacheable=false)
    public static List<Map<String, String>> getRelatedFiles(Id recordId) {
            System.debug('@@@@@ Record Id @@@ '+recordId);
        List<Map<String, String>> filesData = new List<Map<String, String>>();
        
        // Query ContentDocumentLink to get related ContentDocumentIds
        List<ContentDocumentLink> documentLinks = [SELECT ContentDocumentId
                                                   FROM ContentDocumentLink
                                                   WHERE LinkedEntityId = :recordId];

        // Query ContentVersion based on the ContentDocumentIds
        Set<Id> contentDocumentIds = new Set<Id>();
        for (ContentDocumentLink link : documentLinks) {
            contentDocumentIds.add(link.ContentDocumentId);
        }
        
        List<ContentVersion> contentVersions = [SELECT Id, Title, ContentDocumentId, VersionData, Primary__c
                                               FROM ContentVersion
                                               WHERE ContentDocumentId IN :contentDocumentIds];
        
        // Build the result data
        for (ContentVersion contentVersion : contentVersions) {
            Map<String, String> fileInfo = new Map<String, String>();
            fileInfo.put('Title', contentVersion.Title);
            fileInfo.put('Id', contentVersion.Id);
            fileInfo.put('DocumentId', '/lightning/r/ContentDocument/' + contentVersion.ContentDocumentId + '/view');
            fileInfo.put('Url', '/lightning/r/ContentVersion/' + contentVersion.Id + '/view');
            fileInfo.put('IsPrimary', String.valueOf(contentVersion.Primary__c));
            filesData.add(fileInfo);
        }
            System.debug('@@@ filesData @@@ '+filesData);
        return filesData;
    }
}