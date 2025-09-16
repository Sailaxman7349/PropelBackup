@isTest
private class AM_FilesRelatedListControllerTest {
    @isTest
    static void testUpdateFile() {
        Case csRecord = new Case();
        insert csRecord;

        ContentVersion contentVersion = new ContentVersion(
                Title          = 'a picture',
                PathOnClient   = 'Pic.jpg',
                VersionData    = Blob.valueOf('Test Content'),
                Primary__c = true,
                IsMajorVersion = true);
        insert contentVersion;

        List<ContentDocument> documents = [SELECT Id,
                Title,
                LatestPublishedVersionId
        FROM ContentDocument];

        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = csRecord.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.ShareType = 'V';
        cdl.Visibility = 'AllUsers';
        insert cdl;


        List<Map<String, String>> result = AM_FilesRelatedListController.getRelatedFiles(csRecord.Id);

        List<Map<String, String>> updatedResult = AM_FilesRelatedListController.updateFile(csRecord.Id,result.get(0), false);
        System.assertEquals('false', updatedResult.get(0).get('IsPrimary'));
    }

    @isTest
    static void testGetRelatedFiles() {
        Case csRecord = new Case();
        insert csRecord;

        ContentVersion contentVersion = new ContentVersion(
                Title          = 'a picture',
                PathOnClient   = 'Pic.jpg',
                VersionData    = Blob.valueOf('Test Content'),
                Primary__c = true,
                IsMajorVersion = true);
        insert contentVersion;

        List<ContentDocument> documents = [SELECT Id,
                Title,
                LatestPublishedVersionId
        FROM ContentDocument];

        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = csRecord.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.ShareType = 'V';
        cdl.Visibility = 'AllUsers';
        insert cdl;

        List<Map<String, String>> result = AM_FilesRelatedListController.getRelatedFiles(csRecord.Id);
        System.assertEquals(1, result.size());
    }
}