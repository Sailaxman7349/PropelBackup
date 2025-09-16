@isTest
public class DARCreationControllerTest {
    @TestSetup
    static void setup(){
        createUsersForTest();
        
        Account accountRecord = TestDataFactory.buildAccount('Test Account 234');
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
        
        Contact contact1 = TestDataFactory.buildContact('test1','contactnew','test1contactnew@gmail.com',accountRecord.Id);
        insert contact1;
        
        Opportunity opp1 = TestDataFactory.buildOpportunity('opp1',Date.newInstance(2024, 12, 31),accountRecord.Id,'Negotiation');
        opp1.Dealer_Involved_Yes_No__c = 'No';
        opp1.Product_Group__c = 'Mobile';
        insert opp1;	
        
        User testUser = new User(
            Username = 'TestUser10@123email.com',
            Email = 'TestUser10@123email.com',
            LastName = 'tu',
            Alias = 'TstUsr10',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Sales Manager' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            Department__c = 'Sales',
            IsActive = true 
        );
        insert testUser;
        
        Territory_user_mapping__c mapping1 = new Territory_user_mapping__c();
        mapping1.Country__c = 'India';
        mapping1.State__c = 'Tamil Nadu';
        mapping1.District__c = 'Coimbatore';
        mapping1.Region__c = 'South';
        mapping1.Sales_Manager__c = testUser.Id;
        insert mapping1; 
    }
    
    @future
    private static void createUsersForTest(){
        User User1 = createUser('TestUser10@123email.com');
        Insert User1;
        
        User User2 = createUser('TestUser20@123email.com');
        Insert User2;
        
        User User3 = createUser('TestUser30@123email.com');
        Insert User3;
    }
    
    private static User createUser(String emailId){
        String profileName = 'System Administrator';
        String username = emailId + '.test';
        String email = emailId;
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
    static void testGetRelatedData() {
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account 234' LIMIT 1];
        test.startTest();
        DARCreationController.accountRelatedWrapper result = DARCreationController.getRelatedData(accountRecord.Id);
        test.stopTest();
        Assert.areEqual(result.contacts.size(), 1, 'There should be 1 contact linked to the account.');
        Assert.areEqual(result.opportunities.size(), 1, 'There should be 1 opportunity linked to the account.');
    }
    
    @isTest
    static void testgetOpportunityRecord() {
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account 234' LIMIT 1];
        Opportunity opportunityRecord = [SELECT Id,Name, AccountId FROM Opportunity WHERE Name = 'opp1' LIMIT 1];
        test.startTest();
        Opportunity result = DARCreationController.getOpportunityRecord(opportunityRecord.Id);
        test.stopTest();
        Assert.areEqual(result.Id , opportunityRecord.Id);
        Assert.areEqual(result.AccountId , accountRecord.Id);
    }
	
	@isTest
    static void testGetContactRecord() {
        Contact contact = [SELECT Id FROM Contact LIMIT 1];
        
        Test.startTest();
        Contact result = DARCreationController.getContactRecord(contact.Id);
        Test.stopTest();
        
        Assert.areEqual(result.Id, contact.Id, 'The returned contact ID should match.');
    }

    @isTest
    static void testgetLoggedInUserState(){
        User User1 = [SELECT Id FROM User WHERE Email = 'TestUser10@123email.com' LIMIT 1];
        System.runAs(User1){
            
            test.startTest();
            DARCreationController.stateCountryWrapper result = DARCreationController.getLoggedInUserState();
            test.stopTest();
            
            Assert.areEqual(result.userState, 'Tamil Nadu', 'The state should be Tamil Nadu');
            Assert.areEqual(result.userCountry, 'India', 'The country should be India');
        }
    }  
    
    @isTest
    static void testGetAllUsers() {
        Test.startTest();
        List<User> result = DARCreationController.getAllUsers();
        Test.stopTest();
        
        Assert.areEqual(String.valueOf(result.size() > 0), 'true', 'There should be at least one user in the result');
    }
    
    
    @isTest
    static void testDarRecordDML_Insert() {
        User User1 = [SELECT Id FROM User WHERE Email = 'TestUser10@123email.com' LIMIT 1];
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account 234' LIMIT 1];
        AM_Travel__c travelRecord = new AM_Travel__c();
        System.runAs(User1){
            travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = User1.Id;
        }
        
        Test.startTest();
        LWCServerCalloutWrapper result = DARCreationController.darRecordDML(travelRecord, true, false);
        Test.stopTest();
        
        Assert.areEqual(Boolean.valueOf(true), result.isSuccess, 'Insert operation should be successful');
    }
    
    @isTest
    static void testDarRecordDML_Insert_FailDueToMissingRequiredFields() {
        
        AM_Travel__c travelRecord1 = new AM_Travel__c();
        travelRecord1.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c', 'Sales');
        travelRecord1.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
        travelRecord1.To_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
        
        Test.startTest();
        LWCServerCalloutWrapper result = DARCreationController.darRecordDML(travelRecord1, true, false);
        Test.stopTest();
        
        Assert.areEqual(false, result.isSuccess, 'Insert operation should fail due to missing required fields.');
        Assert.areEqual(true, String.isNotEmpty(result.errorMsg), 'Error message should not be empty');
        
        
    }
    @isTest
    static void testgetCaseRelatedData() {
        Account accountRecord = new Account(Name = 'Test Account 234');
        insert accountRecord;
        
        Contact contactRecord = new Contact(FirstName = 'Contact', LastName = '1', AccountId = accountRecord.Id);
        insert contactRecord;
        
        Plant__c testPlant = new Plant__c(
            Name = 'Plant 1',
            Customer__c = accountRecord.Id
        );
        insert testPlant;
        
        Id recordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Case' AND DeveloperName = 'Complaint' LIMIT 1].Id;
        
        Case testCase = TestDataFactory.buildCaseWithRecordType(recordTypeId);
        testCase.AccountId = accountRecord.Id;
        testCase.Plant__c = testPlant.Id;
        testCase.ContactId = contactRecord.Id;
        testCase.Service_type__c = 'Service';
        insert testCase;
        
        System.debug('Inserted Case: ' + testCase);
        
        Case caseRec = [SELECT Id FROM Case WHERE Id = :testCase.Id];
        Id caseId = caseRec.Id;
        
        Test.startTest();
        Case caseRecord = DARCreationController.getCaseRelatedData(caseId);
        Test.stopTest();
        
        Assert.areEqual(caseRecord.Id, testCase.Id, 'The queried Case Id should match the inserted Case Id.');
    }
}