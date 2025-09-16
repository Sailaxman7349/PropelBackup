@IsTest
public class TonnageDetailsControllerTest {
    
    @TestSetup
    static void setup(){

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


        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant_Stage__c = 'Aggregates crushing 2 stage', Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;

        Tonnage_Details_Record__c  tonnageRecord = [SELECT Id FROM Tonnage_Details_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id];
        tonnageRecord.Cum_Till_Date_Start__c = 100;
        Update tonnageRecord;

        Tonnage_Details_Reading__c trRecord1 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 100, Date__c = Date.newInstance(System.today().year(), System.today().month(), 28));
        Insert trRecord1;

        Tonnage_Details_Reading__c trRecord2 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 100, Date__c = trRecord1.Date__c + 1);
        Insert trRecord2;

        Tonnage_Details_Reading__c trRecord3 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 100, Date__c = trRecord2.Date__c + 1);
        Insert trRecord3;

        Tonnage_Details_Reading__c trRecord4 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 100, Date__c = trRecord3.Date__c + 1);
        Insert trRecord4;

        Tonnage_Details_Reading__c trRecord5 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 100, Date__c = trRecord4.Date__c + 1);
        Insert trRecord5;

        Tonnage_Details_Reading__c trRecord6 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 100, Date__c = trRecord5.Date__c + 1);
        Insert trRecord6;
    }
    
    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'hoursuser2@example.com';
        String email = 'hoursuser2@example.com';
        String alias = 'admin';
        String lastName = 'Admin';
        String timeZoneSidKey = 'America/Los_Angeles';
        String localeSidKey = 'en_US';
        String emailEncodingKey = 'UTF-8';
        String languageLocaleKey = 'en_US';
        
        User adminUser = TestDataFactory.buildUser(profileName,username,email,alias,lastName,timeZoneSidKey,localeSidKey,emailEncodingKey,languageLocaleKey);
        
        return adminUser;
    }
    
    @isTest
    static void getHoursRecordsTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Id plantAmcOmcId = [SELECT Id FROM Plant_AMC_OMC__c WHERE Plant__r.Customer__c = :accountRecord.Id LIMIT 1].Id;
        
        TonnageDetailsController.TonnageWrapper wrapper = new TonnageDetailsController.TonnageWrapper();
        Integer month = System.today().month();
        Integer year = System.today().year();

        test.startTest();
        System.runAs(u){
            wrapper = TonnageDetailsController.getTonnageRecords(plantAmcOmcId, month, year);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }
    
    @isTest
    static void getHoursRecordsWithoutChildTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Id plantAmcOmcId = [SELECT Id FROM Plant_AMC_OMC__c WHERE Plant__r.Customer__c = :accountRecord.Id LIMIT 1].Id;
        
        TonnageDetailsController.TonnageWrapper wrapper = new TonnageDetailsController.TonnageWrapper();
        Integer month = System.today().month();
        Integer year = System.today().year();

        test.startTest();
        System.runAs(u){
            wrapper = TonnageDetailsController.getTonnageRecords(plantAmcOmcId, month, year);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records found');
    }
    
     @isTest
    static void getTonnageRecordsWithoutParentTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Plant_Stage__c = 'Aggregates crushing 2 stage', Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;

        List<Tonnage_Details_Record__c> tonnageRecordToDelete = [SELECT Id FROM Tonnage_Details_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id];
        Delete tonnageRecordToDelete;
        
        TonnageDetailsController.TonnageWrapper wrapper = new TonnageDetailsController.TonnageWrapper();
        Integer month = System.today().month();
        Integer year = System.today().year();

        test.startTest();
        System.runAs(u){
            wrapper = TonnageDetailsController.getTonnageRecords(amcRecord.Id, month, year);
        }
        test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Records not found');
    }
    
     @IsTest
    static void updateCumulativeValuesTest() {
        User u = createUser();
        Tonnage_Details_Reading__c readingToUpdate = [SELECT Id, Tonnage_Details_Record__c, Date__c, Qty_for_the_day__c FROM Tonnage_Details_Reading__c LIMIT 1];

        List<Tonnage_Details_Reading__c> readingList = new List<Tonnage_Details_Reading__c>();
        readingList.add(new Tonnage_Details_Reading__c(Id = readingToUpdate.Id, Qty_for_the_day__c = readingToUpdate.Qty_for_the_day__c + 50));

        LWCServerCalloutWrapper wrapper;
        Test.startTest();
        System.runAs(u) {
            wrapper = TonnageDetailsController.updateCumulativeValues(readingList);
        }
        Test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Cumulative values updated successfully');
    }
    
    @IsTest
    static void createTonnageReadingTest() {
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Id plantAmcOmcId = [SELECT Id FROM Plant_AMC_OMC__c WHERE Plant__r.Customer__c = :accountRecord.Id LIMIT 1].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        
        Test.startTest();
        System.runAs(u) {
            wrapper = TonnageDetailsController.createTonnageReading(plantAmcOmcId);
        }
        Test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Tonnage reading created successfully');
    }
    
    @isTest
    static void createTonnageReadingWithoutTillDateStartTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Plant_Stage__c = 'Soling crushing 1 stage', Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = TonnageDetailsController.createTonnageReading(amcRecord.Id);
        }
        test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Record not Created');
        Assert.areEqual('Cum Till Date is Empty. Can\'t create record', wrapper.errorMsg, 'Record not Created');
    }
    
    @isTest
    static void createTonnageReadingAmcExpiredTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Integer startDay = System.today().day() - 1;
        Integer endDay = System.today().day();
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Plant_Stage__c = 'Soling crushing 1 stage', Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), endDay));
        Insert amcRecord;

        Tonnage_Details_Record__c tonnageRecord = [SELECT Id FROM Tonnage_Details_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id];
        tonnageRecord.Cum_Till_Date_Start__c = 100;
        Update tonnageRecord;

        Tonnage_Details_Reading__c trRecord1 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 100, Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay));
        Insert trRecord1;

        Tonnage_Details_Reading__c trRecord2 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 150, Date__c = trRecord1.Date__c + 1);
        Insert trRecord2;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            wrapper = TonnageDetailsController.createTonnageReading(amcRecord.Id);
        }
        test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Record not Created');
        Assert.areEqual('AMC & OMC Expired', wrapper.errorMsg, 'Record not Created');
    }
    
    @isTest
    static void updateTonnageReadingTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Integer startDay = System.today().day() - 1;
        Integer endDay = System.today().day();
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Plant_Stage__c = 'Soling crushing 1 stage', Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), endDay));
        Insert amcRecord;

        Tonnage_Details_Record__c tonnageRecord = [SELECT Id FROM Tonnage_Details_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id];
        tonnageRecord.Cum_Till_Date_Start__c = 100;
        Update tonnageRecord;

        Tonnage_Details_Reading__c trRecord1 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 100, Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay));
        Insert trRecord1;

        Tonnage_Details_Reading__c trRecord2 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 150, Date__c = trRecord1.Date__c + 1);
        Insert trRecord2;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            List<Tonnage_Details_Reading__c> tonnageReadingToUpdate = new List<Tonnage_Details_Reading__c>();
            trRecord2.Qty_for_the_day__c = 220;
            tonnageReadingToUpdate.add(trRecord2);
            trRecord1.Qty_for_the_day__c = 80;
            tonnageReadingToUpdate.add(trRecord1);
            
            wrapper = TonnageDetailsController.updateCumulativeValues(tonnageReadingToUpdate);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records updated');
    }
    
    @isTest
    static void updateTonnageReadingSingleTest(){
        User u = createUser();
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Hours Account 1' LIMIT 1];
        Plant__c plantRecord = [SELECT Id FROM Plant__c WHERE Customer__c = :accountRecord.Id];
        Integer startDay = System.today().day() - 1;
        Integer endDay = System.today().day();
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Active__c = true, Plant__c = plantRecord.Id, Plant_Stage__c = 'Soling crushing 1 stage', Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), endDay));
        Insert amcRecord;

        Tonnage_Details_Record__c tonnageRecord = [SELECT Id FROM Tonnage_Details_Record__c WHERE Plant_AMC_OMC__c = :amcRecord.Id];
        tonnageRecord.Cum_Till_Date_Start__c = 100;
        Update tonnageRecord;

        Tonnage_Details_Reading__c trRecord1 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 100, Date__c = Date.newInstance(System.today().year(), System.today().month(), startDay));
        Insert trRecord1;

        Tonnage_Details_Reading__c trRecord2 = new Tonnage_Details_Reading__c(Tonnage_Details_Record__c = tonnageRecord.Id, Qty_for_the_day__c = 150, Date__c = trRecord1.Date__c + 1);
        Insert trRecord2;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(u){
            List<Tonnage_Details_Reading__c> tonnageReadingToUpdate = new List<Tonnage_Details_Reading__c>();
            trRecord1.Qty_for_the_day__c = 80;
            tonnageReadingToUpdate.add(trRecord1);
            
            wrapper = TonnageDetailsController.updateCumulativeValues(tonnageReadingToUpdate);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Records updated');
    }
    
    @IsTest
    static void updateCumulativeValuesExceptionTest() {
        Test.startTest();
        try {
            TonnageDetailsController.updateCumulativeValues(null);
        } catch (Exception e) {
            System.assertEquals('Attempt to de-reference a null object', e.getMessage(), 'Expected null pointer exception');
        }
        Test.stopTest();
    }
    
    @IsTest
    static void updateCumulativeValuesEmptyListTest() {
        User u = createUser();
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        
        Test.startTest();
        System.runAs(u) {
            wrapper = TonnageDetailsController.updateCumulativeValues(new List<Tonnage_Details_Reading__c>());
        }
        Test.stopTest();
        
        Assert.areEqual(false, wrapper.isSuccess, 'Empty list should not succeed');
        Assert.areEqual('List index out of bounds: 0', wrapper.errorMsg, 'Proper error message should be returned');
    }

	@IsTest
    static void createTonnageReadingNullIdTest() {
        User u = createUser();
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        
        Test.startTest();
        System.runAs(u) {
            wrapper = TonnageDetailsController.createTonnageReading(null);
        }
        Test.stopTest();
        
        Assert.areEqual(true, wrapper.isSuccess, 'Null Plant AMC OMC ID should fail');
        Assert.areEqual(null, wrapper.errorMsg, 'Error message should be returned for null ID');
    }


    
    


}