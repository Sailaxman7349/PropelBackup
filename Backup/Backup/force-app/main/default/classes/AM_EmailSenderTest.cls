@isTest
public class AM_EmailSenderTest {
    
    @isTest
    static void testSendEmailWithCC() {
        
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        List<AM_EmailSender.EmailRequest> requests = new List<AM_EmailSender.EmailRequest>();
        
        AM_EmailSender.EmailRequest requestWithCC = new AM_EmailSender.EmailRequest();
        requestWithCC.toAddresses = new List<String>{'test1@example.com'};
        requestWithCC.ccAddresses = new List<String>{'cc1@example.com', 'cc2@example.com'};
        requestWithCC.subject = 'Test Subject with CC';
        requestWithCC.body = 'This is a test email body with CC.';
        requestWithCC.recordId = testAccount.Id;
        requests.add(requestWithCC);

        AM_EmailSender.EmailRequest requestWithoutCC = new AM_EmailSender.EmailRequest();
        requestWithoutCC.toAddresses = new List<String>{'test2@example.com'};
        requestWithoutCC.subject = 'Test Subject without CC';
        requestWithoutCC.body = 'This is a test email body without CC.';
        requestWithoutCC.recordId = testAccount.Id;
        requests.add(requestWithoutCC);

        Test.startTest();
        List<List<String>> responses = AM_EmailSender.sendEmailWithCC(requests);
        Test.stopTest();

        Assert.areEqual(2, responses.size());
        Assert.areEqual('Email sent successfully', responses[0][0]);
        Assert.areEqual('Email sent successfully', responses[1][0]);
    }
    
    @IsTest
    static void testSendEmailWithCC_NoCC() {
        
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        List<String> toAddresses = new List<String>{'test2@example.com'};
        String subject = 'Test Subject Without CC';
        String body = 'This is a test email body without CC.';
        Id recordId = testAccount.Id;
        
        AM_EmailSender.EmailRequest emailRequest = new AM_EmailSender.EmailRequest();
        emailRequest.toAddresses = toAddresses;
        emailRequest.subject = subject;
        emailRequest.body = body;
        emailRequest.recordId = recordId;
        
        List<AM_EmailSender.EmailRequest> emailRequests = new List<AM_EmailSender.EmailRequest>{emailRequest};
        
        Test.startTest();
        List<List<String>> responses = AM_EmailSender.sendEmailWithCC(emailRequests);
        Test.stopTest();
        
        System.assertEquals(1, responses.size());
        System.assertEquals('Email sent successfully', responses[0][0]);
    }
    
    @isTest
    static void testSendEmailFailure() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        List<AM_EmailSender.EmailRequest> requests = new List<AM_EmailSender.EmailRequest>();
        
        AM_EmailSender.EmailRequest requestWithInvalidEmail = new AM_EmailSender.EmailRequest();
        requestWithInvalidEmail.toAddresses = new List<String>{'invalid-email'};
        requestWithInvalidEmail.subject = 'Test Subject with Invalid Email';
        requestWithInvalidEmail.body = 'This is a test email body with invalid email.';
        requestWithInvalidEmail.recordId = testAccount.Id;
        requests.add(requestWithInvalidEmail);
        
        try {
            Test.startTest();
            List<List<String>> responses = AM_EmailSender.sendEmailWithCC(requests);
            Test.stopTest();
        } catch (System.EmailException e) {
            Assert.areEqual(true,e.getMessage().contains('INVALID_EMAIL_ADDRESS'));
        }
    }
}