public without sharing class CaseClosureEmailHandler {
    @InvocableMethod
    public static void sendCaseClosureEmails(List<String> recordIds) {
        // Validate input
        if (recordIds == null || recordIds.isEmpty()) {
            return;
        }

        // Fetch related Case records
        List<Case> caseList = [
            SELECT Id, Contact.Name, Contact.Email, Contact.Id, Owner.Email, Complaint_Activity_Id__c
            FROM Case
            WHERE Id IN :recordIds
        ];

        if (caseList.isEmpty()) {
            return;
        }
		system.debug('recordIds'+recordIds);
        // Fetch the latest ContentVersion for the Cases
        List<Id> contentDocumentIds = new List<Id>();
        List<ContentVersion> contentVersions = [
            SELECT Id, Title, ContentDocumentId
            FROM ContentVersion
            WHERE FirstPublishLocationId IN :recordIds 
                AND PDF_Type__c = 'Service Visit Report'
            ORDER BY CreatedDate DESC LIMIT 1
        ];
        if(contentVersions.isEmpty()){
            return;
        }
        for (ContentVersion cv : contentVersions) {
            contentDocumentIds.add(cv.ContentDocumentId);
        }
		system.debug('contentDocumentIds'+contentDocumentIds);
        // Fetch the email template
        List<EmailTemplate> templates = [
            SELECT Id, Name, Body, Subject
            FROM EmailTemplate
            WHERE DeveloperName = 'Case_Closure'
            LIMIT 1
        ];

        String subject = templates[0].Subject;
        String body = templates[0].Body;

        // Personalize the email body and subject for the first Case (assumes 1:1 mapping)
        Case caseRecord = caseList[0];
        if (body.contains('{!$Record.Contact.Name}')) {
            body = body.replace('{!$Record.Contact.Name}', caseRecord.Contact.Name);
            body = body.replace('{!$Record.Complaint_Activity_Id__c}', caseRecord.Complaint_Activity_Id__c);
        }
        if (subject.contains('{!$Record.CaseNumber}')) {
            subject = subject.replace('{!$Record.CaseNumber}', caseRecord.Complaint_Activity_Id__c);
        }

        // Fetch file content for attachments
        List<Messaging.EmailFileAttachment> pdfAttachments = new List<Messaging.EmailFileAttachment>();
        if (!contentDocumentIds.isEmpty()) {
            List<ContentVersion> pdfContents = [
                SELECT Id, VersionData, ContentDocumentId, ContentDocument.Title
                FROM ContentVersion
                WHERE ContentDocumentId IN :contentDocumentIds
            ];

            Map<String, ContentVersion> contentVersionMap = new Map<String, ContentVersion>();
            for (ContentVersion pdfContent : pdfContents) {
                contentVersionMap.put(pdfContent.ContentDocumentId, pdfContent);
            }

            for (String contentDocumentId : contentDocumentIds) {
                ContentVersion pdfContent = contentVersionMap.get(contentDocumentId);
                if (pdfContent != null) {
                    Messaging.EmailFileAttachment pdfAttachment = new Messaging.EmailFileAttachment();
                    pdfAttachment.setFileName(pdfContent.ContentDocument.Title + '.pdf');
                    pdfAttachment.setBody(pdfContent.VersionData);
                    pdfAttachments.add(pdfAttachment);
                }
            }
        }

        // Prepare and send email
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new List<String> { caseRecord.Contact.Email });

        // Add owner email as CC
        if (caseRecord.Owner != null && caseRecord.Owner.Email != null) {
            email.setCcAddresses(new List<String> { caseRecord.Owner.Email });
        }

        email.setSubject(subject);
        email.setPlainTextBody(body);
        email.setFileAttachments(pdfAttachments);

        // Send email and log result
        Messaging.SendEmailResult[] sendResults = Messaging.sendEmail(new List<Messaging.SingleEmailMessage> { email });
        if (sendResults != null && !sendResults.isEmpty()) {
            System.debug('Email sent successfully: ' + sendResults[0].isSuccess());
        }
    }
}