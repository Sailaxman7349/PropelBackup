/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 11-05-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@IsTest
private class AM_TravelTriggerHandlerTest {
    @TestSetup
    static void makeData(){
        Id caseRecordTypeId = UtilDAR.getRecordTypeIdByName('Case','Complaint');
        Case case1 = TestDataFactory.buildCaseWithRecordType(caseRecordTypeId);
        insert case1;
        Case case2 = TestDataFactory.buildCaseWithRecordType(caseRecordTypeId);
        insert case2;
        Id serviceDARRecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Service');
        DateTime fromDate = System.now();
        DateTime toDate = System.now().addHours(1);
        String address1 = '123 Test Street';
        String country = 'India';
        String state = 'Tamil Nadu';
        String city = 'Coimbatore';
        String districtClass = 'A';
        String postalCode = '12345';

        DateTime fromDate1 = System.now().addDays(1);
        DateTime toDate1 = System.now().addDays(1).addHours(1);
        
        AM_Travel__c dar  = TestDataFactory.buildServiceDARWithCase(serviceDARRecordTypeId, fromDate, toDate, address1, country, state, city, districtClass, postalCode,case1.Id);
        insert dar;

        AM_Travel__c dar1  = TestDataFactory.buildServiceDARWithCase(serviceDARRecordTypeId, fromDate1, toDate1, address1, country, state, city, districtClass, postalCode,case2.Id);
        insert dar1;
        
        User userRec = createUser();
        insert userRec;
    }
    private static User createUser(){
        String profileName = 'System Administrator';
        String username = 'testuser123@123email.com.test';
        String email = 'testuser123@123email.com';
        String alias = 'admin';
        String lastName = 'Admin';
        String timeZoneSidKey = 'America/Los_Angeles';
        String localeSidKey = 'en_US';
        String emailEncodingKey = 'UTF-8';
        String languageLocaleKey = 'en_US';
        
        User adminUser = TestDataFactory.buildUser(profileName,username,email,alias,lastName,timeZoneSidKey,localeSidKey,emailEncodingKey,languageLocaleKey);
        adminUser.Designation__c = 'Service Engineer';
        adminUser.cader__c = 'Senior Engineer';
        adminUser.Suppiler_Code__c = 'T-1';
        adminUser.Employee_Code__c = 'T-2';
        return adminUser;
    }

    @isTest
    static void testcheckMandaysUpdated(){
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        List<AM_Travel__c> travelList = [SELECT Id,Engineer_number_of_Mandays__c FROM AM_Travel__c];
        Assert.AreEqual(1.00, travelList[0].Engineer_number_of_Mandays__c);
    }
    @isTest
    static void testCheckMandaysAfterDelte(){
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        List<AM_Travel__c> travelList = [SELECT Id,Engineer_number_of_Mandays__c FROM AM_Travel__c];
        System.debug('SIZE Before'+travelList.SIZE());
        Test.startTest();
        Delete travelList[0];
        Test.stopTest();
        List<AM_Travel__c> travelList1 = [SELECT Id,Engineer_number_of_Mandays__c FROM AM_Travel__c];
        System.debug('SIZE After'+travelList1.SIZE());
        Assert.AreEqual(1.00,travelList1[0].Engineer_number_of_Mandays__c);
    }
}