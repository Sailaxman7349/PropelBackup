public with sharing class TonnageDetailsController {

    @AuraEnabled
    public static LWCServerCalloutWrapper updateCumulativeValues(List<Tonnage_Details_Reading__c> tonnageReadingToUpdate){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            Date earliestDate = tonnageReadingToUpdate.get(0).Date__c;
            Set<Id> parentIds = new Set<Id>();
            Map<Id, Decimal> readingIdToQtyDiffMap = new Map<Id, Decimal>();
            Map<Id, Tonnage_Details_Reading__c> tonnageReadingToUpdateMap = new Map<Id, Tonnage_Details_Reading__c>();
            
            for(Tonnage_Details_Reading__c tw : tonnageReadingToUpdate){
                parentIds.add(tw.Tonnage_Details_Record__c);

                if(earliestDate > tw.Date__c){
                    earliestDate = tw.Date__c;
                }
                readingIdToQtyDiffMap.put(tw.Id, tw.Qty_for_the_day__c);

                tonnageReadingToUpdateMap.put(tw.Id, tw);
            }

            List<Tonnage_Details_Record__c> tonnageRecords = [SELECT Id, Cum_Till_Date_Start__c, (SELECT Id, Date__c, Month__c,Qty_for_the_day__c, Cum_for_the_month__c, Cum_Till_Date__c, Cum_Till_Date_Initial__c,Cum_for_the_month_Initital__c, Tonnage_Details_Record__c FROM Tonnage_Details_Readings__r WHERE Date__c >= :earliestDate ORDER BY Date__c ASC) FROM Tonnage_Details_Record__c WHERE Id IN :parentIds];
            List<Tonnage_Details_Reading__c> toBeUpdate = new List<Tonnage_Details_Reading__c>();
            Decimal monthValue;

            for(Tonnage_Details_Record__c twParent : tonnageRecords){
                Decimal diffInQty = 0;
                for(Tonnage_Details_Reading__c twChild : twParent.Tonnage_Details_Readings__r){
                    Tonnage_Details_Reading__c recChild = new Tonnage_Details_Reading__c();
                    recChild.Id = twChild.Id;

                    if(tonnageReadingToUpdateMap.containsKey(twChild.Id)){
                        monthValue = twChild.Date__c.month();
                        recChild.Qty_for_the_day__c = tonnageReadingToUpdateMap.get(twChild.Id).Qty_for_the_day__c;

                        if(diffInQty != 0){
                            recChild.Cum_Till_Date_Initial__c = twChild.Cum_Till_Date_Initial__c + diffInQty;
                            if(monthValue == twChild.Month__c){
                                recChild.Cum_for_the_month_Initital__c = twChild.Cum_for_the_month_Initital__c + diffInQty;
                            }
                        }
                        
                        diffInQty = diffInQty + (readingIdToQtyDiffMap.get(twChild.Id) - twChild.Qty_for_the_day__c);
                    }
                    else{
                        recChild.Cum_Till_Date_Initial__c = twChild.Cum_Till_Date_Initial__c + diffInQty;
                        if(monthValue == twChild.Month__c){
                            recChild.Cum_for_the_month_Initital__c = twChild.Cum_for_the_month_Initital__c + diffInQty;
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

    
    @AuraEnabled(cacheable=true)
    public static TonnageWrapper getTonnageRecords(Id amcOmcId, Integer month, Integer year) {
        TonnageWrapper wrapper = new TonnageWrapper();

        List<Tonnage_Details_Record__c> tonnageRecords = new List<Tonnage_Details_Record__c>();
        List<Tonnage_Details_Reading__c> tonnageReadings = new List<Tonnage_Details_Reading__c>();
        List<String> tonnageRecordName = new List<String>();

        Date currentPageStartDate = Date.newInstance(year, month, 1);
        Date currentPageLastDate = currentPageStartDate.addDays(Date.daysInMonth(currentPageStartDate.year(), currentPageStartDate.month()) - 1);

        tonnageRecords = [SELECT Id, Name, Cum_Till_Date_Start__c, Plant_AMC_OMC__c FROM Tonnage_Details_Record__c WHERE Plant_AMC_OMC__c = :amcOmcId AND Name != 'Effective production rate' ];
        List<HeaderWrapper> twList = new List<HeaderWrapper>();

        if (!tonnageRecords.isEmpty()) {
            for(Tonnage_Details_Record__c twec : tonnageRecords){
                if(!tonnageRecordName.contains(twec.Name)){
                HeaderWrapper tw = new HeaderWrapper();
                tw.Id = twec.Id;
                tw.tonnageRecordId = twec.Id;
                tw.headerName = twec.Name;
                tw.tonnageRecord = twec;
                tw.cumTillDateValueHeader = twec.Cum_Till_Date_Start__c;
                twList.add(tw);
                tonnageRecordName.add(twec.Name);
                }
        }

        wrapper.headerValue = twList;

        tonnageReadings = [SELECT Id, Name, Tonnage_Details_Record__c, Cum_Till_Date_Initial__c, Tonnage_Details_Record__r.Name,Tonnage_Details_Record__r.Plant_AMC_OMC__r.Active__c, Date__c, Qty_for_the_day__c, Cum_for_the_month__c, Cum_Till_Date__c FROM Tonnage_Details_Reading__c WHERE Tonnage_Details_Record__c IN :tonnageRecords AND Month__c = :month AND Year__c = :year ORDER BY Date__c ASC];
        Integer tonnageReadingForPrevious = [SELECT Id FROM Tonnage_Details_Reading__c WHERE Tonnage_Details_Record__c IN :tonnageRecords AND Date__c < :currentPageStartDate].size();
        Integer tonnageReadingForNext = [SELECT Id FROM Tonnage_Details_Reading__c WHERE Tonnage_Details_Record__c IN :tonnageRecords AND Date__c > :currentPageLastDate].size();

        if(!tonnageReadings.isEmpty()){
                
            for(Tonnage_Details_Reading__c tw : tonnageReadings){
                Map<String, ColumnValueWrapper> cwMap = new  Map<String, ColumnValueWrapper>();
                ColumnValueWrapper cw = new ColumnValueWrapper();

                Date readingDate = tw.Date__c;
                String formattedDate = readingDate.day() + '/' + readingDate.month() + '/' + readingDate.year();

                if(wrapper.readingValue.containsKey(formattedDate)){
                    cwMap = wrapper.readingValue.get(formattedDate);
                }

                cw.readingId = tw.Id;
                cw.qtyForTheDay = tw.Qty_for_the_day__c;
                cw.cumMonthValue = tw.Cum_for_the_month__c;
                cw.cumTillDateValue = tw.Cum_Till_Date__c;
                cw.tonnageRecordId = tw.Tonnage_Details_Record__c;
                cw.cumTillDateValueInitial = tw.Cum_Till_Date_Initial__c;
                cw.active = false;

                if(tw.Tonnage_Details_Record__r.Plant_AMC_OMC__r.Active__c == true){
                    cw.active = true;
                }

                cwMap.put(tw.Tonnage_Details_Record__r.Name, cw);
                wrapper.readingValue.put(formattedDate, cwMap);
            }

            Map<String, ColumnValueWrapper> firstDateReadingMap = new Map<String, ColumnValueWrapper>();
            Date firstDate = tonnageReadings[0].Date__c;

            String firstDateFormatted = firstDate.day() + '/' + firstDate.month() + '/' + firstDate.year();
            System.debug(firstDateFormatted + 'firstDateFormatted');
            system.debug(wrapper.readingValue + 'wrapper.readingValue');
            firstDateReadingMap = wrapper.readingValue.get(firstDateFormatted);

            System.debug(firstDateReadingMap + 'firstDateReadingMap');

            system.debug(wrapper.headerValue + 'wrapper.headerValue');
            for(HeaderWrapper h : wrapper.headerValue){
                h.cumTillDateValueHeader = firstDateReadingMap.get(h.headerName).cumTillDateValueInitial;
            }

            wrapper.hasRecordInPrevious = tonnageReadingForPrevious != 0 ? true : false;
            wrapper.hasRecordInNext = tonnageReadingForNext != 0 ? true : false;
            wrapper.isSuccess = true;
            return wrapper;
        } else{
            wrapper.hasRecordInPrevious = tonnageReadingForPrevious != 0 ? true : false;
            wrapper.hasRecordInNext = tonnageReadingForNext != 0 ? true : false;
            wrapper.isSuccess = true;
            return wrapper;
        }
    }
    wrapper.isSuccess = false;
    return wrapper;
        
    }


    @AuraEnabled
    public static LWCServerCalloutWrapper createTonnageReading(Id amcOmcId) {
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            List<Tonnage_Details_Reading__c> tonnageReadingToCreate = new List<Tonnage_Details_Reading__c>();

            List<Tonnage_Details_Record__c> tonnageRecords = [
                SELECT Id, Plant_AMC_OMC__r.Start_Date__c, Plant_AMC_OMC__r.End_Date__c, Cum_Till_Date_start__c, (SELECT Id, Date__c FROM Tonnage_Details_Readings__r ORDER BY Date__c DESC) 
                FROM Tonnage_Details_Record__c 
                WHERE Plant_AMC_OMC__c = :amcOmcId
            ];

            for (Tonnage_Details_Record__c tr : tonnageRecords) {
                Tonnage_Details_Reading__c tonnageReading = new Tonnage_Details_Reading__c();
                tonnageReading.Tonnage_Details_Record__c = tr.Id;
                tonnageReading.Qty_for_the_day__c = 0;

                if(!tr.Tonnage_Details_Readings__r.isEmpty()){
                    Date startDate = tr.Tonnage_Details_Readings__r.get(0).Date__c + 1;
                    if(startDate <= tr.Plant_AMC_OMC__r.End_Date__c){
                        tonnageReading.Date__c = startDate;
                    }
                    else{
                        wrapper.errorMsg = 'AMC & OMC Expired';
                        wrapper.isSuccess = false;
                        return wrapper;
                    }
                }
                else{
                    if(tr.Cum_Till_Date_start__c != null){
                        tonnageReading.Date__c = tr.Plant_AMC_OMC__r.Start_Date__c;
                    } else{
                        wrapper.errorMsg = 'Cum Till Date is Empty. Can\'t create record';
                        wrapper.isSuccess = false;
                        return wrapper;
                    }
                }
                tonnageReadingToCreate.add(tonnageReading);
            }
            insert tonnageReadingToCreate;
            wrapper.isSuccess = true;
            return wrapper;
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
        }
        return wrapper;
    }


    public class TonnageWrapper {
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Boolean hasRecordInPrevious;
        @AuraEnabled public Boolean hasRecordInNext;
        @AuraEnabled public List<HeaderWrapper> headerValue;
        @AuraEnabled public Map<String, Map<String, ColumnValueWrapper>> readingValue;

        public TonnageWrapper(){
            this.hasRecordInPrevious = false;
            this.hasRecordInNext = false;
            this.headerValue = new List<HeaderWrapper>();
            this.readingValue = new Map<String, Map<String, ColumnValueWrapper>>();
        }
    }

    public class HeaderWrapper {
        @AuraEnabled public String Id;
        @AuraEnabled public String tonnageRecordId;
        @AuraEnabled public String headerName;
        @AuraEnabled public Decimal cumTillDateValueHeader;
        @AuraEnabled public Tonnage_Details_Record__c tonnageRecord;

        public HeaderWrapper() {
            this.tonnageRecord = new Tonnage_Details_Record__c();
        }
    }

    public class ColumnValueWrapper {
        @AuraEnabled public String readingId;
        @AuraEnabled public Boolean active;
        @AuraEnabled public String tonnageRecordId;
        @AuraEnabled public Decimal qtyForTheDay;
        @AuraEnabled public Decimal cumMonthValue;
        @AuraEnabled public Decimal cumTillDateValue;
        @AuraEnabled public Decimal cumTillDateValueInitial;

    }

}