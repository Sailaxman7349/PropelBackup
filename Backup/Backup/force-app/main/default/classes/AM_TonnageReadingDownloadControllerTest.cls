@isTest
public class AM_TonnageReadingDownloadControllerTest {

    @TestSetup
    static void setup() {
        Account accountRecord = TestDataFactory.buildAccount('Hours Account 1');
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

        Plant__c plantRecord = new Plant__c(Customer__c = accountRecord.Id, Name = 'AM');
        Insert plantRecord;

        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant_Stage__c = 'Aggregates crushing 2 stage;Soling crushing 1 stage;Dry sand 3 stage', Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;

        List<Tonnage_Details_Record__c> tonnageRecord = [SELECT Id FROM Tonnage_Details_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id];
        List<Tonnage_Details_Record__c> tonnageRecordList = new List<Tonnage_Details_Record__c>();
        for(Tonnage_Details_Record__c tw : tonnageRecord){
            tw.Cum_Till_Date_Start__c = 100;
            tonnageRecordList.add(tw);
        }
        update tonnageRecordList;
        

        for (Integer i = 0; i < 2; i++) {
            Tonnage_Details_Reading__c trRecord = new Tonnage_Details_Reading__c(
                Tonnage_Details_Record__c = tonnageRecord[0].Id,
                Qty_for_the_day__c = 100,
                Date__c = Date.today().addDays(i)
            );
            Insert trRecord;
        }
        
        for (Integer i = 0; i < 2; i++) {
            Tonnage_Details_Reading__c trRecord = new Tonnage_Details_Reading__c(
                Tonnage_Details_Record__c = tonnageRecord[1].Id,
                Qty_for_the_day__c = 100,
                Date__c = Date.today().addDays(i)
            );
            Insert trRecord;
        }
        
        for (Integer i = 0; i < 2; i++) {
            Tonnage_Details_Reading__c trRecord = new Tonnage_Details_Reading__c(
                Tonnage_Details_Record__c = tonnageRecord[2].Id,
                Qty_for_the_day__c = 100,
                Date__c = Date.today().addDays(i)
            );
            Insert trRecord;
        }
    }

    @isTest
    static void testGetTonnageDetails() {
        Plant_AMC_OMC__c amcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        String startDate = String.valueOf(Date.today().addDays(-1));
        String endDate = String.valueOf(Date.today().addDays(1));

        Id contentVersionId = AM_TonnageReadingDownloadController.getTonnageDetails(amcRecord.Id, startDate, endDate);

        ContentVersion contentVersion = [SELECT Id, Title, PathOnClient FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        System.assertNotEquals(null, contentVersion, 'ContentVersion record should be created.');
        
        String expectedTitle = Date.valueOf(startDate).format() + ' - ' + Date.valueOf(endDate).format() + ' - Tonnage Details Report';
        String expectedPath = Date.valueOf(startDate).format() + ' - ' + Date.valueOf(endDate).format() + ' - TonnageDetails.csv';

        Assert.areEqual(expectedTitle, contentVersion.Title, 'Title should match the expected format');
        Assert.areEqual(expectedPath, contentVersion.PathOnClient, 'Path should match the expected format');
    }
    
    @isTest
    static void testGetTonnageDetails_ForEmptyDates() {
        Plant_AMC_OMC__c amcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        String startDate = null;
        String endDate = null;

        Id contentVersionId = AM_TonnageReadingDownloadController.getTonnageDetails(amcRecord.Id, startDate, endDate);

        ContentVersion contentVersion = [SELECT Id, Title, PathOnClient FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        System.assertNotEquals(null, contentVersion, 'ContentVersion record should be created.');
        
        String expectedTitle = 'Tonnage Details Report';
        String expectedPath = 'TonnageDetails.csv';

        Assert.areEqual(expectedTitle, contentVersion.Title, 'Title should match the expected format');
        Assert.areEqual(expectedPath, contentVersion.PathOnClient, 'Path should match the expected format');
    }

    @isTest
    static void testNoDataFound() {
        Plant_AMC_OMC__c amcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        String startDate = String.valueOf(Date.today().addDays(-10)); // dates out of range
        String endDate = String.valueOf(Date.today().addDays(-9));

        try {
            AM_TonnageReadingDownloadController.getTonnageDetails(amcRecord.Id, startDate, endDate);
            System.assert(false, 'Expected an AuraHandledException to be thrown');
        } catch (AuraHandledException ex) {
            System.assertEquals('Script-thrown exception', ex.getMessage(), 'Expected exception message to match');
        }
    }
}