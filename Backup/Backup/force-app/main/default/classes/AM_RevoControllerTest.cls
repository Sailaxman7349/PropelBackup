@isTest
public class AM_RevoControllerTest {
    
    @testSetup
    static void setupData() {
        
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
        
        Asset assetRecord = new Asset(AccountId = accountRecord.Id, Name = 'Asset 1', Machine_Type__c ='AIR CLASSIFIER', Machine_Model__c = 'AVAC100', Plant__c = plantRecord.Id);
        insert assetRecord;
        
        Plant_AMC_OMC__c amcRecord = new Plant_AMC_OMC__c(Asset__c = assetRecord.Id, Active__c = true, Plant_Stage__c = 'Aggregates crushing 2 stage', Plant__c = plantRecord.Id, Start_Date__c = Date.newInstance(System.today().year(), System.today().month(), 28), End_Date__c = Date.newInstance(System.today().year(), System.today().month(), System.today().day()).addDays(90));
        Insert amcRecord;
        
        Tonnage_Details_Record__c tonnageDetailsRecord = [SELECT Id, Name FROM Tonnage_Details_Record__c WHERE Name = 'Aggregates crushing 2 stage' AND Plant_AMC_OMC__c =:amcRecord.Id LIMIT 1];
        
        tonnageDetailsRecord.Cum_Till_Date_Start__c = 1000;
        update tonnageDetailsRecord;
        
        Tonnage_Details_Reading__c tonnageReading = new Tonnage_Details_Reading__c(
            Tonnage_Details_Record__c = tonnageDetailsRecord.Id,
            Date__c = Date.today(),
            Qty_for_the_day__c = 100,
            Cum_for_the_month_Initital__c = 500,
            Cum_Till_Date_Initial__c = 1000,
            Remarks__c = 'Initial Tonnage Reading'
        );
        insert tonnageReading;
        
        Hours_Record__c hoursRecord = [SELECT Id, Asset__c, Plant_AMC_OMC__c FROM Hours_Record__c WHERE Asset__c = :assetRecord.Id AND Plant_AMC_OMC__c =:amcRecord.Id LIMIT 1];
        
        hoursRecord.Cum_Till_Date_start__c = 2000;
        update hoursRecord;
        
        Hours_Reading__c hoursReading = new Hours_Reading__c(
            Hours_Record__c = hoursRecord.Id,
            Date__c = Date.today(),
            Start__c = 140,
            Stop__c = 143,
            Cumulative_for_the_month_Initial__c = 100,
            Cumulative_Till_Date_Initial__c = 500,
            Remarks__c = 'Initial Hours Reading'
        );
        insert hoursReading;
        
        List<Asset_AMCOMC_Remarks__c> remarksList  = New List<Asset_AMCOMC_Remarks__c>();
        
        Asset_AMCOMC_Remarks__c assetRemarks1 = new Asset_AMCOMC_Remarks__c(
            Asset__c = assetRecord.Id,
            Date__c = Date.today(),
            Remarks__c = 'Asset Record Remark',
            Plant_AMC_OMC__c = amcRecord.Id
        );
        remarksList.add(assetRemarks1);
        
        Asset_AMCOMC_Remarks__c assetRemarks2 = new Asset_AMCOMC_Remarks__c(
            Major_Maintenance_Picklist__c = 'Conveyors',
            Date__c = Date.today(),
            Remarks__c = 'Conveyors Remark',
            Plant_AMC_OMC__c = amcRecord.Id
        );
        remarksList.add(assetRemarks2);
        
        Asset_AMCOMC_Remarks__c assetRemarks3 = new Asset_AMCOMC_Remarks__c(
            Major_Maintenance_Picklist__c = 'Constraints/Remarks',
            Date__c = Date.today(),
            Remarks__c = 'Constraints/Remarks Remark',
            Plant_AMC_OMC__c = amcRecord.Id
        );
        remarksList.add(assetRemarks3);
        
        Asset_AMCOMC_Remarks__c assetRemarks4 = new Asset_AMCOMC_Remarks__c(
            Major_Maintenance_Picklist__c = 'Breakdown(if any)',
            Date__c = Date.today(),
            Remarks__c = 'Breakdown Remark',
            Plant_AMC_OMC__c = amcRecord.Id
        );
        remarksList.add(assetRemarks4);
        
        insert remarksList;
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
    public static void testGetTonnageDetails() {
        User u = createUser();
        Plant_AMC_OMC__c amcOmcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        Date selectedDate = Date.today();
        List<AM_RevoController.TonnageDetailsWrapper> tonnageDetails = new List<AM_RevoController.TonnageDetailsWrapper>();
        
        Test.startTest();
        System.runAs(u){
            tonnageDetails = AM_RevoController.getTonnageDetails(amcOmcRecord.Id, selectedDate);
        }
        Test.stopTest();

        Assert.areEqual(1, tonnageDetails.size(), 'Should return 1 tonnage detail record');
        AM_RevoController.TonnageDetailsWrapper record = tonnageDetails[0];
        Assert.areEqual(100, record.qtyForTheDay, 'Qty for the day should match');

    }
    
    @isTest
    public static void testGetEffectiveProductionRate() {
        User u = createUser();
        Plant_AMC_OMC__c amcOmcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        Date selectedDate = Date.today();
        Hours_Reading__c effectiveRate = new Hours_Reading__c();
        
        Test.startTest();
        System.runAs(u){
        	effectiveRate = AM_RevoController.getEffectiveProductionRate(amcOmcRecord.Id, selectedDate);
        }
        Test.stopTest();
        
        Assert.areEqual(true, effectiveRate != null, 'Should return a valid Hours_Reading__c record');
        Assert.areEqual(3, effectiveRate.Hours__c, 'Hours should match');
    }
    
    @isTest
    public static void testGetNoEffectiveProductionRate() {
        User u = createUser();
        Plant_AMC_OMC__c amcOmcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        Date selectedDate = Date.today().addDays(1);
        Hours_Reading__c effectiveRate = new Hours_Reading__c();
        
        Test.startTest();
        System.runAs(u){
        	effectiveRate = AM_RevoController.getEffectiveProductionRate(amcOmcRecord.Id, selectedDate);
        }
        Test.stopTest();
        Assert.areEqual(true, effectiveRate == null, 'Should return a valid Hours_Reading__c record');
    }
    
    @isTest
    static void testUpdateTonnageDetails() {
        User u = createUser();
        Tonnage_Details_Reading__c tonnageRecord = [SELECT Id FROM Tonnage_Details_Reading__c LIMIT 1];

        List<Map<String, Object>> updatedRows = new List<Map<String, Object>>();
        Map<String, Object> updatedRow = new Map<String, Object>();
        updatedRow.put('id', tonnageRecord.Id);
        updatedRow.put('remarks', 'Updated Remarks');
        updatedRows.add(updatedRow);
        
        System.runAs(u){
            AM_RevoController.updateTonnageDetails(updatedRows);
        }
        
        Tonnage_Details_Reading__c updatedRecord = [SELECT Remarks__c FROM Tonnage_Details_Reading__c WHERE Id = :tonnageRecord.Id];
        Assert.areEqual('Updated Remarks', updatedRecord.Remarks__c, 'The remarks should be updated.');
    }
    
    @isTest
    public static void testGetHoursReadings() {
        User u = createUser();
        Plant_AMC_OMC__c amcOmcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        Date selectedDate = Date.today();
        List<AM_RevoController.HoursReadingsWrapper> hoursReadings = new List<AM_RevoController.HoursReadingsWrapper>();
        
        Test.startTest();
        System.runAs(u){
        	hoursReadings = AM_RevoController.getHoursReadings(amcOmcRecord.Id, selectedDate);
        }
        Test.stopTest();

        // Assertions
        Assert.areEqual(1, hoursReadings.size(), 'Should return 1 hours reading record');
        AM_RevoController.HoursReadingsWrapper record = hoursReadings[0];
        Assert.areEqual(3, record.hmrForTheDay, 'HMR for the day should match');
        Assert.areEqual('AVAC100', record.asset, 'Asset model should match');
    }
    
    @isTest
    static void testGetAmcOmcRemarks() {
        User u = createUser();
        Date selectedDate = Date.today();
        Plant_AMC_OMC__c amcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        Hours_Reading__c hoursReading = [SELECT Id, Date__c FROM Hours_Reading__c WHERE Date__c = :selectedDate LIMIT 1];
        system.debug('hoursReading '+ hoursReading);

        List<AM_RevoController.RemarksWrapper> result = new List<AM_RevoController.RemarksWrapper>();
		
        System.runAs(u){
        	result = AM_RevoController.getAmcOmcRemarks(amcRecord.Id, hoursReading.Date__c);
        }

        Assert.areEqual(false, result.isEmpty(), 'There should be remarks records.');
        Assert.areEqual(2, result.size());
    }
    
    @isTest
    static void testGetOtherAmcOmcRemarks() {
        User u = createUser();
        Date selectedDate = Date.today();
        Plant_AMC_OMC__c amcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        Hours_Reading__c hoursReading = [SELECT Id, Date__c FROM Hours_Reading__c WHERE Date__c = :selectedDate LIMIT 1];
        system.debug('hoursReading '+ hoursReading);

        List<AM_RevoController.RemarksWrapper> result = new List<AM_RevoController.RemarksWrapper>();
		
        System.runAs(u){
        	result = AM_RevoController.getOtherRemarks(amcRecord.Id, hoursReading.Date__c);
        }

        Assert.areEqual(false, result.isEmpty(), 'There should be remarks records.');
        Assert.areEqual(2, result.size() );
    }
    
    @isTest
    static void testUpdateHoursRemarks() {
        User u = createUser();
        Hours_Reading__c hoursRemarksRecord = [SELECT Id, Remarks__c FROM Hours_Reading__c LIMIT 1];
        hoursRemarksRecord.Remarks__c = 'Updated Remarks';
        
        List<Hours_Reading__c> remarksList = new List<Hours_Reading__c>{hoursRemarksRecord};
            
        System.runAs(u){
        	AM_RevoController.updateHoursRemarks(remarksList);
        }
        
        Hours_Reading__c updatedRecord = [SELECT Remarks__c FROM Hours_Reading__c WHERE Id = :hoursRemarksRecord.Id];
        Assert.areEqual('Updated Remarks', updatedRecord.Remarks__c, 'The remarks should be updated.');
    }
    
    @isTest
    static void testUpdateRemarks() {
        User u = createUser();
        Asset_AMCOMC_Remarks__c remarksRecord = [SELECT Id, Remarks__c FROM Asset_AMCOMC_Remarks__c LIMIT 1];
        remarksRecord.Remarks__c = 'Updated Remarks';
        
        List<Asset_AMCOMC_Remarks__c> remarksList = new List<Asset_AMCOMC_Remarks__c>{remarksRecord};
            
        System.runAs(u){
        	AM_RevoController.updateRemarks(remarksList);
        }
        
        Asset_AMCOMC_Remarks__c updatedRecord = [SELECT Remarks__c FROM Asset_AMCOMC_Remarks__c WHERE Id = :remarksRecord.Id];
        Assert.areEqual('Updated Remarks', updatedRecord.Remarks__c, 'The remarks should be updated.');
    }
    
    @isTest
    static void testGetTonnageDetails_NullAmcOmcId() {
        User u = createUser();
        Test.startTest();
        
        try {
            System.runAs(u){
            List<AM_RevoController.TonnageDetailsWrapper> result = AM_RevoController.getTonnageDetails(null, Date.today());
            Assert.areEqual(0, result.size(), 'The result should be empty when amcOmcId is null.');
            }
        } catch (Exception e) {
            Assert.areEqual(false, 'Exception should not be thrown when amcOmcId is null.');
        }
        Test.stopTest();
    }
}