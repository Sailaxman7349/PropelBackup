public without sharing  class QuotePDFController {
    @AuraEnabled
    public static QuoteDocument savePDF(String quoteId){
        try {
            PageReference pdf = Page.QuotePDF;
            pdf.getParameters().put('Id',quoteId);
            pdf.setRedirect(true);
            Blob body =  Test.isRunningTest() ? blob.valueOf('Test Body') : pdf.getContentAsPDF();
            
            QuoteDocument quoteDoc = new QuoteDocument();
            quoteDoc.Document = body;
            quoteDoc.QuoteId = quoteId;
            insert quoteDoc;
            
            return quoteDoc;
        } catch (Exception ex) {
            system.debug('Exception'+ex);
            return null;
        }
    }
    @AuraEnabled  
    public static EmailDetails getLatestDocumentForSendingAnEmail(String quoteId){
        Set<String> contentdocumentsId = new Set<String>();
        Set<String> primaryContentdocumentsId = new Set<String>();
        Set<String> productsId = new Set<String>();
        Set<String> productContentDocumentIds = new Set<String>();
        try{
            List<Quote> q = [SELECT Id, Name,QuoteNumber,OpportunityId,Contact.Name,Contact.Email  FROM Quote WHERE Id = :quoteId];
            List<EmailTemplate> template = [SELECT id,Name,Body,Subject from EmailTemplate where DeveloperName = :Constants.EmailTemplate];
            List<contentdocumentlink> quoteContentdocumentlink =  [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :quoteId Order By SystemModstamp Desc];
            List<Flowsheet__c> flowSheets = [SELECT Id FROM Flowsheet__c WHERE Opportunity__c =: q[0].OpportunityId];
            List<Layout__c> layouts = [SELECT Id FROM Layout__c WHERE Opportunity__c =: q[0].OpportunityId];
            List<QuoteLineItem> lineItems = [SELECT Id,Product2Id FROM QuoteLineItem WHERE QuoteId =:quoteId];
            
            for (QuoteLineItem qli : lineItems) {
                productsId.add(qli.Product2Id);
            }
            
            if(productsId.size() != 0){
                for(contentdocumentlink cdl : [Select id,Contentdocumentid from contentdocumentlink where linkedentityid IN :productsId]){
                    productContentDocumentIds.add(cdl.ContentDocumentId);
                }
            }
            
            if(flowSheets.size() != 0){
                for(contentdocumentlink cdl : [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :flowSheets[0].Id]){
                    contentdocumentsId.add(cdl.ContentDocumentId);
                }
            }
            
            if(layouts.size() != 0){
                for(contentdocumentlink cdl : [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :layouts[0].Id]){
                    contentdocumentsId.add(cdl.ContentDocumentId);
                }
            }
            
            for (ContentVersion cv :  [SELECT Id, ContentDocumentId, Primary__c FROM ContentVersion WHERE ContentDocumentId IN :contentdocumentsId AND Primary__c = true]){
                primaryContentdocumentsId.add(cv.ContentDocumentId);
            }
            List<ContentWorkspace> folderName = [SELECT Id, Name FROM ContentWorkspace WHERE Name =: Constants.QuoteAttachmentsFolderName];
            system.debug('folderName'+folderName);
            List<ContentDocument> quoteAttachmentFiles = new List<ContentDocument>();
            
            if(folderName.size() > 0){
                quoteAttachmentFiles = [SELECT Id, ParentId, Title FROM ContentDocument WHERE ParentId =: folderName.get(0).Id];
            }
            system.debug('quoteAttachmentFiles'+quoteAttachmentFiles);
            
            EmailDetails em = new EmailDetails();
            em.contactName = q[0].Contact.Name;
            em.contactEmail = q[0].Contact.Email;
            em.contentDocumentId = quoteContentdocumentlink[0].ContentDocumentId;
            em.subject = template[0].Subject;
            em.body = template[0].Body;
            List<String> contentDocumentIds = new List<String>(primaryContentdocumentsId);
            contentDocumentIds.add(quoteContentdocumentlink[0].ContentDocumentId);
            contentDocumentIds.addAll(productContentDocumentIds);
            em.contentDocumentIds = contentDocumentIds;
            for(ContentDocument pi : quoteAttachmentFiles){
                em.contentDocumentIds.add(pi.Id);
            }
            
            system.debug('em.contentDocumentIds'+em.contentDocumentIds);
            
            em.body =em.body.contains(Constants.QuoteContact) ? em.body.replace(Constants.QuoteContact,em.contactName ):em.body; 
            em.subject =em.subject.contains(Constants.QuoteNumber) ? em.subject.replace(Constants.QuoteNumber,q[0].QuoteNumber):em.subject ;
            em.subject =em.subject.contains(Constants.QuoteContact) ? em.subject.replace(Constants.QuoteContact,em.contactName):em.subject ;
            
            if (q[0].Contact.Email == null) {
                throw new NullPointerException();
            } else {
                em.contactEmail = q[0].Contact.Email;
            }
            
            return em;
            
        }catch(Exception e){
            system.debug('exception'+e);
            return null;
        }
        
    }
    
    @AuraEnabled
    public static Quote getQuoteDetails(String quoteId){
        List<Quote> quoteDetailsList = new List<Quote>();
        Quote quoteRecord = new Quote();
        try {
            quoteDetailsList = [SELECT Id, Status FROM Quote WHERE Id =: quoteId];
            if(!quoteDetailsList.isEmpty() && quoteDetailsList.size() > 0){
                quoteRecord = quoteDetailsList.get(0);
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return quoteRecord;
    }
    
    @AuraEnabled  
    public static Boolean sendingAnEmail(String quoteId){
        Set<String> contentdocumentsId = new Set<String>();
        Set<String> primaryContentdocumentsId = new Set<String>();
        Set<String> productsId = new Set<String>();
        Set<String> productContentDocumentIds = new Set<String>();
        try{
            List<Quote> q = [SELECT Id, Name,QuoteNumber,OpportunityId,Contact.Name,Contact.Email  FROM Quote WHERE Id = :quoteId];
            List<EmailTemplate> template = [SELECT id,Name,Body,Subject from EmailTemplate where DeveloperName = :Constants.EmailTemplate];
            List<contentdocumentlink> quoteContentdocumentlink =  [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :quoteId Order By SystemModstamp Desc];
            List<Flowsheet__c> flowSheets = [SELECT Id FROM Flowsheet__c WHERE Opportunity__c =: q[0].OpportunityId];
            List<Layout__c> layouts = [SELECT Id FROM Layout__c WHERE Opportunity__c =: q[0].OpportunityId];
            List<QuoteLineItem> lineItems = [SELECT Id,Product2Id FROM QuoteLineItem WHERE QuoteId =:quoteId];
            
            for (QuoteLineItem qli : lineItems) {
                productsId.add(qli.Product2Id);
            }
            
            if(productsId.size() != 0){
                for(contentdocumentlink cdl : [Select id,Contentdocumentid from contentdocumentlink where linkedentityid IN :productsId]){
                    productContentDocumentIds.add(cdl.ContentDocumentId);
                }
            }
            
            if(flowSheets.size() != 0){
                for(contentdocumentlink cdl : [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :flowSheets[0].Id]){
                    contentdocumentsId.add(cdl.ContentDocumentId);
                }
            }
            
            if(layouts.size() != 0){
                for(contentdocumentlink cdl : [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :layouts[0].Id]){
                    contentdocumentsId.add(cdl.ContentDocumentId);
                }
            }
            
            for (ContentVersion cv :  [SELECT Id, ContentDocumentId, Primary__c FROM ContentVersion WHERE ContentDocumentId IN :contentdocumentsId AND Primary__c = true]){
                primaryContentdocumentsId.add(cv.ContentDocumentId);
            }
            List<ContentWorkspace> folderName = [SELECT Id, Name FROM ContentWorkspace WHERE Name =: Constants.QuoteAttachmentsFolderName];
            system.debug('folderName'+folderName);
            List<ContentDocument> quoteAttachmentFiles = new List<ContentDocument>();
            
            if(folderName.size() > 0){
                quoteAttachmentFiles = [SELECT Id, ParentId, Title FROM ContentDocument WHERE ParentId =: folderName.get(0).Id];
            }
            system.debug('quoteAttachmentFiles'+quoteAttachmentFiles);
            
            EmailDetails em = new EmailDetails();
            em.contactName = q[0].Contact.Name;
            em.contactEmail = q[0].Contact.Email;
            em.contentDocumentId = quoteContentdocumentlink[0].ContentDocumentId;
            em.subject = template[0].Subject;
            em.body = template[0].Body;
            List<String> contentDocumentIds = new List<String>(primaryContentdocumentsId);
            contentDocumentIds.add(quoteContentdocumentlink[0].ContentDocumentId);
            contentDocumentIds.addAll(productContentDocumentIds);
            em.contentDocumentIds = contentDocumentIds;
            for(ContentDocument pi : quoteAttachmentFiles){
                em.contentDocumentIds.add(pi.Id);
            }
            
            system.debug('em.contentDocumentIds'+em.contentDocumentIds);
            
            em.body =em.body.contains(Constants.QuoteContact) ? em.body.replace(Constants.QuoteContact,em.contactName ):em.body; 
            em.subject =em.subject.contains(Constants.QuoteNumber) ? em.subject.replace(Constants.QuoteNumber,q[0].QuoteNumber):em.subject ;
            em.subject =em.subject.contains(Constants.QuoteContact) ? em.subject.replace(Constants.QuoteContact,em.contactName):em.subject ;
            
            if (q[0].Contact.Email == null) {
                throw new NullPointerException();
            } else {
                em.contactEmail = q[0].Contact.Email;
            }
            
            em.subject = em.subject.stripHtmlTags();
            em.body = em.body.stripHtmlTags();
            
            // Query all relevant ContentVersion records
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
            email.setWhatId(quoteId);
            
            email.setFileAttachments(pdfAttachments);
            
            Messaging.SendEmailResult[] sendResults = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
            System.debug('sendResults: ' + sendResults);
            if (sendResults != null && sendResults.size() > 0) {
                Messaging.SendEmailResult result = sendResults[0];
                return result.isSuccess();
            }
            
            // If no results or unexpected situation, consider it a failure
            return false;
        }catch(Exception e){
            system.debug('exception'+e);
            return false;
        }
        
    }
    
    @AuraEnabled
    public static string getQuoteStatus(String quoteId){
        try {
            List<Quote> quoteList = [SELECT Id,Status,Standard__c,Country__c,Discount__c,Export_Approval_Required__c,CurrencyIsoCode,Product_Vertical__c FROM Quote WHERE Id =:quoteId];
            Quote currentQuote = quoteList[0];
            if(currentQuote.Country__c == 'India'){
                List<Product_Discount__mdt> metaList = [SELECT Id,Category__c,Max__c,Min__c,Title__c FROM Product_Discount__mdt WHERE Category__c =:currentQuote.Product_Vertical__c AND Title__c = 'SALES MANAGER'];
                Product_Discount__mdt currentProductDiscount = metaList[0];
                
                if (currentQuote.Standard__c == true && currentQuote.Discount__c <= currentProductDiscount.Max__c) {
                    return Constants.noApproval;
                }else if (currentQuote.Status == Constants.pdfSent || currentQuote.Status == Constants.Accepted || currentQuote.Status == Constants.Denied) {
                    return  Constants.noApproval;
                }  else if (currentQuote.Standard__c == true && currentQuote.Discount__c > currentProductDiscount.Max__c && currentQuote.Status != Constants.discApproval) {
                    return Constants.discountAppproval;
                }else if (currentQuote.Standard__c == true && currentQuote.Discount__c > currentProductDiscount.Max__c && currentQuote.Status == Constants.discApproval ) {
                    return Constants.noApproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status != Constants.techApproval && currentQuote.Discount__c <= currentProductDiscount.Max__c) {
                    return Constants.technicalApproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.techApproval && currentQuote.Discount__c <= currentProductDiscount.Max__c) {
                    return Constants.noApproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.techApproval && currentQuote.Discount__c > currentProductDiscount.Max__c) {
                    return Constants.discountAppproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.discApproval && currentQuote.Discount__c > currentProductDiscount.Max__c) {
                    return Constants.noApproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status != Constants.techApproval && currentQuote.Discount__c > currentProductDiscount.Max__c) {
                    return Constants.technicalApproval;
                }else {
                    return null;
                }
            }else{
                if (currentQuote.Standard__c == true && currentQuote.Export_Approval_Required__c == false) {
                    return Constants.noApproval;
                }else if (currentQuote.Status == Constants.pdfSent || currentQuote.Status == Constants.Accepted || currentQuote.Status == Constants.Denied) {
                    return  Constants.noApproval;
                }  else if (currentQuote.Standard__c == true && currentQuote.Export_Approval_Required__c == true && currentQuote.Status != Constants.discApproval) {
                    return Constants.discountAppproval;
                }else if (currentQuote.Standard__c == true && currentQuote.Export_Approval_Required__c == true && currentQuote.Status == Constants.discApproval ) {
                    return Constants.noApproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status != Constants.techApproval && currentQuote.Export_Approval_Required__c == false) {
                    return Constants.technicalApproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.techApproval && currentQuote.Export_Approval_Required__c == false) {
                    return Constants.noApproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.techApproval && currentQuote.Export_Approval_Required__c == true) {
                    return Constants.discountAppproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.discApproval && currentQuote.Export_Approval_Required__c == true) {
                    return Constants.noApproval;
                } else if (currentQuote.Standard__c == false && currentQuote.Status != Constants.techApproval && currentQuote.Export_Approval_Required__c == true) {
                    return Constants.technicalApproval;
                }else {
                    return null;
                }
                
            }
            
        } catch (Exception e) {
            System.debug(e.getMessage()+'error');
            throw new AuraHandledException(e.getMessage());
        }
    }
    @InvocableMethod
    public static List<String> getQuoteStatusForFlow(List<String> quoteIds) {
        List<String> currentStatus = new List<String>();
        system.debug('quoteIds'+quoteIds);
        try {
            String status = null;
            List<Quote> quoteList = [SELECT Id, Standard__c,Country__c,Export_Approval_Required__c,CurrencyIsoCode, Status,Discount__c, Product_Vertical__c FROM Quote WHERE Id = :quoteIds];
            Quote currentQuote = quoteList[0];
            if(currentQuote.Country__c == 'India'){
                List<Product_Discount__mdt> metaList = [SELECT Id, Category__c, Max__c, Min__c, Title__c FROM Product_Discount__mdt WHERE Category__c = :currentQuote.Product_Vertical__c AND Title__c = 'SALES MANAGER'];
                Product_Discount__mdt currentProductDiscount = metaList[0];
                
                if (currentQuote.Standard__c == true && currentQuote.Discount__c <= currentProductDiscount.Max__c) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                }else if (currentQuote.Status == Constants.pdfSent || currentQuote.Status == Constants.Accepted || currentQuote.Status == Constants.Denied) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                } else if (currentQuote.Standard__c == true && currentQuote.Discount__c > currentProductDiscount.Max__c && currentQuote.Status != Constants.discApproval) {
                    status = Constants.discountAppproval;
                    currentStatus.add(status);
                }else if (currentQuote.Standard__c == true && currentQuote.Discount__c > currentProductDiscount.Max__c && currentQuote.Status == Constants.discApproval ) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                } else if (currentQuote.Standard__c == false && currentQuote.Status != Constants.techApproval && currentQuote.Discount__c <= currentProductDiscount.Max__c) {
                    status = Constants.technicalApproval;
                    currentStatus.add(status);
                } else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.techApproval && currentQuote.Discount__c <= currentProductDiscount.Max__c) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                } else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.techApproval && currentQuote.Discount__c > currentProductDiscount.Max__c) {
                    status = Constants.discountAppproval;
                    currentStatus.add(status);
                }else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.discApproval && currentQuote.Discount__c > currentProductDiscount.Max__c) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                } else if (currentQuote.Standard__c == false && currentQuote.Status != Constants.techApproval && currentQuote.Discount__c > currentProductDiscount.Max__c) {
                    status = Constants.technicalApproval;
                    currentStatus.add(status);
                }
                else {
                    status = null;
                }
            }else{
                if (currentQuote.Standard__c == true && currentQuote.Export_Approval_Required__c == false) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                }else if (currentQuote.Status == Constants.pdfSent || currentQuote.Status == Constants.Accepted || currentQuote.Status == Constants.Denied) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                } else if (currentQuote.Standard__c == true && currentQuote.Export_Approval_Required__c == true && currentQuote.Status != Constants.discApproval) {
                    status = Constants.discountAppproval;
                    currentStatus.add(status);
                }else if (currentQuote.Standard__c == true && currentQuote.Export_Approval_Required__c == true && currentQuote.Status == Constants.discApproval ) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                } else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.techApproval && currentQuote.Export_Approval_Required__c == false) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                } 
                 else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.techApproval && currentQuote.Export_Approval_Required__c == true) {
                    status = Constants.discountAppproval;
                    currentStatus.add(status);
                }else if (currentQuote.Standard__c == false && currentQuote.Status == Constants.discApproval && currentQuote.Export_Approval_Required__c == true) {
                    status = Constants.noApproval;
                    currentStatus.add(status);
                }
                else if (currentQuote.Standard__c == false && currentQuote.Status != Constants.techApproval && currentQuote.Export_Approval_Required__c == false) {
                    status = Constants.technicalApproval;
                    currentStatus.add(status);
                }else if (currentQuote.Standard__c == false && currentQuote.Status != Constants.techApproval && currentQuote.Export_Approval_Required__c == true) {
                    status = Constants.technicalApproval;
                    currentStatus.add(status);
                }
                else {
                    status = null;
                }
            }
            system.debug('currentStatus'+currentStatus);
            return currentStatus;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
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
        
    }
}