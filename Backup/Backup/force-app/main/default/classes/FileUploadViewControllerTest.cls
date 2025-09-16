@isTest
public without sharing class FileUploadViewControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('SVR Account 1');
        accountRecord.Type = 'Existing Customer';
        accountRecord.Billing_Address_1__c = '123, new fair lane';
        accountRecord.Billing_Address_2__c = '2nd street';
        accountRecord.BillingCountry__c = 'India';
        accountRecord.BillingState__c = 'Tamil Nadu';
        accountRecord.Billing_District__c = 'Coimbatore';
        accountRecord.Billing_Area__c = 'Coimbatore South';
        accountRecord.Billing_Postal_Code__c = '635001';
        accountRecord.Billing_District_Class__c = 'B';
        Insert accountRecord;

        Contact contactRecord = TestDataFactory.buildContact('SVR', 'Conect 1', 'svr@svrtest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Test Case', 'Test Case Description', 'New', 'High');
        insert caseRecord;

        Service_Visit_Report__c svReport = TestDataFactory.buildSVR(caseRecord.Id);
        Insert svReport;

        RecordType recordTypes = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Jaw_Crusher' AND SobjectType = 'UE_and_MP_Service_Report__c' LIMIT 1];
        UE_and_MP_Service_Report__c ueMpRecord = TestDataFactory.buildueMpServiceReport(svReport.Id);
        ueMpRecord.RecordTypeId = recordTypes.Id;
        ueMpRecord.Model__c = 'Jaw Crusher';
        Insert ueMpRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'svruser@example.com';
        String email = 'svruser@example.com';
        String alias = 'admin';
        String lastName = 'Admin';
        String timeZoneSidKey = 'America/Los_Angeles';
        String localeSidKey = 'en_US';
        String emailEncodingKey = 'UTF-8';
        String languageLocaleKey = 'en_US';
        
        User adminUser = TestDataFactory.buildUser(profileName,username,email,alias,lastName,timeZoneSidKey,localeSidKey,emailEncodingKey,languageLocaleKey);
        //insert adminUser;
        
        return adminUser;
    }

    @isTest
    static void uploadUeMpFileTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Jaw Crusher' LIMIT 1].Id;

        String fileTitle = 'SVR File';
        String pathOnClient = 'SVR File.png';
        Blob base64Blob = blob.valueOf('SVR');
        String base64 = EncodingUtil.base64Encode(base64Blob);

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = FileUploadViewController.uploadUeMpFile(base64, fileTitle, pathOnClient, ueMpId, 'CP-1');
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'File Uploaded');
    }

    @isTest
    static void getAttachmentsTest(){
        User u = createUser();
        Id ueMpId = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Jaw Crusher' LIMIT 1].Id;

        List<ContentDocument> cdList = new List<ContentDocument>();

        test.startTest();
        System.runAs(u){
            ContentVersion cv = new ContentVersion ();
            cv.VersionData = blob.valueOf('svr');
            cv.Title = 'SVR File';
            cv.PathOnClient = 'SVR File.png';
            cv.FirstPublishLocationId = ueMpId;
            cv.CP_Row_Name_fileupload__c = 'CP-1';

            Insert cv;

            cdList = FileUploadViewController.getAttachments(ueMpId, 'CP-1');
        }
        test.stopTest();

        Assert.areEqual(true, cdList.size() > 0, 'Attachment available');
    }


    @isTest
    static void deleteAttachmentTest(){
        User u = createUser();
        UE_and_MP_Service_Report__c ueMp = [SELECT Id FROM UE_and_MP_Service_Report__c WHERE Model__c = 'Jaw Crusher' LIMIT 1];

        ContentVersion cv = new ContentVersion ();
        cv.VersionData = blob.valueOf('svr');
        cv.Title = 'SVR File';
        cv.PathOnClient = 'SVR File.png';
        cv.FirstPublishLocationId = ueMp.Id;
        cv.CP_Row_Name_fileupload__c = 'CP-1';

        Insert cv;

        String contentDocId = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE LatestPublishedVersionId =: cv.Id].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = FileUploadViewController.deleteAttachment(contentDocId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'File Deleted');
    }
}