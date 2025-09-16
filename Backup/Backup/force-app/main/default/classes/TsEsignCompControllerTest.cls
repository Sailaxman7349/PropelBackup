@isTest
public with sharing class TsEsignCompControllerTest {
    @TestSetup
    static void setup(){

        Account accountRecord = TestDataFactory.buildAccount('TJC EMAIL PDF Account 1');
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

        Contact contactRecord = TestDataFactory.buildContact('JC', 'TJC PDF Contact 1', 'tjcpdf@tjcpdftest.com', accountRecord.Id);
        Insert contactRecord;

        Case caseRecord = TestDataFactory.buildCase(accountRecord.Id, contactRecord.Id, 'Case', 'Case', 'New', 'Medium');
        Insert caseRecord;
    }

    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'tjcpdfsignuser2@example.com';
        String email = 'tjcpdfsignuser2@example.com';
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

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'TJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];
        RecordType recordTypesOfTertiary = [SELECT Id, Name, DeveloperName, SobjectType FROM RecordType WHERE DeveloperName = 'Tertiary_Station' AND SobjectType = 'Joint_Commissioning_Report__c' LIMIT 1];

        Test.startTest();
        AM_UtilClass.SignUrlWrapper wrapper = new AM_UtilClass.SignUrlWrapper();
        System.runAs(u){
            ContentVersion contentPeTertiary = new ContentVersion();
            contentPeTertiary.PathOnClient = 'PeSignForTertiary.png';
            contentPeTertiary.Title = 'PeSignForTertiary';
            contentPeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentPeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentPeTertiary;

            ContentVersion contentQeTertiary = new ContentVersion();
            contentQeTertiary.PathOnClient = 'QeSignForTertiary.png';
            contentQeTertiary.Title = 'QeSignForTertiary';
            contentQeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentQeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentQeTertiary;

            ContentVersion contentSeTertiary = new ContentVersion();
            contentSeTertiary.PathOnClient = 'SeSignForTertiary.png';
            contentSeTertiary.Title = 'SeSignForTertiary';
            contentSeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentSeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentSeTertiary;

            wrapper = TsEsignCompController.getAllSignUrl(caseRecord.Id, recordTypesOfTertiary.DeveloperName);
        }
        Test.stopTest();

        Assert.areEqual(true, wrapper.peSignUrl != null, 'PeSignForTertiary available');
        Assert.areEqual(true, wrapper.qeSignUrl != null, 'QeSignForTertiary available');
        Assert.areEqual(true, wrapper.seSignUrl != null, 'SeSignForTertiary available');
    }

    @isTest
    static void uploadSignFileTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'TJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        String fileTitle = 'PeSignForTertiary';
        String pathOnClient = 'PeSignForTertiary.png';
        Blob base64Blob = blob.valueOf('TJC');
        String base64 = EncodingUtil.base64Encode(base64Blob);

        Test.startTest();
        String signUrl;
        System.runAs(u){
            signUrl = TsEsignCompController.uploadSignFile(base64, fileTitle, caseRecord.Id);
        }
        Test.stopTest();

        Assert.areEqual(true, signUrl != null, 'Sign Url not null');
    }

    @isTest
    static void deleteSignUrlTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'TJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        

        Test.startTest();
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        System.runAs(u){
            ContentVersion contentPeTertiary = new ContentVersion();
            contentPeTertiary.PathOnClient = 'PeSignForTertiary.png';
            contentPeTertiary.Title = 'PeSignForTertiary';
            contentPeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentPeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentPeTertiary;

            wrapper = TsEsignCompController.deleteSignUrl(caseRecord.Id, 'PeSignForTertiary');
        }
        Test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Sign deleted');
    }

    @isTest
    static void deleteSignUrlErrorTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'TJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.startTest();
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        System.runAs(u){
            wrapper = TsEsignCompController.deleteSignUrl(caseRecord.Id, 'PeSignForTertiary');
        }
        Test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Sign not deleted');
    }

    @isTest
    static void saveAsPDFTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'TJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.startTest();
        Id cvId;
        System.runAs(u){
            ContentVersion contentPeTertiary = new ContentVersion();
            contentPeTertiary.PathOnClient = 'PeSignForTertiary.png';
            contentPeTertiary.Title = 'PeSignForTertiary';
            contentPeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentPeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentPeTertiary;
            String peSign = '/sfc/servlet.shepherd/version/download/' + contentPeTertiary.Id;

            ContentVersion contentQeTertiary = new ContentVersion();
            contentQeTertiary.PathOnClient = 'QeSignForTertiary.png';
            contentQeTertiary.Title = 'QeSignForTertiary';
            contentQeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentQeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentQeTertiary;
            String qeSign = '/sfc/servlet.shepherd/version/download/' + contentQeTertiary.Id;

            ContentVersion contentSeTertiary = new ContentVersion();
            contentSeTertiary.PathOnClient = 'SeSignForTertiary.png';
            contentSeTertiary.Title = 'SeSignForTertiary';
            contentSeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentSeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentSeTertiary;
            String seSign = '/sfc/servlet.shepherd/version/download/' + contentSeTertiary.Id;
            
            cvId = TsEsignCompController.saveAsPDF(caseRecord.Id, peSign, qeSign, seSign);
        }
        Test.stopTest();

        Assert.areEqual(true, cvId != null, 'Sign not deleted');
    }

    @isTest
    static void saveAsPdfVersionTest(){
        User u = createUser();

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'TJC EMAIL PDF Account 1' LIMIT 1];
        Case caseRecord = [SELECT Id FROM Case WHERE AccountId =: accountRecord.Id LIMIT 1];

        Test.startTest();
        Id cvId;
        System.runAs(u){
            ContentVersion contentPeTertiary = new ContentVersion();
            contentPeTertiary.PathOnClient = 'PeSignForTertiary.png';
            contentPeTertiary.Title = 'PeSignForTertiary';
            contentPeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentPeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentPeTertiary;
            String peSign = '/sfc/servlet.shepherd/version/download/' + contentPeTertiary.Id;

            ContentVersion contentQeTertiary = new ContentVersion();
            contentQeTertiary.PathOnClient = 'QeSignForTertiary.png';
            contentQeTertiary.Title = 'QeSignForTertiary';
            contentQeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentQeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentQeTertiary;
            String qeSign = '/sfc/servlet.shepherd/version/download/' + contentQeTertiary.Id;

            ContentVersion contentSeTertiary = new ContentVersion();
            contentSeTertiary.PathOnClient = 'SeSignForTertiary.png';
            contentSeTertiary.Title = 'SeSignForTertiary';
            contentSeTertiary.VersionData = blob.valueOf('Test TJC Report Pdf');
            contentSeTertiary.FirstPublishLocationId = caseRecord.Id;
            insert contentSeTertiary;
            String seSign = '/sfc/servlet.shepherd/version/download/' + contentSeTertiary.Id;
            
            Id cvIdOld = TsEsignCompController.saveAsPDF(caseRecord.Id, peSign, qeSign, seSign);
            cvId = TsEsignCompController.saveAsPDF(caseRecord.Id, peSign, qeSign, seSign);
        }
        Test.stopTest();

        Assert.areEqual(true, cvId != null, 'Sign not deleted');
    }
}