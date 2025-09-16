@isTest
public class AM_CaseActivityControllerTest {
    @testSetup
    static void setupData() {
        
        Account testAccount = TestDataFactory.buildAccount('Test Account');
        insert testAccount;
        
        Plant__c testPlant = new Plant__c(
            Name = 'Plant 1',
            Customer__c = testAccount.Id
        );
        insert testPlant;
        
        Asset asset1 = new Asset(
            AccountId = testAccount.Id, 
            Name = 'Asset1',
            Machine_Type__c = 'HYDRO CYCLONE',
            Machine_Model__c = 'HC100',
            SerialNumber = 'HC10000',
            Plant__c = testPlant.Id
        );
        
        insert asset1;
        
        Contact testContact = TestDataFactory.buildContact('John', 'Doe', 'johndoe@example.com', testAccount.Id);
        insert testContact;
    }
    
    @isTest
    static void testGetActivitySelectedMachineTypes() {
        
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1]; 
        
        Test.startTest();
        List<AM_CaseActivityController.PickListWrapper> machineTypes = AM_CaseActivityController.getActivitySelectedMachineTypes(acc.Id, Plant.Id);
        Test.stopTest();
        
        assert.areEqual(1, machineTypes.size(), 'Expected to find 1 machine types.');
    }
    
    @isTest
    static void testGetActivityMachineModels() {
        
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        List<String> selectedMachineTypes = new List<String>{'HYDRO CYCLONE'};
            
            Test.startTest();
        List<AM_CaseActivityController.PickListWrapper> machineModels = AM_CaseActivityController.getActivityMachineModels(acc.Id, Plant.Id, selectedMachineTypes);
        Test.stopTest();
        
        assert.areEqual(1, machineModels.size(), 'Expected to find 1 machine models.');
    }
    
    @isTest
    static void testGetActivityMachineSerials() {
        
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        system.debug('AccountId:' + acc.Id);
        Plant__c  Plant = [SELECT Id FROM Plant__c Where Name = 'Plant 1' LIMIT 1];
        system.debug('PlantId:' + Plant.Id);
        
        List<String> selectedMachineTypes = new List<String>{'HYDRO CYCLONE'};   
            List<String> selectedMachineModels = new List<String>{'HC100'};
                Set<String> selectedMachineTypeSet = new Set<String>(selectedMachineTypes);
        Set<String> selectedMachineModelSet = new Set<String>(selectedMachineModels);
        List<Asset> assets = [SELECT Id, SerialNumber FROM Asset WHERE AccountId = :acc.Id AND Plant__c = :Plant.Id AND Machine_Type__c IN :selectedMachineTypeSet AND Machine_Model__c IN :selectedMachineModelSet];
        
        
        Test.startTest();
        List<AM_CaseActivityController.PickListWrapper> machineSerials = AM_CaseActivityController.getActivityMachineSerials(acc.Id, Plant.Id, selectedMachineTypes, selectedMachineModels);
        Test.stopTest();
        
        assert.areEqual(1, machineSerials.size(), 'Expected to find 1 machine serials.');
        
    }
    
    @isTest
    static void testGetContactsByAccount() {
        
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        Test.startTest();
        List<Contact> contacts = AM_CaseActivityController.getContactsByAccount(acc.Id);
        Test.stopTest();
        
        assert.areEqual(1, contacts.size(), 'Expected to find 1 contact.');
        assert.areEqual('John Doe', contacts[0].Name, 'Contact name mismatch.');
    }
}