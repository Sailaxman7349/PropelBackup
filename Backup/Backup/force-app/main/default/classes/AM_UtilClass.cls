public with sharing class AM_UtilClass {
    public static Attachment buildAttachment(String signatureBody, Id parentId){
        Attachment a = new Attachment();
        a.ParentId = parentId;
        a.Body = EncodingUtil.base64Decode(signatureBody);
        a.ContentType = 'image/png';
        a.Name = 'Signature';
        a.IsPrivate = False;
        
        return a;
    }
    
    public static Id saveVfAsPdf(String signatureId, Id parentId, String pageName, String pdfType, String pathName, String title){
        Case caseRec = [Select Id, Complaint_Activity_Id__c FROM Case Where Id = :parentId];
        
        Attachment signature = [SELECT Id, Name FROM Attachment WHERE Id = :signatureId];
        
        String imageURL = '/servlet/servlet.FileDownload?file=' + signature.Id;
        System.debug('Image URL: ' + imageURL);
        
        Blob pdfContent;
        PageReference pdfPage = new PageReference('/apex/' + pageName);
        pdfPage.getParameters().put('Id', parentId);
        pdfPage.getParameters().put('imageURL', imageURL);
        try {
            Blob body = Test.isRunningTest() ? Blob.valueOf('Test Body') : pdfPage.getContentAsPDF();
            List<Id> cdList = new List<Id>();
            List<ContentDocumentLink> cdLink = [SELECT Id, LinkedEntityId, ContentDocumentId, ShareType, Visibility FROM ContentDocumentLink Where LinkedEntityId = :parentId];
            for(ContentDocumentLink c: cdLink){
                cdList.add(c.ContentDocumentId);
            }
            List<ContentVersion> CvList = [SELECT Id, Title, PDF_Type__c, FirstPublishLocationId, ContentDocumentId FROM ContentVersion Where ContentDocumentId In :cdList AND PDF_Type__c = :pdfType];
            Integer version = CvList.size() + 1;
            ContentVersion fileToUpload = new ContentVersion();
            fileToUpload.FirstPublishLocationId = parentId;
            fileToUpload.PathOnClient = pathName;
            fileToUpload.VersionData = body;
            fileToUpload.PDF_Type__c = pdfType;
            if(CvList.size() >= 1){
                fileToUpload.Title = title +' - V' +version+ ' : ' + caseRec.Complaint_Activity_Id__c;
            }
            else{
                fileToUpload.Title = title +' - V1 : ' + caseRec.Complaint_Activity_Id__c;
            }
            insert fileToUpload;

            List<ContentVersion> contentDocuments = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :fileToUpload.Id];
            Case caseRec1 = [SELECT ID,OwnerId FROM Case Where Id = :parentId Limit 1];
            // Specify the user ID to share the file with
            Id specificUserId = caseRec1.ownerId; // Replace with the actual User ID
            system.debug('specificUserId'+specificUserId);
			system.debug('UserInfo.getUserId()'+UserInfo.getUserId());
            if(contentDocuments.size() > 0 && !Test.IsRunningtest() && UserInfo.getUserId() != specificUserId){
                ContentDocumentLink documentLink = new ContentDocumentLink();
                documentLink.ContentDocumentId = contentDocuments[0].contentDocumentId;
                documentLink.LinkedEntityId = specificUserId; // Share with the specific user
                documentLink.ShareType = 'C'; // 'C' for Collaborator (edit access)
                documentLink.Visibility = 'AllUsers'; // Visibility can be adjusted based on requirements

            insert documentLink;
            }
            
            return fileToUpload.Id;
        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
            return null;    
        }
    }
    
    @AuraEnabled
    public static Id generateAndSavePdf(Id caseId, String pageName, String title, String pathOnClient) {
        
        Case caseRec = [SELECT Id, Complaint_Activity_Id__c FROM Case WHERE Id = :caseId LIMIT 1];
        System.debug('Entering generateAndSavePdf method');
        
        Blob pdfContent;
        PageReference pdfPage = new PageReference('/apex/' + pageName); 
        pdfPage.getParameters().put('id', caseId);
        try{
            Blob body = Test.isRunningTest() ? Blob.valueOf('Test Body') : pdfPage.getContentAsPDF();
            
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = title;
            contentVersion.PathOnClient = pathOnClient;
            contentVersion.VersionData = body;
            contentVersion.IsMajorVersion = true;
            insert contentVersion;
            
            ContentDocumentLink link = new ContentDocumentLink();
            link.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1].ContentDocumentId;
            link.LinkedEntityId = caseId;
            insert link;
            
            return contentVersion.Id;
        }
        catch (Exception ex) {
            System.debug('Exception: ' + ex);
            return null;
        }        
    }
    
    public static EmailDetails getLatestDocument(String caseId, String emailTemplateName, String errorMessage, String pdfType){
        Set<String> contentdocumentsId = new Set<String>();
        EmailDetails em = new EmailDetails();
        try {
            List<EmailTemplate> template = [SELECT id,Name,Body,Subject from EmailTemplate where DeveloperName = :emailTemplateName];
            system.debug('caseId'+caseId);
            List<contentdocumentlink> caseContentdocumentlink =  [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :caseId Order By SystemModstamp Desc];
            system.debug('caseContentdocumentlink'+caseContentdocumentlink);
            Case caseRecord = [SELECT Id, AccountId, Contact.Name, Complaint_Activity_Id__c, Subject, Description, ContactEmail FROM Case WHERE Id = :caseId];
            
            if (caseRecord.ContactEmail == null) {
                em.errorMessage = 'Email address not found';
                return em;
            }
            
            if (caseContentdocumentlink.isEmpty()) {
                em.errorMessage = errorMessage;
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
                WHERE ContentDocumentId IN :contentDocumentIds AND PDF_Type__c = :pdfType ORDER BY CreatedDate DESC LIMIT 1
            ];
            system.debug('pdfContents' + pdfContents.size());
            
            if (!pdfContents.isEmpty()) {
                em.contentDocumentId = pdfContents[0].ContentDocumentId;  
            } else {
                em.errorMessage = 'No recent ' + pdfType + ' available';
                return em;
            }
            
            em.subject = template[0].Subject;
            // system.debug('em.subject' + em.subject);
            em.body = template[0].Body;
            system.debug('em.body' + em.body);
            
            em.body = em.body.contains(Constants.CaseContact) ? em.body.replace(Constants.CaseContact, em.contactName) : em.body;
            String complaintActivityId = ' ';
            if(caseRecord.Complaint_Activity_Id__c != null){
                complaintActivityId = caseRecord.Complaint_Activity_Id__c;
            }
            em.subject = em.subject.contains(Constants.CaseNumber) ? em.subject.replace(Constants.CaseNumber, complaintActivityId) : em.subject;
            em.subject = em.subject.contains(Constants.CaseContact) ? em.subject.replace(Constants.CaseContact, em.contactName) : em.subject;
            
            /*if (caseRecord.ContactEmail == null) {
throw new NullPointerException();
} else {
em.contactEmail = caseRecord.ContactEmail;
}*/
            
            return em;
            
        } catch(Exception e){
            system.debug('exception'+e);
            em.errorMessage = 'An unexpected error occurred: ' + e.getMessage();
            return null;
        }
    }

    
    public static EmailResponse sendEmailFromMobile(String caseId, String emailTemplateName, String errorMessage, String pdfType){
        
        EmailResponse response = new EmailResponse();
        EmailDetails em = new EmailDetails();
        try {
            List<EmailTemplate> template = [SELECT id,Name,Body,Subject from EmailTemplate where DeveloperName = :emailTemplateName];
            List<contentdocumentlink> caseContentdocumentlink =  [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :caseId Order By SystemModstamp Desc];
            Case caseRecord = [SELECT Id, AccountId, Contact.Name, Complaint_Activity_Id__c, Subject, Description, ContactEmail FROM Case WHERE Id = :caseId];
            
            if (caseRecord.ContactEmail == null) {
                response.isSuccess = false;
                response.errorMessage = 'Email address not found';
                return response;
            }
            
            if (caseContentdocumentlink.isEmpty()) {
                response.isSuccess = false;
                response.errorMessage = errorMessage;
                return response;
            }
            
            
            em.contactName = caseRecord.Contact.Name;
            em.contactEmail = caseRecord.ContactEmail;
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
            String complaintActivityId = ' ';
            if(caseRecord.Complaint_Activity_Id__c != null){
                complaintActivityId = caseRecord.Complaint_Activity_Id__c;
            }
            em.subject =em.subject.contains(Constants.CaseNumber) ? em.subject.replace(Constants.CaseNumber,complaintActivityId):em.subject ;
            em.subject =em.subject.contains(Constants.CaseContact) ? em.subject.replace(Constants.CaseContact,em.contactName):em.subject ;
            
            if (caseRecord.ContactEmail == null) {
                throw new NullPointerException();
            } else {
                em.contactEmail = caseRecord.ContactEmail;
            }        
            
            em.subject = em.subject.stripHtmlTags();
            em.body = em.body.stripHtmlTags();
            
            List<ContentVersion> pdfContents = [
                SELECT Id, VersionData, ContentDocumentId, ContentDocument.Title, PDF_Type__c
                FROM ContentVersion
                WHERE ContentDocumentId IN :em.contentDocumentIds AND PDF_Type__c = :pdfType ORDER BY CreatedDate DESC LIMIT 1
            ];
            system.debug('pdfContents'+pdfContents.size());
            List<Messaging.EmailFileAttachment> pdfAttachments = new List<Messaging.EmailFileAttachment>();
            
            Map<String, ContentVersion> contentVersionMap = new Map<String, ContentVersion>();
            for (ContentVersion pdfContent : pdfContents) {
                contentVersionMap.put(pdfContent.ContentDocumentId, pdfContent);
            }
            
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

    public static EmailResponse sendEmailFromMobileForJcAll(String caseId, String emailTemplateName, String errorMessage, String pdfTypePrimary, String pdfTypeSecondary, String pdfTypeTertiary){
        
        EmailResponse response = new EmailResponse();
        EmailDetails em = new EmailDetails();
        try {
            List<EmailTemplate> template = [SELECT id,Name,Body,Subject from EmailTemplate where DeveloperName = :emailTemplateName];
            List<contentdocumentlink> caseContentdocumentlink =  [Select id,Contentdocumentid from contentdocumentlink where linkedentityid= :caseId Order By SystemModstamp Desc];
            Case caseRecord = [SELECT Id, AccountId, Contact.Name, Complaint_Activity_Id__c, Subject, Description, ContactEmail FROM Case WHERE Id = :caseId];
            
            if (caseRecord.ContactEmail == null) {
                response.isSuccess = false;
                response.errorMessage = 'Email address not found';
                return response;
            }
            
            if (caseContentdocumentlink.isEmpty()) {
                response.isSuccess = false;
                response.errorMessage = errorMessage;
                return response;
            }
            
            
            em.contactName = caseRecord.Contact.Name;
            em.contactEmail = caseRecord.ContactEmail;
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
            String complaintActivityId = ' ';
            if(caseRecord.Complaint_Activity_Id__c != null){
                complaintActivityId = caseRecord.Complaint_Activity_Id__c;
            }
            em.subject =em.subject.contains(Constants.CaseNumber) ? em.subject.replace(Constants.CaseNumber,complaintActivityId):em.subject ;
            em.subject =em.subject.contains(Constants.CaseContact) ? em.subject.replace(Constants.CaseContact,em.contactName):em.subject ;
            em.contactEmail = caseRecord.ContactEmail;
            em.subject = em.subject.stripHtmlTags();
            em.body = em.body.stripHtmlTags();

            List<ContentVersion> pdfContentsPrimary = [
                SELECT Id, VersionData, ContentDocumentId, ContentDocument.Title, PDF_Type__c
                FROM ContentVersion
                WHERE ContentDocumentId IN :em.contentDocumentIds AND PDF_Type__c = :pdfTypePrimary ORDER BY CreatedDate DESC LIMIT 1
            ];

            List<ContentVersion> pdfContentsSecondary = [
                SELECT Id, VersionData, ContentDocumentId, ContentDocument.Title, PDF_Type__c
                FROM ContentVersion
                WHERE ContentDocumentId IN :em.contentDocumentIds AND PDF_Type__c = :pdfTypeSecondary ORDER BY CreatedDate DESC LIMIT 1
            ];

            List<ContentVersion> pdfContentsTertiary = [
                SELECT Id, VersionData, ContentDocumentId, ContentDocument.Title, PDF_Type__c
                FROM ContentVersion
                WHERE ContentDocumentId IN :em.contentDocumentIds AND PDF_Type__c = :pdfTypeTertiary ORDER BY CreatedDate DESC LIMIT 1
            ];

            List<Messaging.EmailFileAttachment> pdfAttachments = new List<Messaging.EmailFileAttachment>();
            Map<String, ContentVersion> contentVersionMap = new Map<String, ContentVersion>();

            if (!pdfContentsPrimary.isEmpty() || !pdfContentsSecondary.isEmpty() || !pdfContentsTertiary.isEmpty()) {
                if(!pdfContentsPrimary.isEmpty()){
                    contentVersionMap.put(pdfContentsPrimary[0].ContentDocumentId, pdfContentsPrimary[0]);
                }
                if(!pdfContentsSecondary.isEmpty()){
                    contentVersionMap.put(pdfContentsSecondary[0].ContentDocumentId, pdfContentsSecondary[0]);
                }
                if(!pdfContentsTertiary.isEmpty()){
                    contentVersionMap.put(pdfContentsTertiary[0].ContentDocumentId, pdfContentsTertiary[0]);
                }
            } 
            else {
                response.errorMessage = 'No recent pdfs available';
                return response;
            }
            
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

    public static SignUrlWrapper getAllSignUrlForJc(String caseId, String recordTypeName){
        SignUrlWrapper wrapper = new SignUrlWrapper();
        if(recordTypeName == 'Primary_Station'){
            wrapper.peSignUrl = getSignUrl(caseId, 'PeSignForPrimary');
            wrapper.qeSignUrl = getSignUrl(caseId, 'QeSignForPrimary');
            wrapper.seSignUrl = getSignUrl(caseId, 'SeSignForPrimary');
        }
        else if(recordTypeName == 'Secondary_Station'){
            wrapper.peSignUrl = getSignUrl(caseId, 'PeSignForSecondary');
            wrapper.qeSignUrl = getSignUrl(caseId, 'QeSignForSecondary');
            wrapper.seSignUrl = getSignUrl(caseId, 'SeSignForSecondary');
        }
        else if(recordTypeName == 'Tertiary_Station'){
            wrapper.peSignUrl = getSignUrl(caseId, 'PeSignForTertiary');
            wrapper.qeSignUrl = getSignUrl(caseId, 'QeSignForTertiary');
            wrapper.seSignUrl = getSignUrl(caseId, 'SeSignForTertiary');
        }
        return wrapper;
    }

    public static String getSignUrl(String caseId, String name){
        List<ContentVersion> cvList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE FirstPublishLocationId =: caseId AND Title = :name];
        String signUrl = null;
        if(!cvList.isEmpty() && cvList.size() > 0){
            signUrl = '/sfc/servlet.shepherd/version/download/' + cvList.get(0).Id;
        }
        return signUrl;
    }

    public static String uploadSignFileForJc(String imageURL, String name, String caseId) {
        try {
            List<String> imgParts = imageURL.split(',');
            Blob imageData = Test.isRunningTest() ? Blob.valueOf('Test Body') : EncodingUtil.base64Decode(imgParts[1]);
            system.debug(' image data '+ imageData);

            // Create and insert the ContentVersion
            ContentVersion fileToUpload = new ContentVersion();
            fileToUpload.PathOnClient = name + '.png';
            fileToUpload.Title = name;
            fileToUpload.VersionData = imageData;
            fileToUpload.FirstPublishLocationId = caseId;
            insert fileToUpload;
            
            
            // Create the ContentDocumentLink
            // ContentVersion orderContentVersion= [SELECT Id, Title, ContentDocumentId FROM ContentVersion
            //                                      WHERE Id = :fileToUpload.Id LIMIT 1];
            // ContentDocumentLink link = new ContentDocumentLink();
            // link.ContentDocumentId = orderContentVersion.ContentDocumentId;
            // link.LinkedEntityId = recordId; 
            // insert link;
            // system.debug('Link Id: ' + link.Id);
            // ContentDocumentLink insertedLink = [SELECT Id, ContentDocumentId FROM ContentDocumentLink WHERE Id = :link.Id];
            // system.debug('ContentDocumentId: ' + insertedLink.ContentDocumentId);
            
            return '/sfc/servlet.shepherd/version/download/' + fileToUpload.Id;
        } 
        
        catch (Exception ex) {
            System.debug('Exception: ' + ex);
            return null;    
        }
    }

    public static LWCServerCalloutWrapper deleteSignUrlForJc(String caseId, String signTitle){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            List<ContentVersion> cvList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE FirstPublishLocationId =: caseId AND Title = :signTitle];
            List<ContentDocument> cdList =  [SELECT Id FROM ContentDocument WHERE Id =: cvList.get(0).ContentDocumentId];
            wrapper.isSuccess = false;
            if(cdList.size() > 0 && !cdList.isEmpty()){
                delete cdList;
                wrapper.isSuccess = true;
            }
        } catch (Exception e) {
            System.debug('Error in upload : ' + e.getMessage());
            // throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }

    public static Id saveJcPdf(Id caseId, String peSign, String qeSign, String seSign, String recordTypeName, String headerName, String pageName, String pdfType, String pathName, String title){
        Case caseRec = [SELECT Id, Complaint_Activity_Id__c FROM Case WHERE Id = :caseId LIMIT 1];

        Blob pdfContent;
        PageReference pdfPage = new PageReference('/apex/' + pageName);
        pdfPage.getParameters().put('Id', caseId);
        pdfPage.getParameters().put('recordTypeName', recordTypeName);
        pdfPage.getParameters().put('headerName', headerName);
        pdfPage.getParameters().put('peSignUrl', peSign);
        pdfPage.getParameters().put('qeSignUrl', qeSign);
        pdfPage.getParameters().put('seSignUrl', seSign);
        try {
            Blob body = Test.isRunningTest() ? Blob.valueOf('Test Body') : pdfPage.getContentAsPDF();
            List<Id> cdList = new List<Id>();
            List<ContentDocumentLink> cdLink = [SELECT Id, LinkedEntityId, ContentDocumentId, ShareType, Visibility FROM ContentDocumentLink Where LinkedEntityId = :caseId];
            for(ContentDocumentLink c: cdLink){
                cdList.add(c.ContentDocumentId);
            }
            List<ContentVersion> CvList = [SELECT Id, Title, PDF_Type__c, FirstPublishLocationId, ContentDocumentId FROM ContentVersion Where ContentDocumentId In :cdList AND PDF_Type__c = :pdfType];
            Integer version = CvList.size() + 1;
            ContentVersion fileToUpload = new ContentVersion();
            fileToUpload.FirstPublishLocationId = caseId;
            fileToUpload.PathOnClient = pathName;
            fileToUpload.VersionData = body;
            fileToUpload.PDF_Type__c = pdfType;
            if(CvList.size() >= 1){
                fileToUpload.Title = title +' - V' +version+ ' : ' + caseRec.Complaint_Activity_Id__c;
            }
            else{
                fileToUpload.Title = title +' - V1 : ' + caseRec.Complaint_Activity_Id__c;
            }
            insert fileToUpload;
            return fileToUpload.Id;
        } catch (Exception ex) {
            System.debug('Exception: ' + ex);
            return null;    
        }
    }

    @AuraEnabled
    public static Id downloadPdfForJc(Id caseId, String recordTypeName, String headerName, String pageName, String title, String pathOnClient) {
        
        Case caseRec = [SELECT Id, Complaint_Activity_Id__c FROM Case WHERE Id = :caseId LIMIT 1];
        System.debug('Entering generateAndSavePdf method');
        
        Blob pdfContent;
        PageReference pdfPage = new PageReference('/apex/' + pageName); 
        pdfPage.getParameters().put('id', caseId);
        pdfPage.getParameters().put('recordTypeName', recordTypeName);
        pdfPage.getParameters().put('headerName', headerName);
        try{
            Blob body = Test.isRunningTest() ? Blob.valueOf('Test Body') : pdfPage.getContentAsPDF();
            
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = title;
            contentVersion.PathOnClient = pathOnClient;
            contentVersion.VersionData = body;
            contentVersion.IsMajorVersion = true;
            insert contentVersion;
            
            ContentDocumentLink link = new ContentDocumentLink();
            link.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1].ContentDocumentId;
            link.LinkedEntityId = caseId;
            insert link;
            
            return contentVersion.Id;
        }
        catch (Exception ex) {
            System.debug('Exception: ' + ex);
            return null;
        }        
    }
    
    public without sharing class EmailResponse {
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public String errorMessage;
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
        public String body;
        @AuraEnabled
        public List<String> contentDocumentIds; 
        @AuraEnabled 
        public String errorMessage;
    }

    public class SignUrlWrapper{
        @AuraEnabled public String peSignUrl;
        @AuraEnabled public String qeSignUrl;
        @AuraEnabled public String seSignUrl;
    }

    public static String getEndpoint(String metaDataLabel) {
        List<SAP_Endpoint__mdt> metadataRecords = [SELECT BaseURL__c FROM SAP_Endpoint__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].BaseURL__c;
        } else {
            return null;
        }
    }

    public static String getUserName(String metaDataLabel) {
        List<SAP_Endpoint__mdt> metadataRecords = [SELECT USERNAME__c FROM SAP_Endpoint__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].USERNAME__c;
        } else {
            return null;
        }
    }

    public static String getPassword(String metaDataLabel) {
        List<SAP_Endpoint__mdt> metadataRecords = [SELECT PASSWORD__c FROM SAP_Endpoint__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].PASSWORD__c;
        } else {
            return null;
        }
    }

}