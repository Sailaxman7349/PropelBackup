@isTest
public class AM_EquipmentGateDispatchControllerTest {

    @TestSetup
    static void setup() {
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
    
    @IsTest
    static void testDoPost_Success() {

        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];

        Account testAccount = new Account(
            Name = 'Test Account', 
            SAP_Customer_Number__c = '12345', 
            BillingCountry__c = 'India', 
            BillingState__c = 'Tamil Nadu', 
            Billing_City__c = 'Coimbatore');
        insert testAccount;
        
        Plant__c testPlant = new Plant__c(Customer__c = testAccount.Id);
        insert testPlant;
        
        Case testCase = new Case(
            RecordTypeId = UtilDAR.getRecordTypeIdByName('Case','Complaint'),
            AccountId = testAccount.Id,
            Plant__c = testPlant.Id
        );
        insert testCase;
        
        Case insertedCase = [SELECT Id, Complaint_Activity_Id__c FROM Case WHERE Id = :testCase.Id];
        
        SO_Summary__c testSO = new SO_Summary__c(
            Complaint_Activity_Id__c = insertedCase.Complaint_Activity_Id__c,
            Sales_Doc_Number__c = '2001400485',
            Case__c = insertedCase.Id
        );
        insert testSO;

        FG_Code__c fgCode1 = new FG_Code__c(
            FG_Code__c = 'AVPF2AD0001',
            Machine_Type__c = 'SCREEN',
            Machine_Model__c = 'MVS1540 2D'
        );
        FG_Code__c fgCode2 = new FG_Code__c(
            FG_Code__c = 'AVPF1AD0001',
            Machine_Type__c = 'CONE',
            Machine_Model__c = 'AVC220'
        );
    insert new List<FG_Code__c>{fgCode1, fgCode2};
        Equipment_Gate_Dispatch__c testDispatch = new Equipment_Gate_Dispatch__c(
            Customer_Code__c = '12345',
            Sales_Order_Number__c = '2001400485',
            Sales_Order_Date__c = Date.newInstance(2024, 7, 1),
            Invoice_Date__c = Date.newInstance(2024, 7, 5),
            Invoice__c = '9025700491',
            Odn_Number__c = 'EX1002300036',
            Out_Date__c = Date.newInstance(2024, 7, 10),
            Document_Type__c = 'ZDF2',
            Shipping_Country__c = 'India',
            SH_State__c = 'Tamil Nadu',
            SH_District__c = 'Coimbatore',
            SH_Code__c = '0002002841',
            SH_Name__c = 'HIMALAYAN BANK LTD.',
            SH_Post_Code__c = '641008',
            Plant_Size__c = 'SizeA',
            Sales_Region__c = 'West',
            Month_Year__c = '202407',
            Dispatch_From__c = 'PROPEL 1',
            Country__c = 'India',
            State__c = 'Tamil Nadu',
            District__c = 'Coimbatore',
            Post_Code__c = '641008',
            Item_Text__c = '(SL.NO: 2550) WITH VIBROMOTOR, SPRING MOUNTING, SPRINGS AND ACCESSORIES.',
            PI_Date__c = Date.newInstance(2024, 7, 1),
            PI_No__c = 'RSC/PO/PIPL/PRO008(R-01)/23-24'
		);
        
        Equipment_Gate_Dispatch_Line_Item__c testLineItem1 = new Equipment_Gate_Dispatch_Line_Item__c(
            Equipment_Gate_Dispatch__c = testDispatch.Id,
            Serial_No__c = 'SN001',
            Material_Name__c = 'AVPF2AD0001',
            Material_Description__c = 'PAN FEEDERAVPF208',
            Bill_Quantity__c = 1
        );
        Equipment_Gate_Dispatch_Line_Item__c testLineItem2 = new Equipment_Gate_Dispatch_Line_Item__c(
            Equipment_Gate_Dispatch__c = testDispatch.Id,
            Serial_No__c = 'SN002',
            Material_Name__c = 'AVPF1AD0001',
            Material_Description__c = 'PAN FEEDERAVPF209',
            Bill_Quantity__c = 1
        );
        List<Equipment_Gate_Dispatch_Line_Item__c> lineItemsList = new List<Equipment_Gate_Dispatch_Line_Item__c>{testLineItem1, testLineItem2};
        
        Map<String, Object> jsonObject = new Map<String, Object>{
            'EquipmentGateDispatch' => testDispatch,
            'EquipmentGateDispatchLineItems' => lineItemsList
        };
        String requestBody = JSON.serialize(jsonObject);
        
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/EquipmentGateDispatch/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        test.startTest();

        System.runAs(us){
            ResponseHandler response = AM_EquipmentGateDispatchController.handlePost();

            Assert.areEqual(200, response.statusCode);
            Assert.areEqual('Success', response.status);
            Assert.areEqual(AM_Constants.SUCCESS_MESSAGE, response.message);

            
            List<Equipment_Gate_Dispatch__c> dispatches = [SELECT Id, Customer_Name__c FROM Equipment_Gate_Dispatch__c];
            Assert.areEqual(1, dispatches.size());
            Assert.areEqual(testAccount.Id, dispatches[0].Customer_Name__c);
            
            List<Equipment_Gate_Dispatch_Line_Item__c> lineItems = [SELECT Id, Equipment_Gate_Dispatch__c FROM Equipment_Gate_Dispatch_Line_Item__c];
            Assert.areEqual(2, lineItems.size());
            Assert.areEqual(dispatches[0].Id, lineItems[0].Equipment_Gate_Dispatch__c);
            Assert.areEqual(dispatches[0].Id, lineItems[1].Equipment_Gate_Dispatch__c);
            
            List<Asset> assets = [SELECT Id,Machine_Type__c,Machine_Model__c , Equipment_Gate_Dispatch__c, SerialNumber FROM Asset];
            Assert.areEqual(2, assets.size());
            Assert.areEqual(dispatches[0].Id, assets[0].Equipment_Gate_Dispatch__c);
            Assert.areEqual('SN001', assets[0].SerialNumber);
            Assert.areEqual('SCREEN', assets[0].Machine_Type__c);
            Assert.areEqual('MVS1540 2D', assets[0].Machine_Model__c);
            Assert.areEqual('SN002', assets[1].SerialNumber);
            Assert.areEqual('CONE', assets[1].Machine_Type__c);
            Assert.areEqual('AVC220', assets[1].Machine_Model__c);
            Assert.areEqual(dispatches[0].Id, assets[1].Equipment_Gate_Dispatch__c);

        }
        test.stopTest();
    }
    
    @IsTest
    static void testDoPost_CustomerNumberNotFound() {

        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];

        Equipment_Gate_Dispatch__c testDispatch = new Equipment_Gate_Dispatch__c(Customer_Code__c = '99999');
        
        Equipment_Gate_Dispatch_Line_Item__c testLineItem1 = new Equipment_Gate_Dispatch_Line_Item__c(Serial_No__c = 'SN001',Equipment_Gate_Dispatch__c = testDispatch.Id);
        Equipment_Gate_Dispatch_Line_Item__c testLineItem2 = new Equipment_Gate_Dispatch_Line_Item__c(Serial_No__c = 'SN002',Equipment_Gate_Dispatch__c = testDispatch.Id);
        List<Equipment_Gate_Dispatch_Line_Item__c> lineItemsList = new List<Equipment_Gate_Dispatch_Line_Item__c>{testLineItem1, testLineItem2};
        
        Map<String, Object> jsonObject = new Map<String, Object>{
            'EquipmentGateDispatch' => testDispatch,
            'EquipmentGateDispatchLineItems' => lineItemsList
        };
        String requestBody = JSON.serialize(jsonObject);
        
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/EquipmentGateDispatch/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        test.startTest();

        System.runAs(us){

            ResponseHandler response = AM_EquipmentGateDispatchController.handlePost();

            Assert.areEqual(101, response.statusCode);
            Assert.areEqual('Failed', response.status);
            Assert.areEqual(AM_Constants.CUSTOMER_NUMBER_NOT_FOUND_ERROR, response.message);
            
            List<Equipment_Gate_Dispatch__c> dispatches = [SELECT Id FROM Equipment_Gate_Dispatch__c];
            Assert.areEqual(0, dispatches.size());
            
            List<Equipment_Gate_Dispatch_Line_Item__c> lineItems = [SELECT Id FROM Equipment_Gate_Dispatch_Line_Item__c];
            Assert.areEqual(0, lineItems.size());
            
            List<Asset> assets = [SELECT Id FROM Asset];
            Assert.areEqual(0, assets.size());
        }

        test.stopTest();
    }
    
    @IsTest
    static void testDoPost_UnexpectedException() {

        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/EquipmentGateDispatch/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('invalid body');
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        test.startTest();

        System.runAs(us){

        ResponseHandler response = AM_EquipmentGateDispatchController.handlePost();

        Assert.areEqual(404, response.statusCode);
        Assert.areEqual('Failed', response.status);
        Assert.areEqual(true,response.message.contains(AM_Constants.UNEXPECTED_EXCEPTION));

        }

        test.stopTest();
    }
    
}