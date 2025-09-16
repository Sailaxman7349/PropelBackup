@isTest
public class HourlyPlantStatusControllerTest {
    
    @TestSetup
    static void setupTestData() {

        Account testAccount = TestDataFactory.buildAccount('Test Account');
        insert testAccount;
        
        Plant__c testPlant = new Plant__c(
            Name = 'Plant 1',
            Customer__c = testAccount.Id
        );
        insert testPlant;

        Plant_AMC_OMC__c pl = new Plant_AMC_OMC__c(
            Plant__c =testPlant.Id,
            Active__c = true,
            Start_Date__c = system.today(),
            End_Date__c = system.today() + 5

        );
        insert pl;

        Hourly_Progress_Report__c hl = new Hourly_Progress_Report__c(
            Date__c = System.today(),
            Plant_AMC_OMC__c = pl.Id
            
            );
            insert hl;
    }

    @isTest
    static void testGetHourlyDetails() {
        Hourly_Progress_Report__c hl = [SELECT ID FROM Hourly_Progress_Report__c Limit 1];
        
        List<Hourly_Line_Item__c> results = HourlyPlantStatusController.getHourlyDetails(hl.Id);
        
        
        Assert.areNotEqual(null, results, 'The result should not be null');
        Assert.areEqual(24, results.size(), 'There should be one record returned');
        Assert.areEqual('12AM - 1AM', results[0].Time_Slots__c, 'Time slot should match');
    }

    @isTest
    static void testUpdateHours() {
        
    
        List<Hourly_Line_Item__c> hourlyItems = [SELECT Id, Time_Slots__c, Plant_Status__c, Remarks__c FROM Hourly_Line_Item__c];
        
    
        if (hourlyItems.size() > 0) {
            hourlyItems[0].Plant_Status__c = 'Not-Active';
            hourlyItems[0].Remarks__c = 'Updated status';
        }
        
        
        String updateResult = HourlyPlantStatusController.updateHours(hourlyItems);
        
        
        Assert.areEqual('ok', updateResult, 'Update should return ok');

        Hourly_Line_Item__c updatedItem = [SELECT Plant_Status__c, Remarks__c FROM Hourly_Line_Item__c WHERE Id = :hourlyItems[0].Id];
        
        Assert.areEqual('Not-Active', updatedItem.Plant_Status__c, 'Plant status should be updated to Not-Active');
        Assert.areEqual('Updated status', updatedItem.Remarks__c, 'Remarks should be updated');
    }

    
    @isTest
static void testUpdateHoursExceptionHandling() {

        String updateResult = HourlyPlantStatusController.updateHours(null);

        Assert.areEqual('Attempt to de-reference a null object', updateResult, 'Update should return false due to exception');
}
@isTest
static void testUpdateHoursExceptionHandlingForInactiveamc() {
    Plant_AMC_OMC__c pl = [SELECT ID,Active__c FROM Plant_AMC_OMC__c];
    pl.Active__c = false;
    update pl;
    List<Hourly_Line_Item__c> hourlyItems = [SELECT Id, Time_Slots__c, Plant_Status__c, Remarks__c FROM Hourly_Line_Item__c];
        
    
        if (hourlyItems.size() > 0) {
            hourlyItems[0].Plant_Status__c = 'Not-Active';
            hourlyItems[0].Remarks__c = 'Updated status';
        }
        
        
        String updateResult = HourlyPlantStatusController.updateHours(hourlyItems);
    

        Assert.areEqual('FIELD_CUSTOM_VALIDATION_EXCEPTION, Plant must be Active: []', updateResult, 'Update should return false due to exception');
}

}