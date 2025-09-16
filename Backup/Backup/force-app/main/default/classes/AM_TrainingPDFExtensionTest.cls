@IsTest
private class AM_TrainingPDFExtensionTest {
    @TestSetup
    static void setup() {
        Id caseRecordTypeId = UtilDAR.getRecordTypeIdByName('Case','Complaint');
        Case case1 = TestDataFactory.buildCaseWithRecordType(caseRecordTypeId);
        insert case1;
        String traineeName = 'Test Trainee';
        String designation = 'Test Job';
        String phone ='8870948104';
        String email = 'test@gmail.com';

        Trainee_Details__c td = TestDataFactory.buildTraineeDetails(case1.Id,traineeName,designation,phone,email);
        insert td;

    }

    @IsTest
    static void testAM_TrainingPDFExtension() {
        Case c = [SELECT Id FROM Case];
        system.debug('c'+c);
        Test.setCurrentPageReference(new PageReference('/apex/AM_CustomerTraining'));
        ApexPages.currentPage().getParameters().put('id', c.Id);

        Test.startTest();
        AM_TrainingPDFExtension controller = new AM_TrainingPDFExtension();
        controller.serialNo = 5;
        Integer nextSerial = controller.getNextSerialNumber();
        Test.stopTest();

        

        System.assertEquals(c.Id, controller.currentCase.Id);
        System.assertEquals(5, nextSerial);
    }
}