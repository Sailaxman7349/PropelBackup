public class AM_TrainingReportPDFEmailController {

@AuraEnabled  
public static EmailDetails getLatestDocumentForSendingAnEmail(String caseId){
        Set<String> contentdocumentsId = new Set<String>();
        EmailDetails em = new EmailDetails();
try {
    List<EmailTemplate> template = [SELECT id,Name,Body,Subject from EmailTemplate where DeveloperName = :Constants.caseEmailTemplate];
    system.debug('caseId'+caseId);
    List<contentdocumentlink> caseContentdocumentlink =  [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :caseId Order By SystemModstamp Desc];
    system.debug('caseContentdocumentlink'+caseContentdocumentlink);
    Case caseRecord = [SELECT Id, AccountId, Contact.Name, CaseNumber, Subject, Description, ContactEmail FROM Case WHERE Id = :caseId];
    
    if (caseRecord.ContactEmail == null) {
        em.errorMessage = 'Email address not found';
        return em;
    }
    
    if (caseContentdocumentlink.isEmpty()) {
        em.errorMessage = 'Training Report is not available';
        return em;
    }
    
    em.contactName = caseRecord.Contact.Name;
    em.contactEmail = caseRecord.ContactEmail;
    system.debug('em.contactEmail'+em.contactEmail);
    
     List<String> contentDocumentIds = new List<String>();
            for (ContentDocumentLink link : caseContentDocumentLink) {
                contentDocumentIds.add(link.ContentDocumentId);
            }
            system.debug('ContentDocumentIds: ' + contentDocumentIds);
    		List<ContentVersion> pdfContents = [
                SELECT Id, VersionData, ContentDocumentId, ContentDocument.Title, PDF_Type__c
                FROM ContentVersion
                WHERE ContentDocumentId IN :contentDocumentIds AND PDF_Type__c = 'Field Training Report' ORDER BY CreatedDate DESC LIMIT 1
            ];
            system.debug('pdfContents' + pdfContents.size());

            if (!pdfContents.isEmpty()) {
                em.contentDocumentId = pdfContents[0].ContentDocumentId;  
            } else {
                em.errorMessage = 'No recent Field Training Report available';
                return em;
            }
    //em.contentDocumentId = caseContentdocumentlink[0].ContentDocumentId;
    //system.debug('em.contentDocumentId'+em.contentDocumentId);
    em.subject = template[0].Subject;
    system.debug('em.subject'+em.subject);
    em.body = template[0].Body;
    system.debug('em.body'+em.body);
    
    /*List<String> contentDocumentIds = new List<String>();
    contentDocumentIds.add(caseContentdocumentlink[0].ContentDocumentId);
    system.debug('CDId:'+contentDocumentIds);
    em.contentDocumentIds = contentDocumentIds;
    system.debug('em.contentDocumentId'+em.contentDocumentId);*/
    em.body =em.body.contains(Constants.CaseContact) ? em.body.replace(Constants.CaseContact,em.contactName ):em.body; 
    em.subject =em.subject.contains(Constants.CaseNumber) ? em.subject.replace(Constants.CaseNumber,caseRecord.CaseNumber):em.subject ;
    em.subject =em.subject.contains(Constants.CaseContact) ? em.subject.replace(Constants.CaseContact,em.contactName):em.subject ;
        
        /*if (caseRecord.ContactEmail == null) {
            throw new NullPointerException();
        } else {
            em.contactEmail = caseRecord.ContactEmail;
        } */      
    return em;
    
} catch(Exception e){
    system.debug('exception'+e);
    em.errorMessage = 'An unexpected error occurred: ' + e.getMessage();
    return null;
}
}
public class EmailResponse {
    @AuraEnabled public Boolean isSuccess;
    @AuraEnabled public String errorMessage;
}

@AuraEnabled  
public static EmailResponse sendingAnEmailFromMobile(String caseId){
   
    EmailResponse response = new EmailResponse();
    EmailDetails em = new EmailDetails();
try {
    List<EmailTemplate> template = [SELECT id,Name,Body,Subject from EmailTemplate where DeveloperName = :Constants.caseEmailTemplate];
    List<contentdocumentlink> caseContentdocumentlink =  [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :caseId Order By SystemModstamp Desc];
    Case caseRecord = [SELECT Id, AccountId, Contact.Name, CaseNumber, Subject, Description, ContactEmail FROM Case WHERE Id = :caseId];
    
    if (caseRecord.ContactEmail == null) {
        response.isSuccess = false;
        response.errorMessage = 'Email address not found';
        return response;
    }

    if (caseContentdocumentlink.isEmpty()) {
        response.isSuccess = false;
        response.errorMessage = 'Training Report is not available';
        return response;
    }

    
    em.contactName = caseRecord.Contact.Name;
    em.contactEmail = caseRecord.ContactEmail;
    //em.contentDocumentId = caseContentdocumentlink[0].ContentDocumentId;
    em.subject = template[0].Subject;
    em.body = template[0].Body;     
    List<String> contentDocumentIds = new List<String>();
    for (ContentDocumentLink link : caseContentDocumentLink) {
                contentDocumentIds.add(link.ContentDocumentId);
            }
            system.debug('ContentDocumentIds: ' + contentDocumentIds);
        em.contentDocumentIds = contentDocumentIds;
    system.debug('em.contentDocumentId'+em.contentDocumentIds);
    em.body =em.body.contains(Constants.CaseContact) ? em.body.replace(Constants.CaseContact,em.contactName ):em.body; 
    em.subject =em.subject.contains(Constants.CaseNumber) ? em.subject.replace(Constants.CaseNumber,caseRecord.CaseNumber):em.subject ;
    em.subject =em.subject.contains(Constants.CaseContact) ? em.subject.replace(Constants.CaseContact,em.contactName):em.subject ;
        
        /*if (caseRecord.ContactEmail == null) {
            throw new NullPointerException();
        } else {
            em.contactEmail = caseRecord.ContactEmail;
        }*/        
        
        em.subject = em.subject.stripHtmlTags();
        em.body = em.body.stripHtmlTags();
        
        // Query all relevant ContentVersion records
        List<ContentVersion> pdfContents = [
            SELECT Id, VersionData, ContentDocumentId, ContentDocument.Title
            FROM ContentVersion
            WHERE ContentDocumentId IN :em.contentDocumentIds AND PDF_Type__c = 'Field Training Report' ORDER BY CreatedDate DESC LIMIT 1
        ];
        system.debug('pdfContents'+pdfContents.size());
        List<Messaging.EmailFileAttachment> pdfAttachments = new List<Messaging.EmailFileAttachment>();
        
        // Map ContentDocumentId to ContentVersion for easy reference
        Map<String, ContentVersion> contentVersionMap = new Map<String, ContentVersion>();
        for (ContentVersion pdfContent : pdfContents) {
            contentVersionMap.put(pdfContent.ContentDocumentId, pdfContent);
        }
        
        // Iterate over the provided ContentDocumentIds
        for (String contentDocumentId : em.contentDocumentIds) {
            // Retrieve ContentVersion from the map
            ContentVersion pdfContent = contentVersionMap.get(contentDocumentId);
            if (pdfContent != null) {
                Messaging.EmailFileAttachment pdfAttachment = new Messaging.EmailFileAttachment();
                pdfAttachment.setFileName(pdfContent.ContentDocument.Title + '.pdf');
                pdfAttachment.setBody(pdfContent.VersionData);
                pdfAttachments.add(pdfAttachment);
            }
        }
        
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        
        email.setToAddresses(new List<String>{em.contactEmail});
        email.setSubject(em.subject);
        email.setPlainTextBody(em.body);
        email.setWhatId(caseId);
        
        email.setFileAttachments(pdfAttachments);
        
        Messaging.SendEmailResult[] sendResults = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
        System.debug('sendResults: ' + sendResults);
        if (sendResults != null && sendResults.size() > 0 && sendResults[0].isSuccess()) {
            response.isSuccess = true;
        } else {
            response.isSuccess = false;
            response.errorMessage = 'Failed to send email';
        }
    }catch(Exception e){
        system.debug('exception'+e);
        response.isSuccess = false;
        response.errorMessage = 'An unexpected error occurred: ' + e.getMessage();
        
    }
    return response;
} 
public without sharing class EmailDetails{
    @AuraEnabled
    public string contactName;
    @AuraEnabled
    public string contactEmail;
    @AuraEnabled
    public string contentDocumentId ;
    @AuraEnabled
    public String subject ;
    @AuraEnabled
    public String body ;
    @AuraEnabled
    public List<String> contentDocumentIds; 
    @AuraEnabled 
    public String errorMessage;

    public EmailDetails(){
        this.contentDocumentIds = new List<String>();
    }
    
}

}