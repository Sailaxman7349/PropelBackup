/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 10-22-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public without sharing class AM_HourlyReportController {
    public List<Hourly_Progress_Report__c> parentRecords { get; set; }
    public Integer numberVal {get;set;}

    @AuraEnabled
    public static List<String> getParentRecordIds(String plantId, Date startDate, Date endDate) {
        try {
            
            // Query to get the parent record IDs based on the plantId and date range
            List<Hourly_Progress_Report__c> progressReports = [
                SELECT Id
                FROM Hourly_Progress_Report__c
                WHERE Plant_AMC_OMC__c = :plantId
                AND Date__c >= :startDate
                AND Date__c <= :endDate
            ];
            
            // Extracting the Ids from the list of records
            List<String> recordIds = new List<String>();
            for (Hourly_Progress_Report__c report : progressReports) {
                recordIds.add(report.Id);
            }
            
            return recordIds;
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving parent record IDs: ' + e.getMessage());
        }
    }
    
    public AM_HourlyReportController() {
        numberVal = 1;
        // Get the record IDs passed as parameters
        String recordIds = ApexPages.currentPage().getParameters().get('recordIds');

        // Split the recordIds into a list, handling null and empty cases
        List<String> ids = (recordIds != null) 
            ? recordIds.split(',') 
            : new List<String>();

        // Query parent records with related child records
        if (!ids.isEmpty()) {
            parentRecords = [
                SELECT Id, Date__c,Plant_AMC_OMC__r.Plant__r.Service_Region__c,
                Plant_AMC_OMC__r.Plant__r.Name,Plant_AMC_OMC__r.Plant__r.Plant_Type__c,Plant_AMC_OMC__r.Plant__r.Commissioned_Date__c,Plant_AMC_OMC__r.Plant__r.TPH_Plant_Capacity__c,Plant_AMC_OMC__r.Plant__r.Status_Of_Warranty__c,
                Plant_AMC_OMC__r.Plant__r.Plant_Address1__c,Plant_AMC_OMC__r.Plant__r.Plant_Address_2__c,Plant_AMC_OMC__r.Plant__r.Plant_Address_3__c, 
                       Month__c, Week__c,
                       (SELECT Id, Time_Slots__c, Active_Minutes__c, Inactive_Minutes__c, 
                               Plant_Status__c, Remarks__c FROM Hourly_Line_Item__r ORDER BY Time_Slots__c ASC )
                FROM Hourly_Progress_Report__c
                WHERE Id IN :ids ORDER BY Date__c ASC
            ];
        } else {
            parentRecords = new List<Hourly_Progress_Report__c>();
        }
    }
    @AuraEnabled
    public static void savePDF(String ids,String recordId,String startDate, String endDate) {
        try {
            PageReference pdf = Page.HouryProgressReportVF;
            pdf.getParameters().put('recordIds', ids);
            pdf.setRedirect(true);
            Blob body = Test.isRunningTest() ? Blob.valueOf('Test Body') : pdf.getContentAsPDF();
            String title = 'HourlyProgressReport';
            String pathOnClient = 'HourlyProgressReport.pdf';
            if (startDate != null && endDate != null) {
                Date sDate = date.valueOf(startDate);
                Date eDate = date.valueOf(endDate);
                title = sDate.format() + ' - ' + eDate.format() + ' - HourlyProgressReport';
                pathOnClient =  sDate.format() + ' - ' + eDate.format() + ' - HourlyProgressReport.pdf';
            }
            
            
            // Create and insert the ContentVersion
            ContentVersion fileToUpload = new ContentVersion();
            fileToUpload.Title = title;
            fileToUpload.PathOnClient = pathOnClient;
            fileToUpload.VersionData = body;
            insert fileToUpload;
            
            
            // Create the ContentDocumentLink
            ContentVersion orderContentVersion= [SELECT Id, Title, ContentDocumentId FROM ContentVersion
                                                 WHERE Id = :fileToUpload.Id LIMIT 1];
            ContentDocumentLink link = new ContentDocumentLink();
            link.ContentDocumentId = orderContentVersion.ContentDocumentId;
            link.LinkedEntityId = recordId; 
            insert link;
        } 
        
        catch (Exception ex) {
            System.debug('Exception: ' + ex);
            throw new AuraHandledException(ex.getMessage());
        }
    }
    public Integer getReportSize() {
        return parentRecords.size();
    }
    public Integer getNumber() {
        return numberVal;
    }
}