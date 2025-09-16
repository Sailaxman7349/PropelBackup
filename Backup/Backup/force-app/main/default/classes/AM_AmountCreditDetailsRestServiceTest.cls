@IsTest
public class AM_AmountCreditDetailsRestServiceTest {
    
    public static Id uniqueClaimId;
    @TestSetup
    static void setup() {
        User testUser = new User(
            FirstName = 'acd',
            LastName = 'User',
            Email = 'acd@example.com',
            Username = 'acd@example.com',
            Alias = 'acdUser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'SUP123',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;
        
        AM_Travel__c testDAR = new AM_Travel__c(
            RecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Service'),
            From_Date__c = System.now() ,
            To_Date__c = System.now().addHours(1),
            Call_Type__c = 'Complaint',
            Call_Name_Purpose_of_Visit__c = 'Major Breakdown (MB1)',
            TravelUser__c = testUser.Id,
            Address_1__c = '1b',
            Address_2__c = 'test street',
            Country__c = 'India',
            State__c = 'Tamil Nadu',
            District__c = 'Coimbatore',
            District_Class__c = 'A',
            Postal_Code__c = '641008'
        );
        insert testDAR;
        
        AM_Travel__c newlyCreatedDAR = [SELECT Id, Name, Expense__c FROM AM_Travel__c WHERE Id = :testDAR.Id ];
        
		AM_Expense__c testExpense = [SELECT Id, Claim__c FROM AM_Expense__c WHERE Id = :newlyCreatedDAR.Expense__c LIMIT 1];
        
        AM_Claim__c testClaim = [SELECT Id,Name,ClaimId__c FROM AM_Claim__c WHERE Id = :testExpense.Claim__c LIMIT 1 ];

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
    static void testHandlePostSuccessForDocumentTypeKZ() {

        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
		User testUser = [SELECT Id,Name FROM User WHERE FirstName = 'acd' LIMIT 1];
        
        AM_Travel__c newlyCreatedDAR = [SELECT Id, Name, Expense__c FROM AM_Travel__c WHERE TravelUser__c = :testUser.Id ];
        
		AM_Expense__c testExpense = [SELECT Id, Claim__c FROM AM_Expense__c WHERE Id = :newlyCreatedDAR.Expense__c LIMIT 1];
        
        AM_Claim__c testClaim = [SELECT Id,Name,ClaimId__c FROM AM_Claim__c WHERE Id = :testExpense.Claim__c LIMIT 1 ];

        Amount_Credit_Details__c amountCredit = new Amount_Credit_Details__c(
            ClaimId__c = testClaim.ClaimId__c,
            Supplier_Code__c = 'SUP123',
            Amount__c = 100.0,
            Vendor_Name__c = 'AM',
            Document_Type__c = 'KZ',
            CurrencyIsoCode = 'INR',
            PostingDate__c = Date.today()
        );
        String requestBody = JSON.serialize(amountCredit);
        
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AmountCredits/';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(requestBody);
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;

        test.startTest();

        System.runAs(us){
            ResponseHandler response = AM_AmountCreditDetailsConstructor.handlePost();

            Assert.areEqual(200, response.statusCode);
            Assert.areEqual(AM_Constants.SUCCESS_STATUS, response.status);
            Assert.areEqual(AM_Constants.SUCCESS_MESSAGE, response.message);
        }

        test.stopTest();

    }
    
    @IsTest
    static void testHandlePostSuccessForDocumentTypeAB() {

        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        
        User testUser = [SELECT Id,Name FROM User WHERE FirstName = 'acd' LIMIT 1];
        
        AM_Travel__c newlyCreatedDAR = [SELECT Id, Name, Expense__c FROM AM_Travel__c WHERE TravelUser__c = :testUser.Id ];
        
		AM_Expense__c testExpense = [SELECT Id, Claim__c FROM AM_Expense__c WHERE Id = :newlyCreatedDAR.Expense__c LIMIT 1];
        
        AM_Claim__c testClaim = [SELECT Id,Name,ClaimId__c FROM AM_Claim__c WHERE Id = :testExpense.Claim__c LIMIT 1 ];
        Amount_Credit_Details__c amountCredit = new Amount_Credit_Details__c(
            ClaimId__c = testClaim.ClaimId__c,
            Supplier_Code__c = 'SUP123',
            Amount__c = 100.0,
            Vendor_Name__c = 'AM',
            Document_Type__c = 'AB',
            CurrencyIsoCode = 'INR',
            PostingDate__c = Date.today()
        );
        String requestBody = JSON.serialize(amountCredit);

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AmountCredits/';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(requestBody);
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        
        test.startTest();
        System.runAs(us){
            ResponseHandler response = AM_AmountCreditDetailsConstructor.handlePost();

            Assert.areEqual(200, response.statusCode);
            Assert.areEqual(AM_Constants.SUCCESS_STATUS, response.status);
            Assert.areEqual(AM_Constants.SUCCESS_MESSAGE, response.message);
        }

        test.stopTest();


    }
    
    @IsTest
    static void testHandlePostForSameDocumentType() {

        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        
        User testUser = [SELECT Id,Name FROM User WHERE FirstName = 'acd' LIMIT 1];
        
        AM_Travel__c newlyCreatedDAR = [SELECT Id, Name, Expense__c FROM AM_Travel__c WHERE TravelUser__c = :testUser.Id ];
        
		AM_Expense__c testExpense = [SELECT Id, Claim__c FROM AM_Expense__c WHERE Id = :newlyCreatedDAR.Expense__c LIMIT 1];
        
        AM_Claim__c testClaim = [SELECT Id,Name,ClaimId__c FROM AM_Claim__c WHERE Id = :testExpense.Claim__c LIMIT 1 ];
        
        Amount_Credit_Details__c testAmountCreditforAB = new Amount_Credit_Details__c(
            ClaimId__c = testClaim.ClaimId__c,
            Supplier_Code__c = 'SUP123',
            Amount__c = 150.0,
            Vendor_Name__c = 'AM',
            Document_Type__c = 'KZ',
            CurrencyIsoCode = 'INR',
            PostingDate__c = Date.today()
        );
        insert testAmountCreditforAB;
        
        Amount_Credit_Details__c amountCredit = new Amount_Credit_Details__c(
            ClaimId__c = testClaim.ClaimId__c,
            Supplier_Code__c = 'SUP123',
            Amount__c = 100.0,
            Vendor_Name__c = 'AM',
            Document_Type__c = 'KZ',
            CurrencyIsoCode = 'INR',
            PostingDate__c = Date.today()
        );
        String requestBody = JSON.serialize(amountCredit);

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AmountCredits/';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(requestBody);
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        
        test.startTest();
        System.runAs(us){
            ResponseHandler response = AM_AmountCreditDetailsConstructor.handlePost();

            Assert.areEqual(104, response.statusCode);
            Assert.areEqual(AM_Constants.FAILURE_STATUS, response.status);
            Assert.areEqual(AM_Constants.SAME_DOCUMENT_TYPE_ERROR, response.message);
        }

        test.stopTest();


    }

    @IsTest
    static void testHandlePostClaimNotFound() {
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        Amount_Credit_Details__c amountCredit = new Amount_Credit_Details__c(
            ClaimId__c = 'nonexistentId',
            Supplier_Code__c = 'SUP123',
            Amount__c = 100.0,
            Vendor_Name__c = 'AM',
            Document_Type__c = 'AB',
            CurrencyIsoCode = 'INR',
            PostingDate__c = Date.today()
        );
        String requestBody = JSON.serialize(amountCredit);

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AmountCredits/';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        
        test.startTest();
        System.runAs(us){
            ResponseHandler response = AM_AmountCreditDetailsConstructor.handlePost();

            Assert.areEqual(101, response.statusCode);
            Assert.areEqual(AM_Constants.FAILURE_STATUS, response.status);
            Assert.areEqual(AM_Constants.CLAIMID_NOT_FOUND_ERROR, response.message);
        }

        test.stopTest();

    }

    @IsTest
    static void testHandlePostSupplierCodeNotFound() {
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        
        User testUser = [SELECT Id,Name FROM User WHERE FirstName = 'acd' LIMIT 1];
        
        AM_Travel__c newlyCreatedDAR = [SELECT Id, Name, Expense__c FROM AM_Travel__c WHERE TravelUser__c = :testUser.Id ];
        
		AM_Expense__c testExpense = [SELECT Id, Claim__c FROM AM_Expense__c WHERE Id = :newlyCreatedDAR.Expense__c LIMIT 1];
        
        AM_Claim__c testClaim = [SELECT Id,Name,ClaimId__c FROM AM_Claim__c WHERE Id = :testExpense.Claim__c LIMIT 1 ];
        Amount_Credit_Details__c amountCredit = new Amount_Credit_Details__c(
            ClaimId__c = testClaim.ClaimId__c,
            Supplier_Code__c = 'nonexistentCode',
            Amount__c = 100.0,
            Vendor_Name__c = 'AM',
            Document_Type__c = 'AB',
            CurrencyIsoCode = 'INR',
            PostingDate__c = Date.today()
        );
        String requestBody = JSON.serialize(amountCredit);
        
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AmountCredits/';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        
        test.startTest();

        System.runAs(us){
            ResponseHandler response = AM_AmountCreditDetailsConstructor.handlePost();

            Assert.areEqual(102, response.statusCode);
            Assert.areEqual(AM_Constants.FAILURE_STATUS, response.status);
            Assert.areEqual(AM_Constants.SUPPLIER_CODE_NOT_FOUND_ERROR, response.message);
        }

        test.stopTest();
        
    }

    @IsTest
    static void testHandlePostUserDoesNotMatchClaim() {
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        User anotherUser = new User(
            FirstName = 'Acd2',
            LastName = 'User',
            Email = 'user2@example.com',
            Username = 'acduser2@example.com',
            Alias = 'auser2',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            Suppiler_Code__c = 'SUP122',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User'].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert anotherUser;
        
        User testUser = [SELECT Id,Name FROM User WHERE FirstName = 'acd' LIMIT 1];

        AM_Travel__c newlyCreatedDAR = [SELECT Id, Name, Expense__c FROM AM_Travel__c WHERE TravelUser__c = :testUser.Id ];
        
		AM_Expense__c testExpense = [SELECT Id, Claim__c FROM AM_Expense__c WHERE Id = :newlyCreatedDAR.Expense__c LIMIT 1];
        
        AM_Claim__c testClaim = [SELECT Id,Name,ClaimId__c FROM AM_Claim__c WHERE Id = :testExpense.Claim__c LIMIT 1 ];
        
        Amount_Credit_Details__c amountCredit = new Amount_Credit_Details__c(
            ClaimId__c = testClaim.ClaimId__c,
            Supplier_Code__c = 'SUP122',
            Amount__c = 100.0,
            Vendor_Name__c = 'AM',
            Document_Type__c = 'AB',
            CurrencyIsoCode = 'INR',
            PostingDate__c = Date.today()
        );
        String requestBody = JSON.serialize(amountCredit);

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AmountCredits/';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        
        test.startTest();
        
        System.runAs(us){
            ResponseHandler response = AM_AmountCreditDetailsConstructor.handlePost();

            Assert.areEqual(103, response.statusCode);
            Assert.areEqual(AM_Constants.FAILURE_STATUS, response.status);
            Assert.areEqual(AM_Constants.USER_DOESNT_MATCH_WITH_CLAIM, response.message);
        }

        test.stopTest();
        
    }

    @IsTest
    static void testHandlePostException() {
        User us = [SELECT ID FROM USER WHERE userName = 'testuser123@123email.com.test'];
        String requestBody = '{"invalidJson": "missingClosingBracket"';
        
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AmountCredits/';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        
        test.startTest();
        
        System.runAs(us){
            ResponseHandler response = AM_AmountCreditDetailsConstructor.handlePost();

            Assert.areEqual(404,  response.statusCode);
            Assert.areEqual(AM_Constants.FAILURE_STATUS, response.status);
            Assert.areEqual(true,response.message.startsWith(AM_Constants.UNEXPECTED_EXCEPTION));
        }

        test.stopTest();


        
    }
}