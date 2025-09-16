public with sharing class AM_RevoController {
    

    @AuraEnabled(cacheable=true)
    public static List<TonnageDetailsWrapper> getTonnageDetails(Id amcOmcId, Date selectedDate) {
        List<Tonnage_Details_Reading__c> tonnageRecords = [ SELECT Id, Qty_for_the_day__c, Cum_for_the_month__c, Cum_till_date__c, Tonnage_Details_Record__r.Name, Remarks__c
            FROM Tonnage_Details_Reading__c WHERE Tonnage_Details_Record__r.Plant_AMC_OMC__c = :amcOmcId AND Date__c = :selectedDate
        ];

        List<TonnageDetailsWrapper> tonnageWrapperList = new List<TonnageDetailsWrapper>();

        for (Tonnage_Details_Reading__c record : tonnageRecords) {
            String unit = 'MT'; 
            Boolean isRemarksEditable = true;

            tonnageWrapperList.add(new TonnageDetailsWrapper(record, unit, isRemarksEditable));
        }

        return tonnageWrapperList;
    }

    @AuraEnabled(cacheable=true)
    public static Hours_Reading__c getEffectiveProductionRate(Id amcOmcId, Date selectedDate) {
            Plant_AMC_OMC__c plantRecord = [ SELECT Asset__c FROM Plant_AMC_OMC__c WHERE Id = :amcOmcId LIMIT 1];
    
            if (plantRecord.Asset__c != null) {
                List<Hours_Reading__c> hoursRecords = [SELECT Hours__c, Cumulative_for_the_month__c, Cumulative_Till_Date__c FROM Hours_Reading__c WHERE Hours_Record__r.Asset__c = :plantRecord.Asset__c AND Date__c = :selectedDate LIMIT 1];
    
                if (!hoursRecords.isEmpty()) {
                    return hoursRecords[0]; 
                }
            }
            return null;

    }

    @AuraEnabled
    public static void updateTonnageDetails(List<Map<String, Object>> updatedRows) {
        List<Tonnage_Details_Reading__c> tonnageRecordsToUpdate = new List<Tonnage_Details_Reading__c>();
        
        for (Map<String, Object> updatedRow : updatedRows) {
            Id recordId = (Id) updatedRow.get('id');

            Tonnage_Details_Reading__c record = [SELECT Id, Qty_for_the_day__c, Remarks__c FROM Tonnage_Details_Reading__c WHERE Id = :recordId LIMIT 1];

            if (updatedRow.containsKey('remarks')) {
                record.Remarks__c = (String) updatedRow.get('remarks');
            }
            tonnageRecordsToUpdate.add(record);
        }

        if (!tonnageRecordsToUpdate.isEmpty()) {
            try {
                update tonnageRecordsToUpdate;
            } catch (DmlException e) {
                throw new AuraHandledException('Error updating Tonnage Details: ' + e.getMessage());
            }
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<HoursReadingsWrapper> getHoursReadings(Id amcOmcId, Date selectedDate) {
        List<Hours_Reading__c> hoursRecords = [
            SELECT Id, Hours__c, Cumulative_for_the_month__c, Cumulative_Till_Date__c, 
                   Hours_Record__r.Asset__r.Machine_Model__c, Remarks__c
            FROM Hours_Reading__c WHERE Hours_Record__r.Plant_AMC_OMC__c = :amcOmcId AND Date__c = :selectedDate
        ];

        List<HoursReadingsWrapper> hoursWrapperList = new List<HoursReadingsWrapper>();

        for (Hours_Reading__c record : hoursRecords) {
            String unit = 'Hrs.'; 
            hoursWrapperList.add(new HoursReadingsWrapper(record, unit));
        }

        return hoursWrapperList;
    }

    @AuraEnabled
    public static void updateHoursRemarks(List<Hours_Reading__c> hoursRemarksList) {
        if (hoursRemarksList != null && !hoursRemarksList.isEmpty()) {
            update hoursRemarksList;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<RemarksWrapper> getAmcOmcRemarks(Id amcOmcId, Date selectedDate) {
        List<Asset_AMCOMC_Remarks__c> amcOmcRemarks = [
            SELECT Id, Asset__c, Major_maintenance_Picklist__c, Remarks__c, Asset__r.Machine_Model__c
            FROM Asset_AMCOMC_Remarks__c WHERE Plant_AMC_OMC__c = :amcOmcId AND Date__c = :selectedDate AND Major_maintenance_Picklist__c != 'Constraints/Remarks' AND Major_maintenance_Picklist__c != 'Breakdown(if any)'
        ];

        List<RemarksWrapper> remarksWrapperList = new List<RemarksWrapper>();

        for (Asset_AMCOMC_Remarks__c record : amcOmcRemarks) {

            remarksWrapperList.add(new RemarksWrapper(record));
        }

        return remarksWrapperList;
    }

    @AuraEnabled(cacheable=true)
    public static List<RemarksWrapper> getOtherRemarks(Id amcOmcId, Date selectedDate) {
            List<Asset_AMCOMC_Remarks__c> otherRemarkRecords = [
                SELECT Id, Remarks__c, Asset__r.Machine_Model__c, Major_maintenance_Picklist__c, Asset__c
                FROM Asset_AMCOMC_Remarks__c
                WHERE Major_maintenance_Picklist__c IN ('Constraints/Remarks', 'Breakdown(if any)')
                AND Date__c = :selectedDate
                AND Plant_AMC_OMC__c = :amcOmcId
            ];
            List<RemarksWrapper> remarksWrapperList = new List<RemarksWrapper>();
            for (Asset_AMCOMC_Remarks__c record : otherRemarkRecords) {
                remarksWrapperList.add(new RemarksWrapper(record));
            }
            return remarksWrapperList;

    }

    @AuraEnabled
    public static void updateRemarks(List<Asset_AMCOMC_Remarks__c> remarksList) {
        if (remarksList != null && !remarksList.isEmpty()) {
            update remarksList;
        }
    }

    public class TonnageDetailsWrapper {
        @AuraEnabled public String id { get; set; }
        @AuraEnabled public String description { get; set; }
        @AuraEnabled public String unit { get; set; }
        @AuraEnabled public Decimal qtyForTheDay { get; set; }
        @AuraEnabled public Decimal cumForTheMonth { get; set; }
        @AuraEnabled public Decimal cumTillDate { get; set; }
        @AuraEnabled public String remarks { get; set; }
        @AuraEnabled public Boolean isRemarksEditable {get; set;}

        public TonnageDetailsWrapper(Tonnage_Details_Reading__c record, String unit,  Boolean isRemarksEditable) {
            this.id = record.Id;
            this.description = record.Tonnage_Details_Record__r.Name;
            this.unit = unit;
            this.qtyForTheDay = record.Qty_for_the_day__c;
            this.cumForTheMonth = record.Cum_for_the_month__c;
            this.cumTillDate = record.Cum_till_date__c;
            this.remarks = record.Remarks__c;
            this.isRemarksEditable = isRemarksEditable;

        }
    }

    public class HoursReadingsWrapper {
        @AuraEnabled public String id { get; set; }
        @AuraEnabled public String asset { get; set; }
        @AuraEnabled public String unit { get; set; }
        @AuraEnabled public Decimal hmrForTheDay { get; set; }
        @AuraEnabled public Decimal cumHmrForTheMonth { get; set; }
        @AuraEnabled public Decimal cumHmrTillDate { get; set; }
        @AuraEnabled public String remarks { get; set; }

        public HoursReadingsWrapper(Hours_Reading__c record, String unit) {
            this.id = record.Id;
            this.asset = record.Hours_Record__r.Asset__r.Machine_Model__c;
            this.unit = unit;
            this.hmrForTheDay = record.Hours__c;
            this.cumHmrForTheMonth = record.Cumulative_for_the_month__c;
            this.cumHmrTillDate = record.Cumulative_Till_Date__c;
            this.remarks = record.Remarks__c;
        }
    }

    public class RemarksWrapper {
        @AuraEnabled public String id { get; set; }
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public String remarks { get; set; }


        public RemarksWrapper(Asset_AMCOMC_Remarks__c record) {
            this.id = record.Id;
            this.Name = record.Asset__c != null ? record.Asset__r.Machine_Model__c : record.Major_maintenance_Picklist__c;
            this.remarks = record.Remarks__c;
        }
    }


}