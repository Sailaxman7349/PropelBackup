@isTest
public without sharing class AM_FileUploadControllerTest {

    @testSetup
    static void setupTestData() {
        Account acc = TestDataFactory.buildAccount('Test Account');
        insert acc;

        Opportunity opp = TestDataFactory.buildOpportunity('Test Opportunity', System.today().addDays(5), acc.Id, 'New');
        opp.Country__c='India';
        opp.Product_Group__c='Combination';
        insert opp;

        Flowsheet__c fl = TestDataFactory.buildFlowSheet(opp.Id);
        insert fl;
    }

    @isTest
    static void uploadFileTest() {
        Flowsheet__c fl = [SELECT Id FROM Flowsheet__c LIMIT 1];

        String fileTitle = 'flowSheet File';
        String pathOnClient = 'flowSheet File.pdf';
        Blob base64Blob = Blob.valueOf('flowSheet pdf');
        String base64 = EncodingUtil.base64Encode(base64Blob);
        boolean primary = true;

        test.startTest();
        Boolean isUpload = AM_FileUploadController.uploadFile(base64, fileTitle, pathOnClient, fl.Id, primary);
        test.stopTest();

        Assert.areEqual(true,isUpload , 'File Uploaded');
    }

    @isTest
    static void uploadFileWithoutFileTest() {
        Flowsheet__c fl = [SELECT Id FROM Flowsheet__c LIMIT 1];

        test.startTest();
        Boolean isUpload = AM_FileUploadController.uploadFile(null, null, null, fl.Id, true);
        test.stopTest();

        Assert.areEqual(null,isUpload);
    }
}