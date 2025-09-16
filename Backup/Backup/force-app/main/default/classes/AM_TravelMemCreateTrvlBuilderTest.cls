@isTest
public without sharing  class AM_TravelMemCreateTrvlBuilderTest {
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
    }
    
    @future
    private static void createUsersForTest(){
        User TravelUser1 = createUser('TravelUser123@123email.com');
        Insert TravelUser1;
        
        User TravelUser2 = createUser('TravelUser223@123email.com');
        Insert TravelUser2;
        
        User TravelUser3 = createUser('TravelUser323@123email.com');
        Insert TravelUser3;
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
    static void createTravelMemberTest(){
        User salesuserRec1 = [SELECT Id FROM User WHERE Email = 'TravelUser123@123email.com' LIMIT 1];
        User salesuserRec2 = [SELECT Id FROM User WHERE Email = 'TravelUser223@123email.com' LIMIT 1];
        User salesuserRec3 = [SELECT Id FROM User WHERE Email = 'TravelUser223@123email.com' LIMIT 1];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account 234' LIMIT 1];
        
        AM_Travel__c travelRecord;
        
        System.runAs(salesuserRec1){
            travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec1.Id;
            Insert travelRecord;
        }
        
        test.startTest();
        System.runAs(salesuserRec2){
            AM_TravelMember__c travelMemberRecord = new AM_TravelMember__c();
            // travelMemberRecord.Name = 'Travel member 1';
            travelMemberRecord.Travel__c = travelRecord.Id;
            travelMemberRecord.User__c = salesuserRec2.Id;
            Insert travelMemberRecord;
        }
        test.stopTest();
        
        List<AM_Travel__c> travelForUser2 = [SELECT Id, TravelUser__c FROM AM_Travel__c WHERE TravelUser__c =: salesuserRec2.Id];
        List<Event> eventForUser2 = [SELECT Id, OwnerId FROM Event WHERE OwnerId =: salesuserRec2.Id LIMIT 1];
        
        Assert.areEqual(1, travelForUser2.size(), 'Travel created for user 2');
        Assert.areEqual(1, eventForUser2.size(), 'Event created for user 2');
        
    }
    
    @isTest
    static void updateTravelMemberTest() {
        User salesuserRec1 = [SELECT Id FROM User WHERE Email = 'TravelUser123@123email.com' LIMIT 1];
        User salesuserRec2 = [SELECT Id FROM User WHERE Email = 'TravelUser223@123email.com' LIMIT 1];
        User salesuserRec3 = [SELECT Id FROM User WHERE Email = 'TravelUser323@123email.com' LIMIT 1];
        
        
        //Account accountRecord = TestDataFactory.buildAccount('Test Account 334');
        //accountRecord.Type = 'Existing Customer';
        //accountRecord.Billing_Address_1__c = '123, new fair lane';
        //accountRecord.Billing_Address_2__c = '2nd street';
        //accountRecord.BillingCountry__c = 'India';
        //accountRecord.BillingState__c = 'Tamil Nadu';
        //accountRecord.Billing_District__c = 'Coimbatore';
        //accountRecord.Billing_Area__c = 'Coimbatore South';
        //accountRecord.Billing_Postal_Code__c = '635001';
        //accountRecord.Billing_District_Class__c = 'B';
        //insert accountRecord;
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account 234' LIMIT 1];
        
        AM_Travel__c travelRecord;
        
        //AM_Travel__c travelRecord1 = [SELECT Id FROM AM_Travel__c WHERE Company_Name__c =: accountRecord.Id];
        System.runAs(salesuserRec2){
            travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec2.Id;
            Insert travelRecord;
        }
        
        
        Test.startTest();
        AM_Travel__c travelRecord1;
        List<AM_TravelMember__c> travelMembers;
        AM_TravelMember__c tm;
        System.runAs(salesuserRec2) {
            travelMembers = new List<AM_TravelMember__c>();
        	travelMembers.add(new AM_TravelMember__c(Travel__c = travelRecord.Id, User__c = salesuserRec3.Id));
        	insert travelMembers;
            
        	AM_TravelMember__c travelMemberToUpdate = travelMembers[0];
        	travelMemberToUpdate.User__c = salesuserRec1.Id;
        	update travelMemberToUpdate;
        }
        
        
        
        
        Test.stopTest();
        
        //travelRecord1 = [SELECT Joint_Visit_Users__c FROM AM_Travel__c WHERE Id = :travelRecord1.Id];
        //System.assertEquals(
            //String.join(new List<String>{salesuserRec3.Id}, ','),
            //travelRecord1.Joint_Visit_Users__c,
            //'Joint_Visit_Users__c field updated correctly'
        //);
    }
    
   /* @isTest
    static void deleteTravelMemberTest() {
        User salesuserRec1 = [SELECT Id FROM User WHERE Email = 'TravelUser123@123email.com' LIMIT 1];
        User salesuserRec2 = [SELECT Id FROM User WHERE Email = 'TravelUser223@123email.com' LIMIT 1];
        User salesuserRec3 = [SELECT Id FROM User WHERE Email = 'TravelUser323@123email.com' LIMIT 1];
        
        Account accountRecord = TestDataFactory.buildAccount('Test Account 434');
        accountRecord.Type = 'Existing Customer';
        accountRecord.Billing_Address_1__c = '123, new fair lane';
        accountRecord.Billing_Address_2__c = '2nd street';
        accountRecord.BillingCountry__c = 'India';
        accountRecord.BillingState__c = 'Tamil Nadu';
        accountRecord.Billing_District__c = 'Coimbatore';
        accountRecord.Billing_Area__c = 'Coimbatore South';
        accountRecord.Billing_Postal_Code__c = '635001';
        accountRecord.Billing_District_Class__c = 'B';
        insert accountRecord;
        
        AM_Travel__c travelRecord2;
        System.runAs(salesuserRec1) {
            travelRecord2 = TestDataFactory.buildTravel(System.today());
            travelRecord2.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c', 'Sales');
            travelRecord2.Company_Name__c = accountRecord.Id;
            travelRecord2.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord2.To_Date__c = toDateTime;
            travelRecord2.TravelUser__c = salesuserRec1.Id;
            insert travelRecord2;
        }
        
        List<AM_TravelMember__c> travelMembers = new List<AM_TravelMember__c>();
        travelMembers.add(new AM_TravelMember__c(Travel__c = travelRecord2.Id, User__c = salesuserRec2.Id));
        travelMembers.add(new AM_TravelMember__c(Travel__c = travelRecord2.Id, User__c = salesuserRec3.Id));
        insert travelMembers;
        
        Test.startTest();
        delete travelMembers[1];
        
        List<AM_TravelMember__c> updatedTravelMembers = [
            SELECT User__c FROM AM_TravelMember__c WHERE Travel__c = :travelRecord2.Id
        ];
        List<String> jointVisitUserIds = new List<String>();
        for (AM_TravelMember__c member : updatedTravelMembers) {
            jointVisitUserIds.add(member.User__c);
        }
        travelRecord2.Joint_Visit_Users__c = jointVisitUserIds.isEmpty() ? null : String.join(jointVisitUserIds, ',');
        update travelRecord2;
        Test.stopTest();
        
        travelRecord2 = [SELECT Joint_Visit_Users__c FROM AM_Travel__c WHERE Id = :travelRecord2.Id];
        System.assertEquals(
            String.join(new List<String>{salesuserRec2.Id}, ','),
            travelRecord2.Joint_Visit_Users__c,
            'Joint_Visit_Users__c field updated correctly after delete'
        );
    }*/
    
}