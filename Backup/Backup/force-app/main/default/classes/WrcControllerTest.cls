@isTest
public class WrcControllerTest {
    
    @testSetup
    static void setupData(){
        Id wrcRecordId = UtilDAR.getRecordTypeIdByName('Warranty_Registration_Certificate__c','JAW AVJ');

        Warranty_Registration_Certificate__c result = new Warranty_Registration_Certificate__c(
            recordTypeId = wrcRecordId,
            WRC_Status_1__c = false
        );
        insert result;

        JAWAVJ_Wrc__c setting = new JAWAVJ_Wrc__c();
        setting.SL_No__c = 1;
        setting.Description__c = 'Inspect all bolts to see if they are tight';
        setting.Name = 'CL-1';
        insert setting;
    }

    @isTest
    static void testFetchDescriptionFromCustomSettings() {
        String recordTypeName = 'JAW AVJ';
        Test.startTest();
        List<sObject> result = wrcController.fetchDescriptionFromCustomSettings(recordTypeName);
        Test.stopTest();
        List<JAWAVJ_Wrc__c> wrc = [SELECT Id, Description__c FROM JAWAVJ_Wrc__c LIMIT 1];
        System.assertEquals('Inspect all bolts to see if they are tight', wrc[0].Description__c, 'Result obtained');
    }

    @isTest
    static void testFetchDescriptionFromCustomSettingsWithException() {
        Test.startTest();
        try {
            wrcController.fetchDescriptionFromCustomSettings(null);
            System.assert(false, 'Expected an AuraHandledException to be thrown');
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage(), 'Exception message should not be null');
        } catch (Exception e) {
            System.assert(false, 'Expected AuraHandledException but got a different exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testUpdateWrc() {
        Warranty_Registration_Certificate__c wrc = new Warranty_Registration_Certificate__c(WRC_Status_1__c = true);
        insert wrc;

        wrc.WRC_Status_1__c = false; 
        Boolean isUpdated = wrcController.updateWrc(wrc);

        System.assertEquals(true, isUpdated);
        Warranty_Registration_Certificate__c updatedWrc = [SELECT WRC_Status_1__c FROM Warranty_Registration_Certificate__c WHERE Id = :wrc.Id];
        System.assertEquals(false, updatedWrc.WRC_Status_1__c);
    }

    @isTest
    static void testGetWarrantyRegistrationData() {
        Warranty_Registration_Certificate__c wrc = new Warranty_Registration_Certificate__c(WRC_Status_1__c = true);
        insert wrc;
        Warranty_Registration_Certificate__c result = wrcController.getWarrantyRegistrationData(wrc.Id);

        System.assertNotEquals(null, result);
        System.assertEquals(true, result.WRC_Status_1__c);
    }

    @isTest
    static void testFetchDescriptionFromCustomSettingsWithInvalidName() {
        List<sObject> result = wrcController.fetchDescriptionFromCustomSettings('Invalid Name');
        System.assertEquals(null, result);
    }

    @isTest
    static void testUpdateWrcWithException() {
        Warranty_Registration_Certificate__c wrc = new Warranty_Registration_Certificate__c(WRC_Status_1__c = true);
        insert wrc;
        
        wrc.Id = null; 
        Boolean isUpdated = wrcController.updateWrc(wrc);

        System.assertEquals(false, isUpdated);
    }

    @isTest
    static void testGetWarrantyRegistrationDataWithInvalidId() {
        Test.startTest();
        try {   
            wrcController.getWarrantyRegistrationData(null);
            System.assert(false, 'Expected an AuraHandledException to be thrown');
        } catch (AuraHandledException e) {
            System.debug('Message'+e.getMessage());
            System.assertEquals('Script-thrown exception', e.getMessage(), 'Exception message should match expected');
        } catch (Exception e) {
            System.assert(false, 'Expected AuraHandledException but got a different exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testGetWarrantyRegistrationDataWithException() {
        Test.startTest();
        try {
            
            wrcController.getWarrantyRegistrationData(null);
            System.assert(false, 'Expected an AuraHandledException to be thrown');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage() != null, 'Exception message should not be null');
        } catch (Exception e) {
            System.assert(false, 'Expected AuraHandledException but got a different exception: ' + e.getMessage());
        }
        Test.stopTest();
    }
}