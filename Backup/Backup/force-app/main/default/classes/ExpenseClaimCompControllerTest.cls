@isTest
public without sharing  class ExpenseClaimCompControllerTest {
    @TestSetup
    static void setup(){

        createRoles();

        Account accountRecord = TestDataFactory.buildAccount('New Age Crushers Ltd');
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

        Account intAccountRecord = TestDataFactory.buildAccount('SL Crushers Ltd');
        intAccountRecord.Type = 'Existing Customer';
        intAccountRecord.Billing_Address_1__c = '123, new fair lane';
        intAccountRecord.Billing_Address_2__c = '2nd street';
        intAccountRecord.BillingCountry__c = 'Sri Lanka';
        intAccountRecord.Billing_Area__c = 'Kandy';
        intAccountRecord.Billing_Postal_Code__c = '200001';
        //intAccountRecord.Billing_District_Class__c = 'SAARC';
        Insert intAccountRecord;

        List<RecordType> recordTypeId = [SELECT Id, Name FROM RecordType WHERE DeveloperName =: Constants.domesticRecordTypeName  AND SobjectType = 'AM_Expense_Policy__c'];

        AM_Expense_Policy__c policyRecord = TestDataFactory.buildExpensePolicy('Assistant Manager');
        policyRecord.RecordTypeId = recordTypeId.get(0).Id;
        policyRecord.CurrencyIsoCode = 'INR';
        policyRecord.AM_A_Class_Cities_Hotel__c = 1500;
        policyRecord.AM_A_Class_Cities_Daily_Allowance__c = 750;
        policyRecord.AM_B_Class_Cities_Hotel__c = 1250;
        policyRecord.AM_B_Class_Cities_Daily_Allowance__c = 625;
        policyRecord.AM_C_Class_Cities_Hotel__c = 1100;
        policyRecord.AM_C_Class_Cities_Daily_Allowance__c = 575;
        policyRecord.Two_Wheeler_Fuel_Reimbursement__c = 4;
        policyRecord.Four_Wheeler_Fuel_Reimbursement__c = 11;
        Insert policyRecord;

        List<RecordType> recordTypeIdInt = [SELECT Id, Name FROM RecordType WHERE DeveloperName =: Constants.internationalRecordTypeName  AND SobjectType = 'AM_Expense_Policy__c'];

        AM_Expense_Policy__c policyRecordInt = TestDataFactory.buildExpensePolicy('Assistant Manager - International');
        policyRecordInt.RecordTypeId = recordTypeIdInt.get(0).Id;
        policyRecordInt.CurrencyIsoCode = 'USD';
        policyRecordInt.AFRICA_Food__c = 20;
        policyRecordInt.AFRICA_Hotel__c = 35;
        policyRecordInt.AFRICA_OPE__c = 10;
        policyRecordInt.ANDEAN_Food__c = 20;
        policyRecordInt.ANDEAN_Hotel__c = 35;
        policyRecordInt.ANDEAN_OPE__c = 10;
        policyRecordInt.CARIBBEAN_Food__c = 20;
        policyRecordInt.CARIBBEAN_Hotel__c = 35;
        policyRecordInt.CARIBBEAN_OPE__c = 10;
        policyRecordInt.CENTRAL_AMERICA_Food__c = 20;
        policyRecordInt.CENTRAL_AMERICA_Hotel__c = 35;
        policyRecordInt.CENTRAL_AMERICA_OPE__c = 10;
        policyRecordInt.CIS_Food__c = 20;
        policyRecordInt.CIS_Hotel__c = 35;
        policyRecordInt.CIS_OPE__c = 10;
        policyRecordInt.EUROPE_Food__c = 20;
        policyRecordInt.EUROPE_Hotel__c = 35;
        policyRecordInt.EUROPE_OPE__c = 10;
        policyRecordInt.MIDDLE_EAST_Food__c = 20;
        policyRecordInt.MIDDLE_EAST_Hotel__c = 35;
        policyRecordInt.MIDDLE_EAST_OPE__c = 10;
        policyRecordInt.NORTH_AMERICA_Food__c = 20;
        policyRecordInt.NORTH_AMERICA_Hotel__c = 35;
        policyRecordInt.NORTH_AMERICA_OPE__c = 10;
        policyRecordInt.OCEANIA_Food__c = 20;
        policyRecordInt.OCEANIA_Hotel__c = 35;
        policyRecordInt.OCEANIA_OPE__c = 10;
        policyRecordInt.REST_OF_SOUTH_AMERICA_Food__c = 20;
        policyRecordInt.REST_OF_SOUTH_AMERICA_Hotel__c = 35;
        policyRecordInt.REST_OF_SOUTH_AMERICA_OPE__c = 10;
        policyRecordInt.ROW_Food__c = 20;
        policyRecordInt.ROW_Hotel__c = 35;
        policyRecordInt.ROW_OPE__c = 10;
        policyRecordInt.SAARC_Food__c = 20;
        policyRecordInt.SAARC_Hotel__c = 35;
        policyRecordInt.SAARC_OPE__c = 10;
        policyRecordInt.SOUTH_EAST_ASIA_Food__c = 20;
        policyRecordInt.SOUTH_EAST_ASIA_Hotel__c = 35;
        policyRecordInt.SOUTH_EAST_ASIA_OPE__c = 10;
        Insert policyRecordInt;
    }

    @future
    private static void createRoles(){
        UserRole clusterManagerRole = TestDataFactory.buildRole('Cluster Manager');
        Insert clusterManagerRole;
        
        UserRole salesManagerRole = TestDataFactory.buildRole('Sales Manager');
        salesManagerRole.ParentRoleId = clusterManagerRole.Id;
        Insert salesManagerRole;

        UserRole officerSalesOperationRole = TestDataFactory.buildRole('Officer Sales Operation');
        Insert officerSalesOperationRole;

        UserRole managerHrdRole = TestDataFactory.buildRole('Manager HRD');
        Insert managerHrdRole;

        UserRole managerFinanceRole = TestDataFactory.buildRole('Manager Finance');
        Insert managerFinanceRole;

        // Inserting users
        User clusterManagerRec = createUser('clusterManager1234@123email.com', clusterManagerRole.Id);
        Insert clusterManagerRec;

        User salesuserRec = createUser('testuser1234@123email.com', salesManagerRole.Id);
        salesuserRec.ManagerId = clusterManagerRec.Id;
        salesuserRec.cader__c = 'Assistant Manager';
        salesuserRec.Designation__c = 'Sales Manager';
        Insert salesuserRec;

        User officerSalesOperationRec = createUser('officerSalesOperation1234@123email.com', officerSalesOperationRole.Id);
        Insert officerSalesOperationRec;

        User managerHrdRec = createUser('managerHrd1234@123email.com', managerHrdRole.Id);
        Insert managerHrdRec;

        User managerFinanceRec = createUser('managerFinance1234@123email.com', managerFinanceRole.Id);
        Insert managerFinanceRec;
    }

    private static User createUser(String emailId, String roleId){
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
        adminUser.UserRoleId = roleId;// Need to add role
        return adminUser;
    }

    @isTest
    static void getExpenseListTest(){

        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];

        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__r.Claim__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.getExpenseList(travelDetails.Expense__r.Claim__c);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record available');
    }

    @isTest
    static void updateExpensesListTest(){

        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];

        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;
        }

        AM_Travel__c travelDetails = [SELECT Id, Expense__r.Claim__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        List<AM_Expense__c> expenseList = new List<AM_Expense__c>();
        Date todayDate = System.today();
        AM_Expense__c expenseDetail = [SELECT Id, Travelling_Bus_Train__c, ExpenseUser__c, Claim__r.Name FROM AM_Expense__c WHERE Id =: travelDetails.Expense__c LIMIT 1];
        expenseDetail.Travelling_Bus_Train__c = 500;
        // expenseDetail.ExpenseUser__c = salesuserRec.Id;
        expenseList.add(expenseDetail);

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.updateExpensesList(expenseList);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'Record Updated');
    }

    @isTest
    static void updateExpensesListWithoutUserIdTest(){

        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];

        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;   
        }

        AM_Travel__c travelDetails = [SELECT Id, Expense__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];


        List<AM_Expense__c> expenseList = new List<AM_Expense__c>();
        AM_Expense__c expenseDetail = [SELECT Id, Travelling_Bus_Train__c, ExpenseUser__c FROM AM_Expense__c WHERE Id =: travelDetails.Expense__c LIMIT 1];
        expenseDetail.Travelling_Bus_Train__c = 500;
        expenseDetail.ExpenseUser__c = '0055h00000B58wU456';
        expenseList.add(expenseDetail);

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.updateExpensesList(expenseList);
        }
        test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'Record not Updated');
    }

    @isTest
    static void calculateColumnsVisibilityTest(){

        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];

        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            travelRecord.Country__c = 'India';
            travelRecord.State__c = 'Tamil Nadu';
            travelRecord.District__c = 'Coimbatore';
            Insert travelRecord;   
        }

        AM_Travel__c travelDetails = [SELECT Id, Expense__r.Claim__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        ExpenseClaimCompController.ColumnsVisibilityWrapper wrapper = new ExpenseClaimCompController.ColumnsVisibilityWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.calculateColumnsVisibility(travelDetails.Expense__r.Claim__c);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.userLoggedInBeforeApproval, 'Record available');
    }

    @isTest
    static void calculateColumnsVisibilityIntTest(){

        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'SL Crushers Ltd' LIMIT 1];

        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.CurrencyIsoCode = 'USD';
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            travelRecord.Country__c = 'Sri Lanka';
            System.debug('travel : ' + travelRecord);
            Insert travelRecord;   
        }

        AM_Travel__c travelDetails = [SELECT Id, Expense__r.Claim__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        ExpenseClaimCompController.ColumnsVisibilityWrapper wrapper = new ExpenseClaimCompController.ColumnsVisibilityWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.calculateColumnsVisibilityInt(travelDetails.Expense__r.Claim__c);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.userLoggedInBeforeApproval, 'Record available');
    }

    @isTest
    static void VisibilityForClusterManagerTest(){
        
        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];
        User userRec = [SELECT Id FROM User WHERE Email = 'clusterManager1234@123email.com'];

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];
        
        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            travelRecord.Country__c = 'India';
            travelRecord.State__c = 'Tamil Nadu';
            travelRecord.District__c = 'Chennai';
            Insert travelRecord;
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__r.Claim__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];
        AM_Claim__c claimRecord = [SELECT Id, Approval_Status__c FROM AM_Claim__c WHERE Id =: travelDetails.Expense__r.Claim__c];
        claimRecord.Approval_Status__c = 'Submitted';
        update claimRecord;

        ExpenseClaimCompController.ColumnsVisibilityWrapper wrapper = new ExpenseClaimCompController.ColumnsVisibilityWrapper();

        test.startTest();
        System.runAs(userRec){
            wrapper = ExpenseClaimCompController.calculateColumnsVisibility(claimRecord.Id);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.approver1LoggedIn, 'Approver 1 Logged In');
    }

    @isTest
    static void VisibilityForClusterManagerIntTest(){
        
        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];
        User userRec = [SELECT Id FROM User WHERE Email = 'clusterManager1234@123email.com'];

        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'SL Crushers Ltd' LIMIT 1];
        
        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.CurrencyIsoCode = 'USD';
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            travelRecord.Country__c = 'Sri Lanka';
            Insert travelRecord;
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__r.Claim__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];
        AM_Claim__c claimRecord = [SELECT Id, Approval_Status__c FROM AM_Claim__c WHERE Id =: travelDetails.Expense__r.Claim__c];
        claimRecord.Approval_Status__c = 'Submitted';
        update claimRecord;

        ExpenseClaimCompController.ColumnsVisibilityWrapper wrapper = new ExpenseClaimCompController.ColumnsVisibilityWrapper();

        test.startTest();
        System.runAs(userRec){
            wrapper = ExpenseClaimCompController.calculateColumnsVisibilityInt(claimRecord.Id);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.approver1LoggedIn, 'Approver 1 Logged In');
    }

    @isTest
    static void expenseLimitDetailsTest(){
        
        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];
        
        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;   
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__r.Claim__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        ExpenseClaimCompController.ExpenseLimitWrapper wrapper = new ExpenseClaimCompController.ExpenseLimitWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.expenseLimitDetails(travelDetails.Expense__r.Claim__c);
        }
        test.stopTest();

        Assert.areEqual('1500', wrapper.aClassCitiesHotel, 'Record available');
    }

    @isTest
    static void expenseLimitDetailsIntTest(){
        
        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'SL Crushers Ltd' LIMIT 1];
        
        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.CurrencyIsoCode = 'USD';
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;   
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__r.Claim__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        ExpenseClaimCompController.ExpenseLimitIntWrapper wrapper = new ExpenseClaimCompController.ExpenseLimitIntWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.expenseLimitDetailsInt(travelDetails.Expense__r.Claim__c);
        }
        test.stopTest();

        Assert.areEqual('20.00', wrapper.saarc_Food, 'Record available');
    }

    @isTest
    static void uploadExpenseFileTest(){
        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];
        
        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        String fileTitle = 'Expense File';
        String pathOnClient = 'Expense File.pdf';
        Blob base64Blob = blob.valueOf('Expense pdf');
        String base64 = EncodingUtil.base64Encode(base64Blob);
        String expenseId = travelDetails.Expense__c;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.uploadExpenseFile(base64, fileTitle, pathOnClient, expenseId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'File Uploaded');
    }

    @isTest
    static void uploadWrongExpenseFileTest(){
        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];
        
        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;   
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        String fileTitle = 'Expense File';
        String pathOnClient = 'Expense File.pdf';
        String base64 = String.valueOf(blob.valueOf('Expense pdf'));
        String expenseId = travelDetails.Expense__c;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.uploadExpenseFile(base64, fileTitle, pathOnClient, expenseId);
        }
        test.stopTest();

        Assert.areEqual(false, wrapper.isSuccess, 'File not Uploaded');
    }

    @isTest
    static void getAttachmentsTest(){
        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];
        
        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        String expenseId = travelDetails.Expense__c;

        ContentVersion cv = new ContentVersion ();
        cv.VersionData = blob.valueOf('Expense pdf');
        cv.Title = 'Expense File';
        cv.PathOnClient = 'Expense File.pdf';
        cv.FirstPublishLocationId = expenseId;

        Insert cv;

        List<ContentDocument> cdList = new List<ContentDocument>();

        test.startTest();
        System.runAs(salesuserRec){
            cdList = ExpenseClaimCompController.getAttachments(expenseId);
        }
        test.stopTest();

        Assert.areEqual(true, cdList.size() > 0, 'Attachment available');
    }

    @isTest
    static void deleteAttachmentTest(){
        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];
        
        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;   
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        String expenseId = travelDetails.Expense__c;

        ContentVersion cv = new ContentVersion ();
        cv.VersionData = blob.valueOf('Expense pdf');
        cv.Title = 'Expense File';
        cv.PathOnClient = 'Expense File.pdf';
        cv.FirstPublishLocationId = expenseId;

        Insert cv;

        String contentDocId = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE LatestPublishedVersionId =: cv.Id].Id;

        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.deleteAttachment(contentDocId);
        }
        test.stopTest();

        Assert.areEqual(true, wrapper.isSuccess, 'File Deleted');
    }

    @isTest
    static void getUserDetailsTest(){
        
        User salesuserRec = [SELECT Id FROM User WHERE Username = 'testuser1234@123email.com.test'];
        
        Account accountRecord = [SELECT Id FROM Account WHERE Name = 'New Age Crushers Ltd' LIMIT 1];
        
        System.runAs(salesuserRec){
            AM_Travel__c travelRecord = TestDataFactory.buildTravel(System.today());
            travelRecord.recordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            travelRecord.Company_Name__c = accountRecord.Id;
            travelRecord.From_Date__c = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day());
            DateTime toDateTime = DateTime.newInstance(System.today().year(), System.today().month(), System.today().day()).addHours(1);
            travelRecord.To_Date__c = toDateTime;
            travelRecord.TravelUser__c = salesuserRec.Id;
            Insert travelRecord;   
        }
        
        AM_Travel__c travelDetails = [SELECT Id, Expense__r.Claim__c FROM AM_Travel__c WHERE Company_Name__c =:accountRecord.Id];

        ExpenseClaimCompController.UserWrapper wrapper = new ExpenseClaimCompController.UserWrapper();

        test.startTest();
        System.runAs(salesuserRec){
            wrapper = ExpenseClaimCompController.getUserDetails(travelDetails.Expense__r.Claim__c);
        }
        test.stopTest();

        Assert.areEqual('Admin', wrapper.name, 'Record available');
    }
}