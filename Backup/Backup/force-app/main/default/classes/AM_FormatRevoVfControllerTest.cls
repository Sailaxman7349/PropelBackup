@isTest
public class AM_FormatRevoVfControllerTest {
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
        
        Plant__c plantRecord = new Plant__c(Customer__c = accountRecord.Id, Name = 'FormatRevo Test Plant');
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
    static void testAMFormatRevoVfController() {
        User u = createUser();
        Test.startTest();
        PageReference pageRef = Page.AM_FormatRevoPdfPage;
        Test.setCurrentPage(pageRef);

        pageRef.getParameters().put('amcOmcId', [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1].Id);
        pageRef.getParameters().put('startDate', String.valueOf(Date.today().addDays(-10)));
        pageRef.getParameters().put('endDate', String.valueOf(Date.today()));

        AM_FormatRevoVfController controller = new AM_FormatRevoVfController();

        Assert.areEqual(true, controller.dprPagesWrapperList != null, 'Data should be initialized');
        Assert.areEqual(true, controller.dprPagesWrapperList.size() > 0, 'Wrapper list should contain data');
        Assert.areEqual(true, controller.dprPagesWrapperList[0].tonnageWrapper.size() > 0, 'Tonnage wrapper list should have data');
		
        System.runAs(u){
        AM_FormatRevoPagesWrapper lastPage = controller.dprPagesWrapperList[controller.dprPagesWrapperList.size() - 1];
        Assert.areEqual(true, lastPage.lastPage, 'The lastPage flag should be set for the final wrapper');
        }

        Test.stopTest();
    }
    
    @isTest
    static void testGenerateAndSavePdf() {
       	User u = createUser();
       
        List<Plant_AMC_OMC__c> amcOmcRecord = [SELECT Id FROM Plant_AMC_OMC__c WHERE Plant__r.Name = 'FormatRevo Test Plant'];
        
        Id amcOmcId = amcOmcRecord[0].Id;
        system.debug('amcOmcId '+ amcOmcId);
    
        String startDate = String.valueOf(Date.today().addDays(-10));
        String endDate = String.valueOf(Date.today());
        
        Id contentVersionId;
        
    	Test.startTest();
        System.runAs(u) {
            contentVersionId = AM_FormatRevoDownloadController.generateAndSavePdf(amcOmcId, startDate, endDate);
        }
        Test.stopTest();
    
        ContentVersion contentVersion = [SELECT Id, Title, PathOnClient, ContentDocumentId 
                                         FROM ContentVersion 
                                         WHERE Id = :contentVersionId];
        
        Assert.areEqual(false, contentVersion == null, 'ContentVersion should be created');
        Assert.areEqual(true, contentVersion.Title.contains('FormatRevo'), 'ContentVersion title should contain "FormatRevo"');

        ContentDocumentLink contentDocumentLink = [SELECT LinkedEntityId, ContentDocumentId  
                                                   FROM ContentDocumentLink 
                                                   WHERE ContentDocumentId = :contentVersion.ContentDocumentId 
                                                   LIMIT 1];

        Assert.areEqual(false, contentDocumentLink.LinkedEntityId == null, 'ContentDocumentLink should be linked to the correct AMC/OMC record');
        
        
    }
    
   	@isTest
    static void testGenerateAndSavePdf_NullAmcOmcId() {
        User u = createUser();
        Test.startTest();
        System.runAs(u){
        String startDate = Date.today().format();
        String endDate = Date.today().addDays(7).format();
        
        Id result = AM_FormatRevoDownloadController.generateAndSavePdf(null, startDate, endDate);
        Assert.areEqual(null, result, 'Expected result to be null when amcOmcId is null');
        }
        Test.stopTest();
    }
    
   
    @isTest
    static void testProcessTonnageData() {
        User u = createUser();
        AM_FormatRevoPagesWrapper.TonnageDetailsWrapper stage1TonnageData = new AM_FormatRevoPagesWrapper.TonnageDetailsWrapper();
        stage1TonnageData.description = 'Test Description 1 stage';
        stage1TonnageData.qtyForTheDay = 100;
        stage1TonnageData.cumForTheMonth = 200;
        stage1TonnageData.cumTillDate = 300;
    
        AM_FormatRevoPagesWrapper.TonnageDetailsWrapper stage2TonnageData = new AM_FormatRevoPagesWrapper.TonnageDetailsWrapper();
        stage2TonnageData.description = 'Test Description 2 stage';
        stage2TonnageData.qtyForTheDay = 150;
        stage2TonnageData.cumForTheMonth = 250;
        stage2TonnageData.cumTillDate = 400;
    
        AM_FormatRevoPagesWrapper.TonnageDetailsWrapper stage3TonnageData = new AM_FormatRevoPagesWrapper.TonnageDetailsWrapper();
        stage3TonnageData.description = 'Test Description 3 stage';
        stage3TonnageData.qtyForTheDay = 200;
        stage3TonnageData.cumForTheMonth = 300;
        stage3TonnageData.cumTillDate = 500;
    
        List<AM_FormatRevoPagesWrapper.TonnageDetailsWrapper> tonnageList = new List<AM_FormatRevoPagesWrapper.TonnageDetailsWrapper>();
        tonnageList.add(stage1TonnageData);
        tonnageList.add(stage2TonnageData);
        tonnageList.add(stage3TonnageData);
    
        Plant_AMC_OMC__c testAmcOmc = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];
        List<AM_FormatRevoPagesWrapper.TonnageDetailsWrapper> result = new List<AM_FormatRevoPagesWrapper.TonnageDetailsWrapper>();
    
        Test.startTest();
        System.runAs(u){

            result = AM_FormatRevoVfController.processTonnageData(tonnageList, testAmcOmc.Id, Date.today());
        }
        Test.stopTest();
    
        Assert.areEqual(true, result.size() > 0, 'The result should contain data for the 3-stage processing.');
        
        Assert.areEqual('Test Description 1 stage', result.get(0).description, 'Stage 1 description should match.');
        Assert.areEqual('Test Description 2 stage', result.get(1).description, 'Stage 2 description should match.');
        Assert.areEqual('Test Description 3 stage', result.get(2).description, 'Stage 3 description should match.');
    
        Assert.areEqual(100, result.get(0).qtyForTheDay, 'Stage 1 qtyForTheDay should be 100.');
        Assert.areEqual(150, result.get(1).qtyForTheDay, 'Stage 2 qtyForTheDay should be 150.');
        Assert.areEqual(200, result.get(2).qtyForTheDay, 'Stage 3 qtyForTheDay should be 200.');
        
        Assert.areEqual(200, result.get(0).cumForTheMonth, 'Stage 1 cumForTheMonth should be 200.');
        Assert.areEqual(250, result.get(1).cumForTheMonth, 'Stage 2 cumForTheMonth should be 250.');
        Assert.areEqual(300, result.get(2).cumForTheMonth, 'Stage 3 cumForTheMonth should be 300.');
    
        Assert.areEqual(300, result.get(0).cumTillDate, 'Stage 1 cumTillDate should be 300.');
        Assert.areEqual(400, result.get(1).cumTillDate, 'Stage 2 cumTillDate should be 400.');
        Assert.areEqual(500, result.get(2).cumTillDate, 'Stage 3 cumTillDate should be 500.');
    }
    
	@isTest
    static void testGenerateAndSavePdf_EmptyDateRange() {
        User u = createUser();
        Test.startTest();

        Id amcOmcId = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1].Id;
        
        String startDate = null;
        String endDate = null;
        
        Id contentVersionId;
        
        System.runAs(u) {
            contentVersionId = AM_FormatRevoDownloadController.generateAndSavePdf(amcOmcId, startDate, endDate);
        }

        Assert.areEqual(false, contentVersionId == null, 'Expected ContentVersion to be created for an empty date range');
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetEffectiveProductionRate_ValidData() {
        Test.startTest();
        
        Plant_AMC_OMC__c amcRecord = [SELECT Id FROM Plant_AMC_OMC__c LIMIT 1];

        Hours_Reading__c result = AM_FormatRevoVfController.getEffectiveProductionRate(amcRecord.Id, Date.today());
        Assert.isNotNull(result, 'Effective production rate should be returned for valid data.');
        Assert.isTrue(result.Hours__c > 0, 'Hours should be greater than 0.');
        Assert.isTrue(result.Cumulative_for_the_month__c > 0, 'Cumulative for the month should be greater than 0.');
        
        Test.stopTest();
    }
    
   @isTest
    static void testGetEffectiveProductionRate_NoData() {
        Test.startTest();
        
        Plant_AMC_OMC__c emptyAmcRecord = new Plant_AMC_OMC__c(Asset__c = null, Active__c = true);
        insert emptyAmcRecord;
        
        Hours_Reading__c result = AM_FormatRevoVfController.getEffectiveProductionRate(emptyAmcRecord.Id, Date.today());

        Assert.isNull(result, 'No effective production rate should be returned when no data exists.');
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetMonthName_ValidMonths() {
        Test.startTest();
        String jan = AM_FormatRevoVfController.getMonthName(1);
        String dec = AM_FormatRevoVfController.getMonthName(12);
        
        Assert.areEqual('January', jan, 'The method should return "January" for input 1.');
        Assert.areEqual('December', dec, 'The method should return "December" for input 12.');

        Assert.areEqual('February', AM_FormatRevoVfController.getMonthName(2), 'The method should return "February" for input 2.');
        Assert.areEqual('March', AM_FormatRevoVfController.getMonthName(3), 'The method should return "March" for input 3.');
        Assert.areEqual('April', AM_FormatRevoVfController.getMonthName(4), 'The method should return "April" for input 4.');
        Assert.areEqual('May', AM_FormatRevoVfController.getMonthName(5), 'The method should return "May" for input 5.');
        Assert.areEqual('June', AM_FormatRevoVfController.getMonthName(6), 'The method should return "June" for input 6.');
        Assert.areEqual('July', AM_FormatRevoVfController.getMonthName(7), 'The method should return "July" for input 7.');
        Assert.areEqual('August', AM_FormatRevoVfController.getMonthName(8), 'The method should return "August" for input 8.');
        Assert.areEqual('September', AM_FormatRevoVfController.getMonthName(9), 'The method should return "September" for input 9.');
        Assert.areEqual('October', AM_FormatRevoVfController.getMonthName(10), 'The method should return "October" for input 10.');
        Assert.areEqual ('November', AM_FormatRevoVfController.getMonthName(11), 'The method should return "November" for input 11.');
        
        Test.stopTest();
    }
    
	@isTest
    static void testGetEffectiveProductionRate_CatchBlock() {

        Plant_AMC_OMC__c amcOmcRecord = new Plant_AMC_OMC__c(
            Active__c = true
        );
        insert amcOmcRecord;

        Date invalidDate = Date.today().addDays(1000);
        
        Test.startTest();

        try {
            AM_FormatRevoVfController.getEffectiveProductionRate(amcOmcRecord.Id, invalidDate);
        } catch (Exception e) {
            System.debug('Expected exception caught: ' + e.getMessage());
        }

        Test.stopTest();

    }
    
}