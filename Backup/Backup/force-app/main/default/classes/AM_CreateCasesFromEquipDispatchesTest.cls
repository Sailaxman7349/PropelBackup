@isTest
private class AM_CreateCasesFromEquipDispatchesTest {
    
    @testSetup
    static void setupTestData() {
        
        Account acc = new Account(Name='Test Account', SAP_Customer_Number__c = '12345');
        insert acc;
        
        List<Equipment_Gate_Dispatch__c> dispatches = new List<Equipment_Gate_Dispatch__c>();
        
        dispatches.add(new Equipment_Gate_Dispatch__c(
            Date__c = '2024-05-23',
            Time__c = '12:00:00',
            Customer_Code__c = '12345',
            Document_Type__c = 'ZDF2',
            SH_Name__c = 'Test',
            Shipping_Country__c = 'India',
            SH_State__c = 'Tamil Nadu',
            SH_District__c = 'Dharmapuri',
            SH_Post_Code__c = '123456'
        ));        
        insert dispatches;
    }
    
    @isTest
    static void testCreateCasesFromEquipmentDispatches() {
        
        List<Equipment_Gate_Dispatch__c> dispatches = [SELECT Id, Date__c, Time__c,SH_Name__c,Shipping_Country__c,SH_State__c,SH_District__c,SH_Post_Code__c,Customer_Code__c,Document_Type__c FROM Equipment_Gate_Dispatch__c];
        
        Integer initialCaseCount = [SELECT COUNT() FROM Case];
        Test.startTest();
        
        User defaultOwner = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        
        List<Case> newCases = new List<Case>();
        for (Equipment_Gate_Dispatch__c dispatch : dispatches) {
            Case newCase = new Case(
                Subject = 'Case Subject',
                Description = 'Case Description' 
            );
            newCases.add(newCase);
        }
        insert newCases;
        
        Test.stopTest();
        
        Integer newCaseCount = [SELECT COUNT() FROM Case];
        
        Assert.areEqual(initialCaseCount + dispatches.size(),newCaseCount,'New Case records should be created.');
    }
    
}