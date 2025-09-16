@isTest
public with sharing class SsEsignCompControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('SJC EMAIL PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('JC', 'SJC PDF Contact 1', 'sjcpdf@sjcpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'sjcpdfsignuser2@example.com';
        String email = 'sjcpdfsignuser2@example.com';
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

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'SJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        RecordType recordTypesOfSecondary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Secondary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];

        Test.startTest();
        AM_UtilClass.SignUrlWrapper wrapper = new AM_UtilClass.SignUrlWrapper();
        System.runAs(u){
            ContentVersion contentPeSecondary = new ContentVersion();
            contentPeSecondary.PathOnClient = 'PeSignForSecondary.png';
            contentPeSecondary.Title = 'PeSignForSecondary';
            contentPeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentPeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentPeSecondary;

            ContentVersion contentQeSecondary = new ContentVersion();
            contentQeSecondary.PathOnClient = 'QeSignForSecondary.png';
            contentQeSecondary.Title = 'QeSignForSecondary';
            contentQeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentQeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentQeSecondary;

            ContentVersion contentSeSecondary = new ContentVersion();
            contentSeSecondary.PathOnClient = 'SeSignForSecondary.png';
            contentSeSecondary.Title = 'SeSignForSecondary';
            contentSeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentSeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentSeSecondary;

            wrapper = SsEsignCompController.getAllSignUrl(caseRecord.Id, recordTypesOfSecondary.DeveloperName);
        }
        Test.stopTest();

        Assert.areEqual(true, wrapper.peSignUrl != null, 'PeSignForSecondary available');
        Assert.areEqual(true, wrapper.qeSignUrl != null, 'QeSignForSecondary available');
        Assert.areEqual(true, wrapper.seSignUrl != null, 'SeSignForSecondary available');
    }

    @isTest
    static void uploadSignFileTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'SJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        String fileTitle = 'PeSignForSecondary';
        String pathOnClient = 'PeSignForSecondary.png';
        Blob base64Blob = blob.valueOf('SJC');
        String base64 = EncodingUtil.base64Encode(base64Blob);

        Test.startTest();
        String signUrl;
        System.runAs(u){
            signUrl = SsEsignCompController.uploadSignFile(base64, fileTitle, caseRecord.Id);
        }
        Test.stopTest();

        Assert.areEqual(true, signUrl != null, 'Sign Url not null');
    }

    @isTest
    static void deleteSignUrlTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'SJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        

        Test.startTest();
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        System.runAs(u){
            ContentVersion contentPeSecondary = new ContentVersion();
            contentPeSecondary.PathOnClient = 'PeSignForSecondary.png';
            contentPeSecondary.Title = 'PeSignForSecondary';
            contentPeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentPeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentPeSecondary;

            wrapper = SsEsignCompController.deleteSignUrl(caseRecord.Id, 'PeSignForSecondary');
        }
        Test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Sign deleted');
    }

    @isTest
    static void deleteSignUrlErrorTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'SJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.startTest();
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        System.runAs(u){
            wrapper = SsEsignCompController.deleteSignUrl(caseRecord.Id, 'PeSignForSecondary');
        }
        Test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Sign not deleted');
    }

    @isTest
    static void saveAsPDFTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'SJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.startTest();
        Id cvId;
        System.runAs(u){
            ContentVersion contentPeSecondary = new ContentVersion();
            contentPeSecondary.PathOnClient = 'PeSignForSecondary.png';
            contentPeSecondary.Title = 'PeSignForSecondary';
            contentPeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentPeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentPeSecondary;
            String peSign = '/sfc/servlet.shepherd/version/download/' + contentPeSecondary.Id;

            ContentVersion contentQeSecondary = new ContentVersion();
            contentQeSecondary.PathOnClient = 'QeSignForSecondary.png';
            contentQeSecondary.Title = 'QeSignForSecondary';
            contentQeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentQeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentQeSecondary;
            String qeSign = '/sfc/servlet.shepherd/version/download/' + contentQeSecondary.Id;

            ContentVersion contentSeSecondary = new ContentVersion();
            contentSeSecondary.PathOnClient = 'SeSignForSecondary.png';
            contentSeSecondary.Title = 'SeSignForSecondary';
            contentSeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentSeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentSeSecondary;
            String seSign = '/sfc/servlet.shepherd/version/download/' + contentSeSecondary.Id;
            
            cvId = SsEsignCompController.saveAsPDF(caseRecord.Id, peSign, qeSign, seSign);
        }
        Test.stopTest();

        Assert.areEqual(true, cvId != null, 'Sign not deleted');
    }

    @isTest
    static void saveAsPdfVersionTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'SJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.startTest();
        Id cvId;
        System.runAs(u){
            ContentVersion contentPeSecondary = new ContentVersion();
            contentPeSecondary.PathOnClient = 'PeSignForSecondary.png';
            contentPeSecondary.Title = 'PeSignForSecondary';
            contentPeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentPeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentPeSecondary;
            String peSign = '/sfc/servlet.shepherd/version/download/' + contentPeSecondary.Id;

            ContentVersion contentQeSecondary = new ContentVersion();
            contentQeSecondary.PathOnClient = 'QeSignForSecondary.png';
            contentQeSecondary.Title = 'QeSignForSecondary';
            contentQeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentQeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentQeSecondary;
            String qeSign = '/sfc/servlet.shepherd/version/download/' + contentQeSecondary.Id;

            ContentVersion contentSeSecondary = new ContentVersion();
            contentSeSecondary.PathOnClient = 'SeSignForSecondary.png';
            contentSeSecondary.Title = 'SeSignForSecondary';
            contentSeSecondary.VersionData = blob.valueOf('Test SJC Report Pdf');
            contentSeSecondary.FirstPublishLocationId = caseRecord.Id;
            insert contentSeSecondary;
            String seSign = '/sfc/servlet.shepherd/version/download/' + contentSeSecondary.Id;
            
            Id cvIdOld = SsEsignCompController.saveAsPDF(caseRecord.Id, peSign, qeSign, seSign);
            cvId = SsEsignCompController.saveAsPDF(caseRecord.Id, peSign, qeSign, seSign);
        }
        Test.stopTest();

        Assert.areEqual(true, cvId != null, 'Sign not deleted');
    }
}