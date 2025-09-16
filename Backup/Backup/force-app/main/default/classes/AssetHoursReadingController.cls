public with sharing class AssetHoursReadingController {
    
    @AuraEnabled(cacheable=true)
    public static HoursWrapper getHoursRecords(Id plantAmcOmcId, Integer month, Integer year){
        HoursWrapper wrapper = new HoursWrapper();
        List<Hours_Record__c> hoursRecords = new List<Hours_Record__c>();
        List<Hours_Reading__c> hoursReadings = new List<Hours_Reading__c>();
        
        Date currentPageStartDate = Date.newInstance(year, month, 1);
        Date currentPageLastDate = currentPageStartDate.addDays(Date.daysInMonth(currentPageStartDate.year(), currentPageStartDate.month()) - 1);

        hoursRecords = [SELECT Id, Name, Plant_AMC_OMC__r.Start_Date__c, Plant_AMC_OMC__r.End_Date__c, Cum_Till_Date_start__c, Plant_AMC_OMC__c, Asset__c, Asset__r.Machine_Model__c FROM Hours_Record__c WHERE Plant_AMC_OMC__c = :plantAmcOmcId];
        List<HeaderWarpper> hwList = new List<HeaderWarpper>();
        if(!hoursRecords.isEmpty()){
            
            for(Hours_Record__c hrec : hoursRecords){
                HeaderWarpper hw = new HeaderWarpper();
                hw.Id = hrec.Id;
                hw.assetId = hrec.Asset__c;
                hw.headerName = hrec.Asset__r.Machine_Model__c;
                hw.hoursRecord = hrec;
                hw.cumTillDateValueHeader = hrec.Cum_Till_Date_start__c;
                hwList.add(hw);
            }

            wrapper.headerValue = hwList;

            hoursReadings = [SELECT Id, Name, Hours_Record__c, Hours_Record__r.Plant_AMC_OMC__r.Active__c, Hours_Record__r.Asset__c, Date__c, Start__c, Stop__c, Hours__c, Cumulative_for_the_month_Initial__c, Cumulative_Till_Date_Initial__c, Cumulative_for_the_month__c, Cumulative_Till_Date__c FROM Hours_Reading__c WHERE Hours_Record__c IN :hoursRecords AND Month__c = :month AND Year__c = :year ORDER BY Date__c ASC];
            Integer hoursReadingForPrevious = [SELECT Id FROM Hours_Reading__c WHERE Hours_Record__c IN :hoursRecords AND Date__c < :currentPageStartDate].size();
            Integer hoursReadingForNext = [SELECT Id FROM Hours_Reading__c WHERE Hours_Record__c IN :hoursRecords AND Date__c > :currentPageLastDate].size();
            
            if(!hoursReadings.isEmpty()){
                
                for(Hours_Reading__c hr : hoursReadings){
                    Map<String, ColumValueWrapper> cwMap = new Map<String, ColumValueWrapper>();
                    ColumValueWrapper cw = new ColumValueWrapper();

                    Date readingDate = hr.Date__c;
                    String formattedDate = readingDate.day() + '/' + readingDate.month() + '/' + readingDate.year();

                    if(wrapper.readingValue.containsKey(formattedDate)){
                        cwMap = wrapper.readingValue.get(formattedDate);
                    }

                    cw.readingId = hr.Id;
                    cw.parentId = hr.Hours_Record__c;
                    cw.startValue = hr.Start__c;
                    cw.stopValue = hr.Stop__c;
                    cw.hourValue = hr.Hours__c;
                    cw.cumMonthValue = hr.Cumulative_for_the_month__c;
                    cw.cumTillDateValue = hr.Cumulative_Till_Date__c;
                    cw.cumTillDateValueInitial = hr.Cumulative_Till_Date_Initial__c;
                    cw.active = false;

                    if(hr.Hours_Record__r.Plant_AMC_OMC__r.Active__c == true){
                        cw.active = true;
                    }

                    cwMap.put(hr.Hours_Record__r.Asset__c, cw);
                    wrapper.readingValue.put(formattedDate, cwMap);
                }

                Map<String, ColumValueWrapper> firstDateReadingMap = new Map<String, ColumValueWrapper>();
                Date firstDate = hoursReadings[0].Date__c;
                String firstDateFormatted = firstDate.day() + '/' + firstDate.month() + '/' + firstDate.year();
                firstDateReadingMap = wrapper.readingValue.get(firstDateFormatted);

                for(HeaderWarpper h : wrapper.headerValue){
                    h.cumTillDateValueHeader = firstDateReadingMap.get(h.assetId).cumTillDateValueInitial;
                }

                wrapper.hasRecordInPrevious = hoursReadingForPrevious != 0 ? true : false;
                wrapper.hasRecordInNext = hoursReadingForNext != 0 ? true : false;
                wrapper.isSuccess = true;
                return wrapper;
            }
            else{
                wrapper.hasRecordInPrevious = hoursReadingForPrevious != 0 ? true : false;
                wrapper.hasRecordInNext = hoursReadingForNext != 0 ? true : false;
                wrapper.isSuccess = true;
                return wrapper;
            }
        }
        wrapper.isSuccess = false;
        return wrapper;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper createHoursReading(Id plantAmcOmcId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {

            List<Asset_AMCOMC_Remarks__c> remarksToCreate = new List<Asset_AMCOMC_Remarks__c>();
            Date readingDate;

            Schema.SObjectType objType = Asset_AMCOMC_Remarks__c.SObjectType;
            Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
            Schema.DescribeFieldResult fieldResult = objDescribe.fields.getMap().get('Major_maintenance_Picklist__c').getDescribe();
            List<Schema.PicklistEntry> picklistValues = fieldResult.getPicklistValues();

            List<Hours_Reading__c> hoursReadingToCreate = new List<Hours_Reading__c>();

            List<Hours_Record__c> hoursRecords = [SELECT Id, Asset__c, Plant_AMC_OMC__r.Start_Date__c, Plant_AMC_OMC__r.End_Date__c, Plant_AMC_OMC__r.Active__c, Cum_Till_Date_start__c, (SELECT Id, Date__c FROM Hours_Readings__r ORDER BY Date__c DESC) FROM Hours_Record__c WHERE Plant_AMC_OMC__c = :plantAmcOmcId];

            for(Hours_Record__c hr : hoursRecords){
                
                Hours_Reading__c hoursReading = new Hours_Reading__c();
                hoursReading.Hours_Record__c = hr.Id;
                hoursReading.Start__c = 0;
                hoursReading.Stop__c = 0;
                
                if(!hr.Hours_Readings__r.isEmpty()){
                    Date nextDate = hr.Hours_Readings__r.get(0).Date__c + 1;
                    if(nextDate <= hr.Plant_AMC_OMC__r.End_Date__c){
                        hoursReading.Date__c = nextDate;
                        readingDate = nextDate;
                    }
                    else{
                        wrapper.errorMsg = 'AMC & OMC Expired';
                        wrapper.isSuccess = false;
                        return wrapper;
                    }
                }
                else{
                    if(hr.Cum_Till_Date_start__c != null){
                        hoursReading.Date__c = hr.Plant_AMC_OMC__r.Start_Date__c;
                        readingDate = hr.Plant_AMC_OMC__r.Start_Date__c;
                    }
                    else{
                        wrapper.errorMsg = 'Cum Till Date is Empty. Can\'t create record';
                        wrapper.isSuccess = false;
                        return wrapper;
                    }
                }
                hoursReadingToCreate.add(hoursReading);

                if(hr.Asset__c != null){
                    Asset_AMCOMC_Remarks__c assetRemark = new Asset_AMCOMC_Remarks__c();
                    assetRemark.Asset__c = hr.Asset__c;
                    assetRemark.Plant_AMC_OMC__c = plantAmcOmcId;
                    assetRemark.Date__c = readingDate;
                    remarksToCreate.add(assetRemark);
                }

            }

            for(Schema.PicklistEntry picklistEntry : picklistValues){
                Asset_AMCOMC_Remarks__c picklistRemark = new Asset_AMCOMC_Remarks__c();
                picklistRemark.Major_maintenance_Picklist__c = picklistEntry.getValue();
                picklistRemark.Plant_AMC_OMC__c = plantAmcOmcId;
                picklistRemark.Date__c = readingDate;
                remarksToCreate.add(picklistRemark);
            }

            Insert hoursReadingToCreate;
            Insert remarksToCreate;
            wrapper.isSuccess = true;
            return wrapper;

        } 
        catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
        }
        return wrapper;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper updateHoursReading(List<Hours_Reading__c> hoursReadingToUpdate){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            Date earliestDate = hoursReadingToUpdate.get(0).Date__c;
            Set<Id> parentIds = new Set<Id>();
            Map<Id, Decimal> readingIdToHoursDiffMap = new Map<Id, Decimal>();
            Map<Id, Hours_Reading__c> hoursReadingToUpdateMap = new Map<Id, Hours_Reading__c>();
            
            for(Hours_Reading__c hr : hoursReadingToUpdate){
                parentIds.add(hr.Hours_Record__c);

                if(earliestDate > hr.Date__c){
                    earliestDate = hr.Date__c;
                }

                Decimal startReading = hr.Start__c;
                Decimal endReading = hr.Stop__c;
                Decimal diffInHoursLatest = endReading - startReading;
                readingIdToHoursDiffMap.put(hr.Id, diffInHoursLatest);

                hoursReadingToUpdateMap.put(hr.Id, hr);
            }

            List<Hours_Record__c> hoursRecords = [SELECT Id, Cum_Till_Date_start__c, (SELECT Id, Date__c, Start__c, Stop__c, Hours_Record__c, Hours__c, Month__c, Cumulative_for_the_month_Initial__c, Cumulative_Till_Date_Initial__c FROM Hours_Readings__r WHERE Date__c >= :earliestDate ORDER BY Date__c ASC) FROM Hours_Record__c WHERE Id IN :parentIds];
            List<Hours_Reading__c> toBeUpdate = new List<Hours_Reading__c>();
            Integer monthValue;

            for(Hours_Record__c hrParent : hoursRecords){
                Decimal diffInHours = 0;
                for(Hours_Reading__c hrChild : hrParent.Hours_Readings__r){
                    Hours_Reading__c recChild = new Hours_Reading__c();
                    recChild.Id = hrChild.Id;

                    if(hoursReadingToUpdateMap.containsKey(hrChild.Id)){
                        monthValue = hrChild.Date__c.month();
                        recChild.Start__c = hoursReadingToUpdateMap.get(hrChild.Id).Start__c;
                        recChild.Stop__c = hoursReadingToUpdateMap.get(hrChild.Id).Stop__c;
                        if(diffInHours != 0){
                            recChild.Cumulative_Till_Date_Initial__c = hrChild.Cumulative_Till_Date_Initial__c + diffInHours;
                            if(monthValue == hrChild.Month__c){
                                recChild.Cumulative_for_the_month_Initial__c = hrChild.Cumulative_for_the_month_Initial__c + diffInHours;
                            }
                        }

                        diffInHours = diffInHours + (readingIdToHoursDiffMap.get(hrChild.Id) - hrChild.Hours__c);
                    }
                    else{
                        recChild.Cumulative_Till_Date_Initial__c = hrChild.Cumulative_Till_Date_Initial__c + diffInHours;
                        if(monthValue == hrChild.Month__c){
                            recChild.Cumulative_for_the_month_Initial__c = hrChild.Cumulative_for_the_month_Initial__c + diffInHours;
                        }
                    }
                    toBeUpdate.add(recChild);
                }
            }

            update toBeUpdate;
            wrapper.isSuccess = true;
        } 
        catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
        }
        return wrapper;
    }

    public class HoursWrapper{
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Boolean hasRecordInPrevious;
        @AuraEnabled public Boolean hasRecordInNext;
        @AuraEnabled public List<HeaderWarpper> headerValue;
        @AuraEnabled public Map<String, Map<String, ColumValueWrapper>> readingValue;

        public HoursWrapper(){
            this.hasRecordInPrevious = false;
            this.hasRecordInNext = false;
            this.headerValue = new List<HeaderWarpper>();
            this.readingValue = new Map<String, Map<String, ColumValueWrapper>>();
        }
    }

    public class HeaderWarpper{
        @AuraEnabled public String Id;
        @AuraEnabled public String assetId;
        @AuraEnabled public String headerName;
        @AuraEnabled public Decimal cumTillDateValueHeader;
        @AuraEnabled public Hours_Record__c hoursRecord;

        public HeaderWarpper(){
            this.hoursRecord = new Hours_Record__c();
        }
    }

    public class ColumValueWrapper{
        @AuraEnabled public String readingId;
        @AuraEnabled public String parentId;
        @AuraEnabled public Boolean active;
        @AuraEnabled public Decimal startValue;
        @AuraEnabled public Decimal stopValue;
        @AuraEnabled public Decimal hourValue;
        @AuraEnabled public Decimal cumMonthValue;
        @AuraEnabled public Decimal cumTillDateValue;
        @AuraEnabled public Decimal cumTillDateValueInitial;
    }
}