@IsTest
public class AM_ServiceClaimControllerTest {
    
    @TestSetup
    static void makeData(){
        Id serviceDARRecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Service');
        DateTime fromDate = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
        DateTime toDate = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
        String address1 = '123 Test Street';
        String country = 'India';
        String state = 'Tamil Nadu';
        String city = 'Coimbatore';
        String districtClass = 'A';
        String postalCode = '12345';
        
        AM_Travel__c dar  = TestDataFactory.buildServiceDAR(serviceDARRecordTypeId, fromDate, toDate, address1, country, state, city, districtClass, postalCode);
        insert dar;
        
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
    static void testGetUserDetails(){
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        List<AM_Claim__c> claimList = [SELECT Id,Sales_User__c FROM AM_Claim__c];
        If(claimList.size() > 0 && us != null){
            AM_Claim__c claim = claimList[0];
            claim.Sales_User__c = us.Id;
            update claim;
            Test.startTest();
            System.runAs(us){
                AM_ServiceClaimController.UserWrapper result = AM_ServiceClaimController.getUserDetails(claim.Id);
                
                // Assert the results
                Assert.AreEqual('Service Engineer', result.designation, 'Designation should match');
                Assert.AreEqual('Senior Engineer', result.cader, 'Cader should match');
                Assert.AreEqual('T-1', result.supplierCode, 'Supplier Code should match');
                Assert.AreEqual('T-2', result.employeeCode, 'Employee Code should match');
            }
            Test.stopTest();
        }
    }
    @isTest
    static void testGetExpenseList(){
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        List<AM_Claim__c> claimList = [SELECT Id,Sales_User__c FROM AM_Claim__c];
        If(claimList.size() > 0 && us != null){
            AM_Claim__c claim = claimList[0];
            claim.Sales_User__c = us.Id;
            update claim;
            Test.startTest();
            System.runAs(us){
                List<AM_ServiceClaimController.ExpenseWrapper> result = AM_ServiceClaimController.getExpenseList(claim.Id);
                
                // Assert the results
                Assert.AreEqual(1, result.size(), 'Expense list should have one record.');
                Assert.AreEqual(0, result[0].total, 'Expense amount should be 1');
            }
            Test.stopTest();
        }
    }
    @isTest
    static void testUploadExpenseFile() {
        String base64Data = 'U29tZSBkYXRhIHRvIGVuY29kZQ=='; // "Some data to encode" in Base64
        String fileTitle = 'TestFile';
        String pathOnClient = 'testPath/TestFile.txt';
        
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        List<AM_Expense__c> expList = [SELECT Id FROM AM_Expense__c];
        If(expList.size() > 0 && us != null){
            Test.startTest();
            System.runAs(us){
                LWCServerCalloutWrapper result = AM_ServiceClaimController.uploadExpenseFile(base64Data, fileTitle, pathOnClient, expList[0].Id);
                
                // Assert the results
                System.assert(result.isSuccess, 'The upload should be successful');
                System.assertNotEquals(result.result, null, 'ContentVersion should not be null');
            }
            Test.stopTest();
        }
        
    }
    @isTest
    static void testExpenseLimitDetails(){
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        List<AM_Claim__c> claimList = [SELECT Id,Sales_User__c FROM AM_Claim__c];
        If(claimList.size() > 0 && us != null){
            AM_Claim__c claim = claimList[0];
            claim.Sales_User__c = us.Id;
            update claim;
            Id serviceExpensePolicyRecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Expense_Policy__c','Service Domestic');
            Decimal aHotel = 5000.00;
            Decimal aDaily = 5000.00;
            Decimal bHotel = 3000.00;
            Decimal bDaily = 3000.00;
            Decimal cHotel = 1000.00;
            Decimal cDaily = 1000.00;
            String cader = 'Senior Engineer';
            AM_Expense_Policy__c am  = TestDataFactory.buildServiceExpensePolicy(serviceExpensePolicyRecordTypeId,cader, aHotel, aDaily, bHotel, bDaily, cHotel, cDaily);
            insert am;
            Test.startTest();
            System.runAs(us){
                AM_ServiceClaimController.ExpenseLimitWrapper result = AM_ServiceClaimController.expenseLimitDetails(claim.Id);
                
                // Assert the results
                Assert.AreEqual('5000', result.aClassCitiesHotel, 'Hotel should match');
                Assert.AreEqual('3000', result.bClassCitiesDailyAllowance, 'Daily allowance should match');
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testUpdateExpensesList(){
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        List<AM_Expense__c> expList = [SELECT Id FROM AM_Expense__c];
        If(expList.size() > 0 && us != null){
            // Create a wrapper object with updated data
            AM_ServiceClaimController.ExpenseWrapper testWrapper = new AM_ServiceClaimController.ExpenseWrapper();
            testWrapper.Id = expList[0].Id;
            testWrapper.warrantyStatus = 'yes';
            testWrapper.travellingBusTrain = 150;
            testWrapper.hotel = 250;
            testWrapper.food = 60;
            testWrapper.gst = 10.0;
            testWrapper.vehicleType = '4W-Petrol';
            testWrapper.startKm = 100;
            testWrapper.endKm = 200;
            testWrapper.taxiHireTollFee = 30;
            testWrapper.hardshipAllowance = 20;
            testWrapper.approvedAmount = 500.0;
            testWrapper.courier = 15.0;
            testWrapper.scanXerox = 5.0;
            testWrapper.returnCostforFOCRDC = 12.0;
            testWrapper.Others = 7.0;
            testWrapper.auto = 8.0;
            testWrapper.sitePurchase = 9.0;
            testWrapper.conveyance = 'Crane';
            testWrapper.privateBus = 13.0;
            testWrapper.submitterRemarks = 'Test Remarks';
            testWrapper.approverRemarks = 'Approver Remarks';
            testWrapper.managerApproval = true;
            testWrapper.hodApproval = true;
            testWrapper.backOfficeApproval = true;
            testWrapper.hrApproval = true;
            testWrapper.financeApproval = true;
            
            List<AM_ServiceClaimController.ExpenseWrapper> wrapperList = new List<AM_ServiceClaimController.ExpenseWrapper>();
            wrapperList.add(testWrapper);
            Test.startTest();
            System.runAs(us){
                AM_ServiceClaimController.updateExpensesList(wrapperList);
                
                // Assert the results
                AM_Expense__c updatedExpense = [SELECT Id, Warranty_Status__c, Travelling_Bus_Train__c, Lodging__c, Food__c, GST__c, VehicleType__c, Start_Km__c, End_Km__c, Taxi_Hire_Toll_Fee__c, Hardship_Allowance__c, Approved_Amount__c, Courier__c, Scan_Xerox__c, Return_Cost_for_FOC_RDC__c, Other_Expenses__c, Auto__c, Site_Purchase__c, Conveyance__c, Private_Bus__c, Submitter_Remarks__c, Approver_Remarks__c, Approver_1__c, HOD_Approved_2__c, Back_Office_Approved_3__c, HR_Approved_4__c, Finance_Approved_5__c FROM AM_Expense__c WHERE Id = :expList[0].Id];
                
                Assert.AreEqual(updatedExpense.Warranty_Status__c, 'Yes', 'Warranty Status should be updated');
                Assert.AreEqual(updatedExpense.Travelling_Bus_Train__c, 150, 'Travelling Bus/Train should be updated');
                Assert.AreEqual(updatedExpense.Lodging__c, 250, 'Lodging should be updated');
                Assert.AreEqual(updatedExpense.Food__c, 60, 'Food should be updated');
                Assert.AreEqual(updatedExpense.GST__c, 10.0, 'GST should be updated');
                Assert.AreEqual(updatedExpense.VehicleType__c, '4W-Petrol', 'Vehicle Type should be updated');
                Assert.AreEqual(updatedExpense.Start_Km__c, 100, 'Start Km should be updated');
                Assert.AreEqual(updatedExpense.End_Km__c, 200, 'End Km should be updated');
                Assert.AreEqual(updatedExpense.Taxi_Hire_Toll_Fee__c, 30, 'Taxi Hire Toll Fee should be updated');
                Assert.AreEqual(updatedExpense.Hardship_Allowance__c, 20, 'Hardship Allowance should be updated');
                Assert.AreEqual(updatedExpense.Approved_Amount__c, 500.0, 'Approved Amount should be updated');
                Assert.AreEqual(updatedExpense.Courier__c, 15.0, 'Courier should be updated');
                Assert.AreEqual(updatedExpense.Scan_Xerox__c, 5.0, 'Scan Xerox should be updated');
                Assert.AreEqual(updatedExpense.Return_Cost_for_FOC_RDC__c, 12.0, 'Return Cost for FOC RDC should be updated');
                Assert.AreEqual(updatedExpense.Other_Expenses__c, 7.0, 'Other Expenses should be updated');
                Assert.AreEqual(updatedExpense.Auto__c, 8.0, 'Auto should be updated');
                Assert.AreEqual(updatedExpense.Site_Purchase__c, 9.0, 'Site Purchase should be updated');
                Assert.AreEqual(updatedExpense.Conveyance__c, 'Crane', 'Conveyance should be updated');
                Assert.AreEqual(updatedExpense.Private_Bus__c, 13.0, 'Private Bus should be updated');
                Assert.AreEqual(updatedExpense.Submitter_Remarks__c, 'Test Remarks', 'Submitter Remarks should be updated');
                Assert.AreEqual(updatedExpense.Approver_Remarks__c, 'Approver Remarks', 'Approver Remarks should be updated');
                Assert.AreEqual(updatedExpense.Approver_1__c, true, 'Manager Approval should be updated');
                Assert.AreEqual(updatedExpense.HOD_Approved_2__c, true, 'HOD Approval should be updated');
                Assert.AreEqual(updatedExpense.Back_Office_Approved_3__c, true, 'Back Office Approval should be updated');
                Assert.AreEqual(updatedExpense.HR_Approved_4__c, true, 'HR Approval should be updated');
                Assert.AreEqual(updatedExpense.Finance_Approved_5__c, true, 'Finance Approval should be updated');
            }
            
        }
        Test.stopTest();
    }
    @isTest
    static void testUpdateHODRequiredInClaim(){
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        List<AM_Claim__c> claimList = [SELECT Id,Sales_User__c FROM AM_Claim__c];
        If(claimList.size() > 0 && us != null){
            AM_Claim__c claim = claimList[0];
            claim.Sales_User__c = us.Id;
            update claim;
            Test.startTest();
            System.runAs(us){
                AM_ServiceClaimController.updateHODRequiredInClaim(claim.Id,false);
                
                // Assert the results
                AM_Claim__c updatedClaim = [SELECT HOD_Approval_Required__c FROM AM_Claim__c WHERE Id = :claim.Id];
                Assert.AreEqual(false, updatedClaim.HOD_Approval_Required__c, 'Since Test running as admin it will be false');
            }
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckApprovalStatus(){
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        List<AM_Claim__c> claimList = [SELECT Id,Sales_User__c FROM AM_Claim__c];
        If(claimList.size() > 0 && us != null){
            AM_Claim__c claim = claimList[0];
            claim.Sales_User__c = us.Id;
            update claim;
            Test.startTest();
            System.runAs(us){
                AM_ServiceClaimController.ApprovalStatusWrapper result = AM_ServiceClaimController.checkApprovalStatus(claim.Id);
                
                Assert.AreEqual(false, result.isInApprovalStage, 'approval stage should false');
            }
            Test.stopTest();
        }
    }
    @isTest
    static void testGetPicklistValues(){
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        If(us != null){
            Test.startTest();
            System.runAs(us){
                List<String> fieldNames = new List<String>();
                fieldNames.add('Warranty_Status__c');
                List<AM_ServiceClaimController.PicklistWrapper> result = AM_ServiceClaimController.getPicklistValues('AM_Expense__c',fieldNames);
                
                System.debug('result'+result);
                // Assert the results
                Assert.AreEqual(result[0].label, 'Yes', 'Label should be Yes');
                Assert.AreEqual(result[0].value, 'Yes', 'Value should be Yes');
            }
            Test.stopTest();
        }
    }
}