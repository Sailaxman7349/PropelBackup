public without sharing  class AM_ProformaPDFController {
    @AuraEnabled
    public static ContentDocumentLink savePDF(String orderId) {
        try {
            system.debug('orderId'+orderId);
            PageReference pdf = Page.AM_ProformaPDF;
            pdf.getParameters().put('id', orderId);
            pdf.setRedirect(true);
            Blob body = Test.isRunningTest() ? Blob.valueOf('Test Body') : pdf.getContentAsPDF();
            
            // Create and insert the ContentVersion
            ContentVersion fileToUpload = new ContentVersion();
            fileToUpload.PathOnClient = Constants.ProformaPDF;
            fileToUpload.Title = Constants.ProformaInvoice;
            fileToUpload.VersionData = body;
            insert fileToUpload;
            
            
            // Create the ContentDocumentLink
            ContentVersion orderContentVersion= [SELECT Id, Title, ContentDocumentId FROM ContentVersion
                                                 WHERE Id = :fileToUpload.Id LIMIT 1];
            ContentDocumentLink link = new ContentDocumentLink();
            link.ContentDocumentId = orderContentVersion.ContentDocumentId;
            link.LinkedEntityId = orderId; 
            insert link;
            system.debug('Link Id: ' + link.Id);
            ContentDocumentLink insertedLink = [SELECT Id, ContentDocumentId FROM ContentDocumentLink WHERE Id = :link.Id];
            system.debug('ContentDocumentId: ' + insertedLink.ContentDocumentId);
            
            return link;
        } 
        
        catch (Exception ex) {
            System.debug('Exception: ' + ex);
            return null;    
        }
    }
    
    
    @AuraEnabled  
    public static EmailDetails getLatestDocumentForSendingAnEmail(String orderId){
        
        system.debug('OrderId:'+ orderId);
        
        try{
            List<Order> orderList = [
                SELECT Id, OrderNumber, AccountId, Account.Name, Contact__r.Name, Contact__r.Email
                FROM Order
                WHERE Id = :orderId
            ];
            
            system.debug('OrderList:' + orderList);
            
            List<EmailTemplate> template = [SELECT Id, Name, Body, Subject FROM EmailTemplate WHERE DeveloperName = :Constants.OrderEmailTemplate];
            
            system.debug('Email Template List:'+ template);
            
            List<ContentDocumentLink> contentDocumentLinks = [
                SELECT Id, ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :orderId
                ORDER BY SystemModstamp DESC
            ];

            List<ContentWorkspace> folderName = [SELECT Id, Name FROM ContentWorkspace WHERE Name =: Constants.PiAttachmentsFolderName];
            List<ContentDocument> piAttachmentFiles = new List<ContentDocument>();
            
            if(!folderName.isEmpty() && folderName.size() > 0){
                piAttachmentFiles = [SELECT Id, ParentId, Title FROM ContentDocument WHERE ParentId =: folderName.get(0).Id];
            }
            
            System.debug('ContentDocumentLink:' +contentDocumentLinks);
            System.debug('piAttachmentFiles : ' + piAttachmentFiles);
            
            EmailDetails em = new EmailDetails();
            
            em.contactName = orderList[0].Contact__r.Name;
            em.contactEmail = orderList[0].Contact__r.Email;
            
            if (!contentDocumentLinks.isEmpty() || !piAttachmentFiles.isEmpty() && piAttachmentFiles.size() > 0) {
                // em.contentDocumentId = contentDocumentLinks[0].ContentDocumentId;
                em.contentDocumentIds.add(contentDocumentLinks[0].ContentDocumentId);
                
                for(ContentDocument pi : piAttachmentFiles){
                    em.contentDocumentIds.add(pi.Id);
                }
            } 
            else {
                system.debug('No ContentDocumentLinks found for orderId: ' + orderId);
            }
            
            system.debug('Contact Name:'+ em.contactName);
            system.debug('contactEmail:'+ em.contactEmail);
            
            if (!template.isEmpty()) {
                em.subject = template[0].Subject;
                em.body = template[0].Body;
                
                if (em.body.contains(Constants.OrderContact)) {
                    em.body = em.body.replace(Constants.OrderContact, em.contactName);
                }
                system.debug('em.subject'+em.subject);
                
                if (em.subject.contains(Constants.OrderNumber)) {
                    em.subject = em.subject.replace(Constants.OrderNumber, orderList[0].OrderNumber);
                }
                
                if (em.subject.contains(Constants.OrderContact)) {
                    em.subject = em.subject.replace(Constants.OrderContact, em.contactName);
                }
            }
            
            if (em.contactEmail == null) {
                throw new NullPointerException();
            }
            system.debug('EmailDetails: '+em);
            return em;
        } catch(Exception e){
            System.debug('Exception: ' + e);
            return null;
        }
    }

    @AuraEnabled  
    public static boolean sendingAnEmail(String orderId){
        
        system.debug('OrderId:'+ orderId);
        
        try{
            List<Order> orderList = [
                SELECT Id, OrderNumber, AccountId, Account.Name, Contact__r.Name, Contact__r.Email
                FROM Order
                WHERE Id = :orderId
            ];
            
            system.debug('OrderList:' + orderList);
            
            List<EmailTemplate> template = [SELECT Id, Name, Body, Subject FROM EmailTemplate WHERE DeveloperName = :Constants.OrderEmailTemplate];
            
            system.debug('Email Template List:'+ template);
            
            List<ContentDocumentLink> contentDocumentLinks = [
                SELECT Id, ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :orderId
                ORDER BY SystemModstamp DESC
            ];

            List<ContentWorkspace> folderName = [SELECT Id, Name FROM ContentWorkspace WHERE Name =: Constants.PiAttachmentsFolderName];
            List<ContentDocument> piAttachmentFiles = new List<ContentDocument>();
            
            if(!folderName.isEmpty() && folderName.size() > 0){
                piAttachmentFiles = [SELECT Id, ParentId, Title FROM ContentDocument WHERE ParentId =: folderName.get(0).Id];
            }
            
            System.debug('ContentDocumentLink:' +contentDocumentLinks);
            System.debug('piAttachmentFiles : ' + piAttachmentFiles);
            
            EmailDetails em = new EmailDetails();
            
            em.contactName = orderList[0].Contact__r.Name;
            em.contactEmail = orderList[0].Contact__r.Email;
            
            if (!contentDocumentLinks.isEmpty() || !piAttachmentFiles.isEmpty() && piAttachmentFiles.size() > 0) {
                // em.contentDocumentId = contentDocumentLinks[0].ContentDocumentId;
                em.contentDocumentIds.add(contentDocumentLinks[0].ContentDocumentId);
                
                for(ContentDocument pi : piAttachmentFiles){
                    em.contentDocumentIds.add(pi.Id);
                }
            } 
            else {
                system.debug('No ContentDocumentLinks found for orderId: ' + orderId);
            }
            
            system.debug('Contact Name:'+ em.contactName);
            system.debug('contactEmail:'+ em.contactEmail);
            
            if (!template.isEmpty()) {
                em.subject = template[0].Subject;
                em.body = template[0].Body;
                
                if (em.body.contains(Constants.OrderContact)) {
                    em.body = em.body.replace(Constants.OrderContact, em.contactName);
                }
                system.debug('em.subject'+em.subject);
                
                if (em.subject.contains(Constants.OrderNumber)) {
                    em.subject = em.subject.replace(Constants.OrderNumber, orderList[0].OrderNumber);
                }
                
                if (em.subject.contains(Constants.OrderContact)) {
                    em.subject = em.subject.replace(Constants.OrderContact, em.contactName);
                }
            }
            
            if (em.contactEmail == null) {
                throw new NullPointerException();
            }
            em.subject = em.subject.stripHtmlTags();
            em.body = em.body.stripHtmlTags();
            List<ContentVersion> pdfContents = [
                SELECT Id, VersionData, ContentDocumentId, ContentDocument.Title
                FROM ContentVersion
                WHERE ContentDocumentId IN :em.contentDocumentIds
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
            
            email.setFileAttachments(pdfAttachments);
            
            Messaging.SendEmailResult[] sendResults = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
            System.debug('sendResults: ' + sendResults);
            if (sendResults != null && sendResults.size() > 0) {
                Messaging.SendEmailResult result = sendResults[0];
                return result.isSuccess();
            }
            
            // If no results or unexpected situation, consider it a failure
            return false;
        } catch(Exception e){
            System.debug('Exception: ' + e);
            return false;
        }
    }

    @AuraEnabled
    public static Order getOrderDetails(String orderId){
        List<Order> orderDetailsList = new List<Order>();
        Order orderRecord = new Order();
        try {
            orderDetailsList = [SELECT Id, Approval_Status__c FROM Order WHERE Id =: orderId];
            if(!orderDetailsList.isEmpty() && orderDetailsList.size() > 0){
                orderRecord = orderDetailsList.get(0);
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return orderRecord;
    }
    
    
    
    public without sharing class EmailDetails{
        @AuraEnabled
        public String contactName;
        @AuraEnabled
        public String contactEmail;
        // @AuraEnabled
        // public String contentDocumentId;
        @AuraEnabled
        public List<String> contentDocumentIds;
        @AuraEnabled
        public String subject;
        @AuraEnabled
        public String body;

        public EmailDetails(){
            this.contentDocumentIds = new List<String>();
        }
    }
}