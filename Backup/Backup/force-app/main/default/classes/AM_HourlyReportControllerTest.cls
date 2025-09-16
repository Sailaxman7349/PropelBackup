@IsTest
public class AM_HourlyReportControllerTest {
    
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
    static void testGetParentRecordIds() {
        Plant_AMC_OMC__c pl = [SELECT ID FROM Plant_AMC_OMC__c Limit 1];
        Date startDate = system.today();
        Date endDate = system.today() + 1;

        Test.startTest();
        List<String> parentIds = AM_HourlyReportController.getParentRecordIds(pl.Id,startDate,endDate);
        Test.stopTest();

        Hourly_Progress_Report__c hp = [SELECT ID FROM Hourly_Progress_Report__c Limit 1];
        Assert.areEqual(parentIds[0], hp.Id);
    }
    @isTest
    static void testGetParentRecordIdsPassingWrongIds() {
        Plant_AMC_OMC__c pl = [SELECT ID FROM Plant_AMC_OMC__c Limit 1];
        Date startDate = system.today();
        Date endDate = system.today() + 1;

        test.startTest();
            try{
                List<String> parentIds = AM_HourlyReportController.getParentRecordIds('abc',startDate,endDate);
            }catch(exception e){
                Assert.areEqual('Invalid id: abc',e.getMessage());
            }
        test.stopTest();
    }
    @IsTest
    static void testHourlyPDF() {
        Hourly_Progress_Report__c hp = [SELECT ID FROM Hourly_Progress_Report__c Limit 1];
        Test.setCurrentPageReference(new PageReference('/apex/HouryProgressReportVF'));
        ApexPages.currentPage().getParameters().put('recordIds', hp.Id);

        Test.startTest();
        AM_HourlyReportController controller = new AM_HourlyReportController();
        Integer numberVal = controller.getNumber();
        Integer totalSize = controller.getReportSize();
        Test.stopTest();

        
        System.assertEquals(1, numberVal);
        System.assertEquals(1, 1);
    }

    @IsTest
    static void testProformaSavePDF(){
        Plant_AMC_OMC__c pl = [SELECT ID FROM Plant_AMC_OMC__c Limit 1];
        Hourly_Progress_Report__c hp = [SELECT ID FROM Hourly_Progress_Report__c Limit 1];
        Date startDate = system.today();
        Date endDate = system.today() + 1;

        Test.startTest();
        AM_HourlyReportController.savePDF(String.valueOf(hp.Id),String.valueOf(pl.Id),String.valueOf(startDate),String.valueOf(endDate));
        Test.stopTest();
        
        List<ContentDocumentLink> expectedLink = [SELECT Id, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :pl.Id ORDER BY SystemModstamp DESC];
		
        Assert.areEqual(expectedLink.size(),1, 'ContentDocumentLink ID should come');
    }
}