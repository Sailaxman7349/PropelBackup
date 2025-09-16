public with sharing class AM_TonnageReadingDownloadController {

    @AuraEnabled
    public static Id getTonnageDetails(Id amcOmcId, String startDate, String endDate) {

        List<HeaderWrapper> headerValueList = new List<HeaderWrapper>();
        Date sDate;
        Date eDate;

        if(startDate != null && endDate != null){
            sDate = date.valueOf(startDate);
            eDate = date.valueOf(endDate);
        }
    
        headerValueList.add(new HeaderWrapper('Date'));
        
        List<Plant_AMC_OMC__c> amcOmcRecord = [SELECT Name,Plant__r.Name, Plant__r.Customer__r.Name FROM Plant_AMC_OMC__c WHERE Id =: amcOmcId LIMIT 1];

        List<Tonnage_Details_Record__c> tonnageRecords = [SELECT Name,Cum_Till_Date_Start__c ,Plant_AMC_OMC__c FROM Tonnage_Details_Record__c WHERE Plant_AMC_OMC__c =: amcOmcId];
        for (Tonnage_Details_Record__c tonnageRecord : tonnageRecords) {
            headerValueList.add(new HeaderWrapper(tonnageRecord.Name));
            headerValueList.add(new HeaderWrapper(''));
            headerValueList.add(new HeaderWrapper(''));
        }

        headerValueList.add(new HeaderWrapper('Total 1 stage crushing'));
        headerValueList.add(new HeaderWrapper(''));
        headerValueList.add(new HeaderWrapper(''));

        headerValueList.add(new HeaderWrapper('Total 2 stage crushing'));
        headerValueList.add(new HeaderWrapper(''));
        headerValueList.add(new HeaderWrapper(''));

        headerValueList.add(new HeaderWrapper('Total 3 stage crushing'));
        headerValueList.add(new HeaderWrapper(''));
        headerValueList.add(new HeaderWrapper(''));

        headerValueList.add(new HeaderWrapper('Grand total crushing'));
        headerValueList.add(new HeaderWrapper(''));
        headerValueList.add(new HeaderWrapper(''));

        Integer headerCount = (headerValueList.size()-1 ) /3;

        List<SubHeaderWrapper> subHeaderValueList = new List<SubHeaderWrapper>();
        subHeaderValueList.add(new SubHeaderWrapper(''));

        for(Integer i=0;i<headerCount;i++){
            subHeaderValueList.add(new SubHeaderWrapper('Qty for the day'));
            subHeaderValueList.add(new SubHeaderWrapper('Cum for the month'));
            subHeaderValueList.add(new SubHeaderWrapper('Cum till date'));
        }

        TonnageWrapper wrapper = new TonnageWrapper();
        List<Tonnage_Details_Reading__c> tonnageReadings = new List<Tonnage_Details_Reading__c>();
        
        if(startDate != null && endDate != null){
            tonnageReadings = [SELECT Id, Date__c, Qty_for_the_day__c, Cum_for_the_month__c, Cum_Till_Date__c, Tonnage_Details_Record__r.Name FROM Tonnage_Details_Reading__c WHERE Date__c >=: sDate AND Date__c <=: eDate AND Tonnage_Details_Record__r.Plant_AMC_OMC__c =:amcOmcId ORDER BY Date__c ASC];
        } else {
            tonnageReadings = [SELECT Id, Date__c, Qty_for_the_day__c, Cum_for_the_month__c, Cum_Till_Date__c, Tonnage_Details_Record__r.Name FROM Tonnage_Details_Reading__c WHERE Tonnage_Details_Record__r.Plant_AMC_OMC__c =:amcOmcId ORDER BY Date__c ASC];
        }

        if(tonnageReadings.isEmpty()){
            system.debug('No data found');
        }

        if(!tonnageReadings.isEmpty()){

            Map<String, Map<String, ColumnValueWrapper>> dateWiseMap = new Map<String, Map<String, ColumnValueWrapper>>();
                
            for(Tonnage_Details_Reading__c tw : tonnageReadings){
                Date readingDate = tw.Date__c;
                String formattedDate = readingDate.day() + '/' + readingDate.month() + '/' + readingDate.year();

                Map<String, ColumnValueWrapper> cwMap = new Map<String, ColumnValueWrapper>();

                if (dateWiseMap.containsKey(formattedDate)) {
                    cwMap = dateWiseMap.get(formattedDate);
                }

                ColumnValueWrapper cw = new ColumnValueWrapper();
                cw.qtyForTheDay = tw.Qty_for_the_day__c;
                cw.cumMonthValue = tw.Cum_for_the_month__c;
                cw.cumTillDateValue = tw.Cum_Till_Date__c;

                cwMap.put(tw.Tonnage_Details_Record__r.Name, cw);
                dateWiseMap.put(formattedDate, cwMap);
            }

            for (String dateKey : dateWiseMap.keySet()) {
                Map<String, ColumnValueWrapper> dateCwMap = dateWiseMap.get(dateKey);

                
                Decimal totalQtyForTheDay1Stage = 0, totalCumMonth1Stage = 0, totalCumTillDate1Stage = 0;
                Decimal totalQtyForTheDay2Stage = 0, totalCumMonth2Stage = 0, totalCumTillDate2Stage = 0;
                Decimal totalQtyForTheDay3Stage = 0, totalCumMonth3Stage = 0, totalCumTillDate3Stage = 0;

                Decimal grandTotalQtyForTheDay = 0, grandTotalCumMonth = 0, grandTotalCumTillDate = 0;

                for (String key : dateCwMap.keySet()) {
                    ColumnValueWrapper cw = dateCwMap.get(key);

                    if (key.contains('1 stage')) {
                        totalQtyForTheDay1Stage += cw.qtyForTheDay;
                        totalCumMonth1Stage += cw.cumMonthValue;
                        totalCumTillDate1Stage += cw.cumTillDateValue;
                    } else if (key.contains('2 stage')) {
                        totalQtyForTheDay2Stage += cw.qtyForTheDay;
                        totalCumMonth2Stage += cw.cumMonthValue;
                        totalCumTillDate2Stage += cw.cumTillDateValue;
                    } else if (key.contains('3 stage')) {
                        totalQtyForTheDay3Stage += cw.qtyForTheDay;
                        totalCumMonth3Stage += cw.cumMonthValue;
                        totalCumTillDate3Stage += cw.cumTillDateValue;
                    }
                    
                    grandTotalQtyForTheDay += cw.qtyForTheDay;
                    grandTotalCumMonth += cw.cumMonthValue;
                    grandTotalCumTillDate += cw.cumTillDateValue;
                }

                ColumnValueWrapper total1StageWrapper = new ColumnValueWrapper();
                total1StageWrapper.qtyForTheDay = totalQtyForTheDay1Stage;
                total1StageWrapper.cumMonthValue = totalCumMonth1Stage;
                total1StageWrapper.cumTillDateValue = totalCumTillDate1Stage;

                ColumnValueWrapper total2StageWrapper = new ColumnValueWrapper();
                total2StageWrapper.qtyForTheDay = totalQtyForTheDay2Stage;
                total2StageWrapper.cumMonthValue = totalCumMonth2Stage;
                total2StageWrapper.cumTillDateValue = totalCumTillDate2Stage;

                ColumnValueWrapper total3StageWrapper = new ColumnValueWrapper();
                total3StageWrapper.qtyForTheDay = totalQtyForTheDay3Stage;
                total3StageWrapper.cumMonthValue = totalCumMonth3Stage;
                total3StageWrapper.cumTillDateValue = totalCumTillDate3Stage;

                ColumnValueWrapper grandTotalWrapper = new ColumnValueWrapper();
                grandTotalWrapper.qtyForTheDay = grandTotalQtyForTheDay;
                grandTotalWrapper.cumMonthValue = grandTotalCumMonth;
                grandTotalWrapper.cumTillDateValue = grandTotalCumTillDate;

                dateCwMap.put('Total 1 stage crushing', total1StageWrapper);
                dateCwMap.put('Total 2 stage crushing', total2StageWrapper);
                dateCwMap.put('Total 3 stage crushing', total3StageWrapper);
                dateCwMap.put('Grand total crushing', grandTotalWrapper);

                wrapper.readingValue.put(dateKey, dateCwMap);
            }

        }

        String finalStr ;
        String plantDetails;
        if(amcOmcRecord.size()> 0){
            plantDetails = 'Plant Name , ' + amcOmcRecord.get(0).Plant__r.Name + '\n' + 'Customer Name , '+ amcOmcRecord.get(0).Plant__r.Customer__r.Name + '\n' + '\n';
        }

        String mainHeader;
        Integer size = headerValueList.size(); 
        for(Integer i = 0; i < size; i++){
            HeaderWrapper tw = headerValueList[i];
   
            if(i == (size -1)){
                mainHeader += tw.headerName + '\n';
            } else if(i == 0) {
                mainHeader = tw.headerName + ',';
            } else {
                mainHeader += tw.headerName + ',';
            }
        }

        String subHeader;
        Integer subSize = subHeaderValueList.size();
        for(Integer i=0; i < subSize; i++){
            SubHeaderWrapper sw = subHeaderValueList[i];
            if(i == (subSize -1)){
                subHeader += sw.subHeaderName + '\n';
            } else if(i == 0) {
                subHeader = sw.subHeaderName + ',';
            } else {
                subHeader += sw.subHeaderName + ',';
            }
        }

        finalStr = plantDetails +  mainHeader + subHeader;

        for (String dateKey : wrapper.readingValue.keySet()) {
            Map<String, ColumnValueWrapper> dateCwMap = wrapper.readingValue.get(dateKey);

            String row = dateKey + ',';

            for (HeaderWrapper header : headerValueList) {
                String headerName = header.headerName;

                if (dateCwMap.containsKey(headerName)) {
                    ColumnValueWrapper cw = dateCwMap.get(headerName);
                    row += (cw.qtyForTheDay != null ? cw.qtyForTheDay : 0) + ',';
                    row += (cw.cumMonthValue != null ? cw.cumMonthValue : 0) + ',';
                    row += (cw.cumTillDateValue != null ? cw.cumTillDateValue : 0) + ',';
                } 
            }

            if (row.endsWith(',')) {
                row = row.left(row.length() - 1);
            }
            row += '\n';

            finalStr += row;
        }


        Blob csvBlob = Blob.valueOf(finalStr);
        
        String title;
        String pathOnClient;

        if(startDate != null && endDate != null){

            title = sDate.format() + ' - ' + eDate.format() + ' - Tonnage Details Report';
            pathOnClient =  sDate.format() + ' - ' + eDate.format() + ' - TonnageDetails.csv';
        } else {
            title = 'Tonnage Details Report';
            pathOnClient = 'TonnageDetails.csv';
        }

        if(!tonnageReadings.isEmpty()){
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = title;
            contentVersion.PathOnClient = pathOnClient;
            contentVersion.VersionData = csvBlob;
            contentVersion.FirstPublishLocationId = amcOmcId;
            insert contentVersion;

        return contentVersion.Id;
        } else {
            AuraHandledException ex = new AuraHandledException('No data found for the specified date range.');
            throw ex;
        }

    }


    public class HeaderWrapper {
        @AuraEnabled public String headerName;

        public HeaderWrapper(String headerName) {
            this.headerName = headerName;
        }
    }

    public class SubHeaderWrapper {
        @AuraEnabled public String subHeaderName;

        public SubHeaderWrapper(String subHeaderName) {
            this.subHeaderName = subHeaderName;
        }
    }

    public class ColumnValueWrapper {
        @AuraEnabled public Decimal qtyForTheDay;
        @AuraEnabled public Decimal cumMonthValue;
        @AuraEnabled public Decimal cumTillDateValue;
    }

    public class TonnageWrapper {
        @AuraEnabled public List<HeaderWrapper> headerValue;
        @AuraEnabled public Map<String, Map<String, ColumnValueWrapper>> readingValue;
        @AuraEnabled public List<SubHeaderWrapper> subHeaderValue;

        public TonnageWrapper(){
            this.headerValue = new List<HeaderWrapper>();
            this.readingValue = new Map<String, Map<String, ColumnValueWrapper>>();
            this.subHeaderValue = new List<SubHeaderWrapper>();
        }
    }

}