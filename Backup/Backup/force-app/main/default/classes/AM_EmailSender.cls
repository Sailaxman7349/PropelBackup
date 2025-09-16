public class AM_EmailSender {
    
    @InvocableMethod(label='Send Email with CC')
    public static List<List<String>> sendEmailWithCC(List<EmailRequest> requests) {
        List<List<String>> responses = new List<List<String>>();
        
        for (EmailRequest req : requests) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setWhatId(req.recordId);
			mail.setSaveAsActivity(true); 
            
            //mail.setToAddresses(new String[] {req.toAddress});
            
            if (req.toAddresses != null && !req.toAddresses.isEmpty()) {
                mail.setToAddresses(req.toAddresses);
            }
            
            /*if (req.ccAddress != null) {
                mail.setCcAddresses(new String[] {req.ccAddress});
            }*/
            
            if (req.ccAddresses != null && !req.ccAddresses.isEmpty()) {
                mail.setCcAddresses(req.ccAddresses);
            }
            
            mail.setSubject(req.subject);
            mail.setHtmlBody(req.body); 
            
            Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
            
            if (results[0].isSuccess()) {
                responses.add(new List<String>{'Email sent successfully'});
            } else {
                responses.add(new List<String>{'Error sending email: ' + results[0].getErrors()[0].getMessage()});
            }
        }
        return responses;
    }
    public class EmailRequest {
        @InvocableVariable(required=true)
        public List<String> toAddresses;
    
        @InvocableVariable
        public List<String> ccAddresses;
    
        @InvocableVariable(required=true)
        public String subject;
        
        @InvocableVariable(required=true)
        public String body;
        
        @InvocableVariable(required=true)
        public Id recordId;
	}

}