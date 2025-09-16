public with sharing class AM_FormatRevoVfController {
    public Plant_AMC_OMC__c plantRecord {get; set;}
    public String startDate {get; set;}
    public String endDate {get; set;}
    public string amcOmcId {get; set;}
    public List<AM_FormatRevoPagesWrapper> dprPagesWrapperList {get; set;}

    public AM_FormatRevoVfController() {
        this.startDate = ApexPages.currentPage().getParameters().get('startDate');
        this.endDate = ApexPages.currentPage().getParameters().get('endDate');
        this.amcOmcId = ApexPages.currentPage().getParameters().get('amcOmcId');
        List<Plant_AMC_OMC__c> plantList = [SELECT Id, Plant__c, Plant__r.Plant_Country__c, Plant__r.Plant_State__c, Plant__r.Plant_District__c, Plant__r.Plant_City__c, Plant__r.Plant_Address1__c, Plant__r.Plant_Address_2__c, Plant__r.Plant_Address_3__c, Plant__r.Plant_Pincode__c, Plant__r.Name, Plant__r.Service_Region__c, Plant__r.TPH_Plant_Capacity__c, Plant__r.Plant_Type__c, Plant__r.Status_Of_Warranty__c, Plant__r.Commissioned_Date__c, Plant__r.Customer__r.Name  FROM Plant_AMC_OMC__c WHERE Id = :amcOmcId];
        this.plantRecord = plantList.get(0);

        Date startDate1;
        Date endDate1;

        if(this.startDate != null && this.endDate != null) {
            startDate1 = date.valueOf(this.startDate);
            endDate1 = date.valueOf(this.endDate);
        } 

        List<Tonnage_Details_Reading__c> tonnageDetails = [SELECT Id, Date__c, Tonnage_Details_Record__r.Name, Tonnage_Details_Record__r.Plant_AMC_OMC__c, Qty_for_the_day__c, Cum_for_the_month__c, Cum_till_date__c, Remarks__c FROM Tonnage_Details_Reading__c WHERE Date__c >= :startDate1 AND Date__c <= :endDate1 AND Tonnage_Details_Record__r.Plant_AMC_OMC__c = :this.amcOmcId ORDER BY Date__c ASC];
        Map<Date ,AM_FormatRevoPagesWrapper> dprPagesMap = new Map<Date ,AM_FormatRevoPagesWrapper>();

        for(Tonnage_Details_Reading__c td : tonnageDetails) {
            
            AM_FormatRevoPagesWrapper dprPagesWrapper; 

            if (dprPagesMap.containsKey(td.Date__c)) {
                dprPagesWrapper = dprPagesMap.get(td.Date__c);
            } else {
                dprPagesWrapper = new AM_FormatRevoPagesWrapper();
                system.debug('td.Date '+ td.Date__c);
                string formattedDate = td.Date__c.format();

                dprPagesWrapper.pdfDate = formattedDate;
                Integer monthNo = td.Date__c.month();
                String monthName = getMonthName(monthNo);
                Integer year = td.Date__c.year();
                dprPagesWrapper.month = monthName + ' - ' + year;

                Date firstDayOfYear = Date.newInstance(td.Date__c.year(), 1, 1);
                system.debug('firstDayOfYear '+ firstDayOfYear);

                Integer dayOfYear = firstDayOfYear.daysBetween(td.Date__c) + 1; 
                system.debug('dayOfYear '+ dayOfYear);

                Integer weekNumber = Math.ceil((Double) dayOfYear / 7).intValue();

                system.debug('weekNumber '+ weekNumber);
                dprPagesWrapper.week = weekNumber;
            }

            AM_FormatRevoPagesWrapper.TonnageDetailsWrapper tonnageWrapper1 = new AM_FormatRevoPagesWrapper.TonnageDetailsWrapper();
            
            tonnageWrapper1.description = td.Tonnage_Details_Record__r.Name;
            tonnageWrapper1.qtyForTheDay = td.Qty_for_the_day__c;
            tonnageWrapper1.cumForTheMonth = td.Cum_for_the_month__c;
            tonnageWrapper1.cumTillDate = td.Cum_till_date__c;
            tonnageWrapper1.remarks = td.Remarks__c;
            tonnageWrapper1.unit = 'MT';

            dprPagesWrapper.tonnageWrapper.add(tonnageWrapper1);
            dprPagesMap.put(td.Date__c, dprPagesWrapper);
        }

        Plant_AMC_OMC__c plantDetails = [SELECT Id, Plant__c, Plant__r.Name, Plant__r.Service_Region__c, Plant__r.TPH_Plant_Capacity__c, Plant__r.Plant_Type__c, Plant__r.Status_Of_Warranty__c, Plant__r.Commissioned_Date__c, Plant__r.Customer__r.Name FROM Plant_AMC_OMC__c WHERE Id = :amcOmcId LIMIT 1];

        List<Hours_Reading__c> hoursReadings = [SELECT Id, Date__c, Hours__c, Hours_Record__r.Asset__r.Machine_Model__c ,Cumulative_for_the_month__c, Cumulative_Till_Date__c, Remarks__c FROM Hours_Reading__c WHERE Date__c >= :startDate1 AND Date__c <= :endDate1 AND Hours_Record__r.Plant_AMC_OMC__c = :amcOmcId];
        for(Hours_Reading__c hr : hoursReadings) {
            AM_FormatRevoPagesWrapper dprPagesWrapper;

            if (dprPagesMap.containsKey(hr.Date__c)) {
                dprPagesWrapper = dprPagesMap.get(hr.Date__c);
            } else {
                dprPagesWrapper = new AM_FormatRevoPagesWrapper();
            }

            AM_FormatRevoPagesWrapper.HoursReadingsWrapper hoursWrapper1 = new AM_FormatRevoPagesWrapper.HoursReadingsWrapper();

            hoursWrapper1.description = hr.Hours_Record__r.Asset__r.Machine_Model__c;
            hoursWrapper1.remarks = hr.Remarks__c;
            hoursWrapper1.unit = 'HRS';
            hoursWrapper1.hmrForTheDay = hr.Hours__c;
            hoursWrapper1.cumHmrForTheMonth = hr.Cumulative_for_the_month__c;
            hoursWrapper1.cumHmrTillDate = hr.Cumulative_Till_Date__c;

            dprPagesWrapper.hoursWrapper.add(hoursWrapper1);
            dprPagesMap.put(hr.Date__c, dprPagesWrapper);
        }

        List<Asset_AMCOMC_Remarks__c> assetRemarks = [SELECT Id, Date__c, Asset__c, Asset__r.Machine_Model__c, Major_maintenance_Picklist__c, Remarks__c FROM Asset_AMCOMC_Remarks__c WHERE Date__c >= :startDate1 AND Date__c <= :endDate1 AND Plant_AMC_OMC__c = :amcOmcId AND Major_maintenance_Picklist__c != 'Constraints/Remarks' AND Major_maintenance_Picklist__c != 'Breakdown(if any)'];
        for(Asset_AMCOMC_Remarks__c ar : assetRemarks) {
            AM_FormatRevoPagesWrapper dprPagesWrapper;

            if (dprPagesMap.containsKey(ar.Date__c)) {
                dprPagesWrapper = dprPagesMap.get(ar.Date__c);
            } else {
                dprPagesWrapper = new AM_FormatRevoPagesWrapper();  
            }
            
            AM_FormatRevoPagesWrapper.RemarksWrapper remarksWrapper1 = new AM_FormatRevoPagesWrapper.RemarksWrapper();

            remarksWrapper1.name = ar.Asset__c != null ? ar.Asset__r.Machine_Model__c : ar.Major_maintenance_Picklist__c;
            remarksWrapper1.remarks = ar.Remarks__c;

            dprPagesWrapper.remarksWrapper.add(remarksWrapper1);
            dprPagesMap.put(ar.Date__c, dprPagesWrapper);
        }

        List<Asset_AMCOMC_Remarks__c> otherRemarks = [SELECT Id, Date__c, Remarks__c, Asset__r.Machine_Model__c, Major_maintenance_Picklist__c, Asset__c FROM Asset_AMCOMC_Remarks__c WHERE Major_maintenance_Picklist__c IN ('Constraints/Remarks', 'Breakdown(if any)') AND Date__c >= :startDate1 AND Date__c <= :endDate1 AND Plant_AMC_OMC__c = :amcOmcId];
        for(Asset_AMCOMC_Remarks__c ar : otherRemarks) {
            AM_FormatRevoPagesWrapper dprPagesWrapper;

            if (dprPagesMap.containsKey(ar.Date__c)) {
                dprPagesWrapper = dprPagesMap.get(ar.Date__c);
            } else {
                dprPagesWrapper = new AM_FormatRevoPagesWrapper();  
            }

            AM_FormatRevoPagesWrapper.OtherRemarksWrapper otherRemarksWrapper1 = new AM_FormatRevoPagesWrapper.OtherRemarksWrapper();

            otherRemarksWrapper1.name = ar.Major_maintenance_Picklist__c;
            otherRemarksWrapper1.remarks = ar.Remarks__c;

            dprPagesWrapper.otherRemarksWrapper.add(otherRemarksWrapper1);
            dprPagesMap.put(ar.Date__c, dprPagesWrapper);
        }

        for(Date date1 : dprPagesMap.keySet()) {
            AM_FormatRevoPagesWrapper dprPagesWrapper = dprPagesMap.get(date1);
            List<AM_FormatRevoPagesWrapper.TonnageDetailsWrapper> tonnageList = processTonnageData(dprPagesMap.get(date1).tonnageWrapper, Id.valueOf(this.amcOmcId), date1);
            List<AM_FormatRevoPagesWrapper.HoursReadingsWrapper> hoursList = dprPagesMap.get(date1).hoursWrapper;
            List<AM_FormatRevoPagesWrapper.RemarksWrapper> remarksList = dprPagesMap.get(date1).remarksWrapper;
            List<AM_FormatRevoPagesWrapper.OtherRemarksWrapper> otherRemarksList = dprPagesMap.get(date1).otherRemarksWrapper;

            dprPagesMap.get(date1).tonnageWrapper = tonnageList;
            dprPagesMap.get(date1).hoursWrapper = hoursList;
            dprPagesMap.get(date1).remarksWrapper = remarksList;
            dprPagesMap.get(date1).otherRemarksWrapper = otherRemarksList;
        }



        this.dprPagesWrapperList = new List<AM_FormatRevoPagesWrapper>(dprPagesMap.values());
        if (!this.dprPagesWrapperList.isEmpty()) {
            AM_FormatRevoPagesWrapper dprPagesWrapper = this.dprPagesWrapperList.get(this.dprPagesWrapperList.size() - 1);
            dprPagesWrapper.lastPage = true;  
        }
        
        System.debug('this.dprPagesWrapperList'+ this.dprPagesWrapperList);
    }
 
    public static String getMonthName(Integer month){
        String monthName = '';
        switch on month {
            when 1{
                monthName = 'January';
            }
            when 2{
                monthName = 'February';
            }
            when 3{
                monthName = 'March';
            }
            when 4{
                monthName = 'April';
            }
            when 5{
                monthName = 'May';
            }
            when 6{
                monthName = 'June';
            }
            when 7{
                monthName = 'July';
            }
            when 8{
                monthName = 'August';
            }
            when 9{
                monthName = 'September';
            }
            when 10{
                monthName = 'October';
            }
            when 11{
                monthName = 'November';
            }
            when 12{
                monthName = 'December';
            }
        }
        return monthName;
    }

    @AuraEnabled(cacheable=true)
    public static List<AM_FormatRevoPagesWrapper.TonnageDetailsWrapper> processTonnageData(List<AM_FormatRevoPagesWrapper.TonnageDetailsWrapper> data, Id amcOmcId, Date selectedDate) {
        List<AM_FormatRevoPagesWrapper.TonnageDetailsWrapper> tonnageDetailsWrapperList = data;

        Decimal total1StageQtyForTheDay = 0;
        Decimal total1StageCumForTheMonth = 0;
        Decimal total1StageCumTillDate = 0;

        Decimal total2StageQtyForTheDay = 0;
        Decimal total2StageCumForTheMonth = 0;
        Decimal total2StageCumTillDate = 0;

        Decimal total3StageQtyForTheDay = 0;
        Decimal total3StageCumForTheMonth = 0;
        Decimal total3StageCumTillDate = 0;


        for (AM_FormatRevoPagesWrapper.TonnageDetailsWrapper row : data) {
            if (row.description.contains('1 stage')) {
                total1StageQtyForTheDay += row.qtyForTheDay;
                total1StageCumForTheMonth += row.cumForTheMonth;
                total1StageCumTillDate += row.cumTillDate;
            } else if (row.description.contains('2 stage')) {
                total2StageQtyForTheDay += row.qtyForTheDay;
                total2StageCumForTheMonth += row.cumForTheMonth;
                total2StageCumTillDate += row.cumTillDate;
            } else if (row.description.contains('3 stage')) {
                total3StageQtyForTheDay += row.qtyForTheDay;
                total3StageCumForTheMonth += row.cumForTheMonth;
                total3StageCumTillDate += row.cumTillDate;
            }
        }

        Decimal grandTotalQtyForTheDay = total1StageQtyForTheDay + total2StageQtyForTheDay + total3StageQtyForTheDay;
        Decimal grandTotalCumForTheMonth = total1StageCumForTheMonth + total2StageCumForTheMonth + total3StageCumForTheMonth;
        Decimal grandTotalCumTillDate = total1StageCumTillDate + total2StageCumTillDate + total3StageCumTillDate;

        Hours_Reading__c hmrForTheDay = getEffectiveProductionRate(amcOmcId, selectedDate);

        Decimal effectiveProductionRateQtyForTheDay = 0;
        Decimal effectiveProductionRateCumForTheMonth = 0;
        Decimal effectiveProductionRateCumTillDate = 0;

        if (hmrForTheDay != null && hmrForTheDay.Hours__c > 0) {
            effectiveProductionRateQtyForTheDay = (grandTotalQtyForTheDay / hmrForTheDay.Hours__c).setScale(2);
        }

        if (hmrForTheDay != null && hmrForTheDay.Cumulative_for_the_month__c > 0) {
            effectiveProductionRateCumForTheMonth = (grandTotalCumForTheMonth / hmrForTheDay.Cumulative_for_the_month__c).setScale(2);
        }

        if (hmrForTheDay != null && hmrForTheDay.Cumulative_Till_Date__c > 0) {
            effectiveProductionRateCumTillDate = (grandTotalCumTillDate / hmrForTheDay.Cumulative_Till_Date__c).setScale(2);
        }

        

        AM_FormatRevoPagesWrapper.TonnageDetailsWrapper stage1 = new AM_FormatRevoPagesWrapper.TonnageDetailsWrapper();

            stage1.description = 'Total 1 Stage';
            stage1.unit = 'MT';
            stage1.qtyForTheDay = total1StageQtyForTheDay;
            stage1.cumForTheMonth = total1StageCumForTheMonth;
            stage1.cumTillDate = total1StageCumTillDate;
        
        tonnageDetailsWrapperList.add(stage1);

        AM_FormatRevoPagesWrapper.TonnageDetailsWrapper stage2 = new AM_FormatRevoPagesWrapper.TonnageDetailsWrapper();
            stage2.description = 'Total 2 Stage';
            stage2.unit = 'MT';
            stage2.qtyForTheDay = total2StageQtyForTheDay;
            stage2.cumForTheMonth = total2StageCumForTheMonth;
            stage2.cumTillDate = total2StageCumTillDate;

        tonnageDetailsWrapperList.add(stage2);

        AM_FormatRevoPagesWrapper.TonnageDetailsWrapper stage3 = new  AM_FormatRevoPagesWrapper.TonnageDetailsWrapper();
            stage3.description = 'Total 3 Stage';
            stage3.unit = 'MT';
            stage3.qtyForTheDay = total3StageQtyForTheDay;
            stage3.cumForTheMonth = total3StageCumForTheMonth;
            stage3.cumTillDate = total3StageCumTillDate;

        tonnageDetailsWrapperList.add(stage3);

        AM_FormatRevoPagesWrapper.TonnageDetailsWrapper grandTotal = new  AM_FormatRevoPagesWrapper.TonnageDetailsWrapper();
            grandTotal.description = 'Grand Total';
            grandTotal.unit = 'MT';
            grandTotal.qtyForTheDay = grandTotalQtyForTheDay;
            grandTotal.cumForTheMonth = grandTotalCumForTheMonth;
            grandTotal.cumTillDate = grandTotalCumTillDate;

        tonnageDetailsWrapperList.add(grandTotal);

        AM_FormatRevoPagesWrapper.TonnageDetailsWrapper effectiveProdRate = new  AM_FormatRevoPagesWrapper.TonnageDetailsWrapper();
            effectiveProdRate.description = 'Effective Production Rate';
            effectiveProdRate.unit = 'MTPH';
            effectiveProdRate.qtyForTheDay = effectiveProductionRateQtyForTheDay;
            effectiveProdRate.cumForTheMonth = effectiveProductionRateCumForTheMonth;
            effectiveProdRate.cumTillDate = effectiveProductionRateCumTillDate;
        tonnageDetailsWrapperList.add(effectiveProdRate);

        return tonnageDetailsWrapperList;
    }

    @AuraEnabled(cacheable=true)
    public static Hours_Reading__c getEffectiveProductionRate(Id amcOmcId, Date selectedDate) {
        try {
            Plant_AMC_OMC__c plantRecord = [
                SELECT Asset__c FROM Plant_AMC_OMC__c WHERE Id = :amcOmcId LIMIT 1
            ];
            system.debug('plantRecord: ' + plantRecord);

            if (plantRecord.Asset__c != null) {
                List<Hours_Reading__c> hoursRecords = [
                    SELECT Hours__c, Cumulative_for_the_month__c, Cumulative_Till_Date__c
                    FROM Hours_Reading__c 
                    WHERE Hours_Record__r.Asset__c = :plantRecord.Asset__c AND Date__c = :selectedDate
                    LIMIT 1
                ];
                system.debug('hoursRecords: ' + hoursRecords);


                if (!hoursRecords.isEmpty()) {
                    return hoursRecords[0];
                }
            }
            return null;

        } catch (Exception e) {
            throw new AuraHandledException('Error fetching hours Details: ' + e.getMessage());
        }
    }

}