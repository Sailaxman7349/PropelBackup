@isTest
public with sharing class PsEsignCompControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('PJC EMAIL PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('JC', 'PJC PDF Contact 1', 'pjcpdf@pjcpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'pjcpdfsignuser2@example.com';
        String email = 'pjcpdfsignuser2@example.com';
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
    public static void getAllSignUrlTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'PJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        RecordType recordTypesOfPrimary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Primary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];

        Test.startTest();
        AM_UtilClass.SignUrlWrapper wrapper = new AM_UtilClass.SignUrlWrapper();
        System.runAs(u){
            ContentVersion contentPePrimary = new ContentVersion();
            contentPePrimary.PathOnClient = 'PeSignForPrimary.png';
            contentPePrimary.Title = 'PeSignForPrimary';
            contentPePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentPePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentPePrimary;

            ContentVersion contentQePrimary = new ContentVersion();
            contentQePrimary.PathOnClient = 'QeSignForPrimary.png';
            contentQePrimary.Title = 'QeSignForPrimary';
            contentQePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentQePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentQePrimary;

            ContentVersion contentSePrimary = new ContentVersion();
            contentSePrimary.PathOnClient = 'SeSignForPrimary.png';
            contentSePrimary.Title = 'SeSignForPrimary';
            contentSePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentSePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentSePrimary;

            wrapper = PsEsignCompController.getAllSignUrl(caseRecord.Id, recordTypesOfPrimary.DeveloperName);
        }
        Test.stopTest();

        Assert.areEqual(true, wrapper.peSignUrl != null, 'PeSignForPrimary available');
        Assert.areEqual(true, wrapper.qeSignUrl != null, 'QeSignForPrimary available');
        Assert.areEqual(true, wrapper.seSignUrl != null, 'SeSignForPrimary available');
    }

    @isTest
    static void uploadSignFileTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'PJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        String fileTitle = 'PeSignForPrimary';
        String pathOnClient = 'PeSignForPrimary.png';
        Blob base64Blob = blob.valueOf('PJC');
        String base64 = EncodingUtil.base64Encode(base64Blob);

        Test.startTest();
        String signUrl;
        System.runAs(u){
            signUrl = PsEsignCompController.uploadSignFile(base64, fileTitle, caseRecord.Id);
        }
        Test.stopTest();

        Assert.areEqual(true, signUrl != null, 'Sign Url not null');
    }

    @isTest
    static void deleteSignUrlTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'PJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        

        Test.startTest();
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        System.runAs(u){
            ContentVersion contentPePrimary = new ContentVersion();
            contentPePrimary.PathOnClient = 'PeSignForPrimary.png';
            contentPePrimary.Title = 'PeSignForPrimary';
            contentPePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentPePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentPePrimary;

            wrapper = PsEsignCompController.deleteSignUrl(caseRecord.Id, 'PeSignForPrimary');
        }
        Test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Sign deleted');
    }

    @isTest
    static void deleteSignUrlErrorTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'PJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.startTest();
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        System.runAs(u){
            wrapper = PsEsignCompController.deleteSignUrl(caseRecord.Id, 'PeSignForPrimary');
        }
        Test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Sign not deleted');
    }

    @isTest
    static void saveAsPDFTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'PJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.startTest();
        Id cvId;
        System.runAs(u){
            ContentVersion contentPePrimary = new ContentVersion();
            contentPePrimary.PathOnClient = 'PeSignForPrimary.png';
            contentPePrimary.Title = 'PeSignForPrimary';
            contentPePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentPePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentPePrimary;
            String peSign = '/sfc/servlet.shepherd/version/download/' + contentPePrimary.Id;

            ContentVersion contentQePrimary = new ContentVersion();
            contentQePrimary.PathOnClient = 'QeSignForPrimary.png';
            contentQePrimary.Title = 'QeSignForPrimary';
            contentQePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentQePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentQePrimary;
            String qeSign = '/sfc/servlet.shepherd/version/download/' + contentQePrimary.Id;

            ContentVersion contentSePrimary = new ContentVersion();
            contentSePrimary.PathOnClient = 'SeSignForPrimary.png';
            contentSePrimary.Title = 'SeSignForPrimary';
            contentSePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentSePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentSePrimary;
            String seSign = '/sfc/servlet.shepherd/version/download/' + contentSePrimary.Id;
            
            cvId = PsEsignCompController.saveAsPDF(caseRecord.Id, peSign, qeSign, seSign);
        }
        Test.stopTest();

        Assert.areEqual(true, cvId != null, 'Sign not deleted');
    }

    @isTest
    static void saveAsPdfVersionTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'PJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.startTest();
        Id cvId;
        System.runAs(u){
            ContentVersion contentPePrimary = new ContentVersion();
            contentPePrimary.PathOnClient = 'PeSignForPrimary.png';
            contentPePrimary.Title = 'PeSignForPrimary';
            contentPePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentPePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentPePrimary;
            String peSign = '/sfc/servlet.shepherd/version/download/' + contentPePrimary.Id;

            ContentVersion contentQePrimary = new ContentVersion();
            contentQePrimary.PathOnClient = 'QeSignForPrimary.png';
            contentQePrimary.Title = 'QeSignForPrimary';
            contentQePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentQePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentQePrimary;
            String qeSign = '/sfc/servlet.shepherd/version/download/' + contentQePrimary.Id;

            ContentVersion contentSePrimary = new ContentVersion();
            contentSePrimary.PathOnClient = 'SeSignForPrimary.png';
            contentSePrimary.Title = 'SeSignForPrimary';
            contentSePrimary.VersionData = blob.valueOf('Test PJC Report Pdf');
            contentSePrimary.FirstPublishLocationId = caseRecord.Id;
            insert contentSePrimary;
            String seSign = '/sfc/servlet.shepherd/version/download/' + contentSePrimary.Id;
            
            Id cvIdOld = PsEsignCompController.saveAsPDF(caseRecord.Id, peSign, qeSign, seSign);
            cvId = PsEsignCompController.saveAsPDF(caseRecord.Id, peSign, qeSign, seSign);
        }
        Test.stopTest();

        Assert.areEqual(true, cvId != null, 'Sign not deleted');
    }
}