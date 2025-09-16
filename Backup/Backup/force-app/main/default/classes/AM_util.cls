public with sharing class AM_util {

    public static String getSalesOrg(String metaDataLabel) {
        List<Proforma_Invoice_SAP__mdt> metadataRecords = [SELECT Sales_Organization__c FROM Proforma_Invoice_SAP__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].Sales_Organization__c;
        } else {
            return null;
        }
    }

    public static String getSalesDocumentType(String metaDataLabel) {
        List<Proforma_Invoice_SAP__mdt> metadataRecords = [SELECT Sales_Document_Type__c FROM Proforma_Invoice_SAP__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].Sales_Document_Type__c;
        } else {
            return null;
        }
    }
    
    public static String getCountryCode(String metaDataLabel) {
        List<Country_Master__mdt> metadataRecords = [SELECT Country__c FROM Country_Master__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].Country__c;
        } else {
            return null;
        }
    }

    public static String getDivision(String metaDataLabel) {
        List<Proforma_Invoice_SAP__mdt> metadataRecords = [SELECT Division__c FROM Proforma_Invoice_SAP__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].Division__c;
        } else {
            return null;
        }
    }

    public static String getDistributionChannel(String metaDataLabel) {
        List<Proforma_Invoice_SAP__mdt> metadataRecords = [SELECT Distribution_Channel__c FROM Proforma_Invoice_SAP__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].Distribution_Channel__c;
        } else {
            return null;
        }
    }

    public static String getConditionType(String metaDataLabel) {
        List<Proforma_Invoice_SAP__mdt> metadataRecords = [SELECT Condition_Type__c FROM Proforma_Invoice_SAP__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].Condition_Type__c;
        } else {
            return null;
        }
    }

    public static String getSalesOffice(String metaDataLabel) {
        List<Proforma_Invoice_SAP__mdt> metadataRecords = [SELECT Sales_Office__c FROM Proforma_Invoice_SAP__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].Sales_Office__c;
        } else {
            return null;
        }
    }

    public static Id getCaseRecordTypeId(String objectName, String recordTypeName) {
        try {
            return [SELECT Id FROM RecordType WHERE SObjectType = :objectName AND DeveloperName = :recordTypeName LIMIT 1].Id;
        } catch (Exception e) {
            System.debug('Error fetching RecordTypeId: ' + e.getMessage());
            return null;
        }
    }
    
    public static String getRECON_ACCT(String metaDataLabel) {
        List<Reconciliation_Account__mdt> metadataRecords = [SELECT RECON_ACCT__c FROM Reconciliation_Account__mdt WHERE MasterLabel = :metaDataLabel LIMIT 1];
        if(metadataRecords != null && !metadataRecords.isEmpty()) {
            return metadataRecords[0].RECON_ACCT__c;
        } else {
            return null;
        }
    }

}