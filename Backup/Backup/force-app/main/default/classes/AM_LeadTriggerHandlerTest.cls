/**
 * Created by jahangirmohammad on 31/01/2024.
 */
@IsTest
private class AM_LeadTriggerHandlerTest {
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
    static void testAfterUpdateLeadConversion() {

        User salesuserRec1 = [SELECT Id FROM User WHERE Email = 'TravelUser123@123email.com' LIMIT 1];


        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'Test Account 234' LIMIT 1];

        Lead testLead = new Lead(
                FirstName = 'Test',
                LastName = 'Lead',
                Company = 'Test Company'
        );
        insert testLead;

        AM_Travel__c travelRecord = new AM_Travel__c();
        travelRecord = TestDataFactory.buildTravel(System.today());
        travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
        //..travelRecord.Company_Name__c = accountRecord.Id;
        travelRecord.Lead__c = testLead.Id;
        travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
        DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
        travelRecord.To_Date__c = toDateTime;
        travelRecord.TravelUser__c = salesuserRec1.Id;
        Insert travelRecord;
        //..testLead.ConvertedAccountId = accountRecord.Id;
       //.. testLead.IsConverted = true;
        testLead.FirstName = 'updatedName';
        update testLead;
        List<AM_Travel__c> updatedTravels = [SELECT Id, Company_Name__c FROM AM_Travel__c WHERE Id = :travelRecord.Id];
        System.assertEquals(1, updatedTravels.size());
    }
}