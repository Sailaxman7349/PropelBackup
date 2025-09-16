public without sharing  class AM_TravelEventBuilder {
    public Boolean isInsert;
    public Boolean isUpdate;
    public Id loggedInUserId;
    public List<AM_Travel__c> oldTravelList {get;set;}
    public List<AM_Travel__c> newTravelList {get;set;}
    public Map<Id, AM_Travel__c> newTravelMap {get;set;}
    public Map<Id, AM_Travel__c> oldTravelMap {get;set;}
    public AM_TravelEventBuilder(Boolean isInsertParam,
                                 Boolean isUpdateParam,
                                 List<AM_Travel__c> oldTravelListParam,
                                 List<AM_Travel__c> newTravelListParam,
                                 Map<Id, AM_Travel__c> newTravelMapParam,
                                 Map<Id, AM_Travel__c> oldTravelMapParam) {
                this.isInsert = isInsertParam;
                this.isUpdate = isUpdateParam;
                this.oldTravelList = oldTravelListParam;
                this.newTravelList = newTravelListParam;
                this.newTravelMap = newTravelMapParam;
                this.oldTravelMap = oldTravelMapParam;
                this.loggedInUserId = UserInfo.getUserId();
    }
    public void onAfterInsert() {
        List<Event> events = new List<Event>();
        for(AM_Travel__c travel : this.newTravelList) {
            DateTime travelFromDateTime = travel.From_Date__c == NULL ? System.now() : travel.From_Date__c;
            DateTime travelToDateTime = travel.To_Date__c == NULL ? System.now() : travel.To_Date__c;
            system.debug('recordType ' + travel.RecordTypeId);
            Id serviceRecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Service');
            system.debug('serviceRecordTypeId '+serviceRecordTypeId);
            Id salesRecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c','Sales');
            system.debug('salesRecordTypeId '+salesRecordTypeId);
            
            if(travel.RecordTypeId == salesRecordTypeId){
                events.add(new Event(
                        StartDateTime = travelFromDateTime,
                        EndDateTime = travelToDateTime,
                        Subject =  travel.Activity_Category__c + ' ( ' + travel.Activity_Type__c + ' )',
                        Type = travel.Activity_Type__c,
                        OwnerId = travel.TravelUser__c,
                        Description = Constants.CompanyName + travel.Company_Name_Formula__c +
                                    '\n' + Constants.ContactName + travel.Contact_Name_Formula__c +
                                    '\n' + Constants.ContactNumber + travel.Contact_Number__c +
                                    '\n' + Constants.ContactEmail + travel.Contact_Email__c +
                                    '\n' + Constants.Opportunity + travel.Opportunity_Name__c+
                                    '\n' + Constants.Lead + travel.Lead_Name__c +
                                    '\n' + Constants.MainCategory + travel.Main_Category__c+
                                    '\n' + Constants.ActivityCategory + travel.Activity_Category__c +
                                    '\n' + Constants.ActivityPurpose + travel.Activity_Purpose__c +
                                    '\n' + Constants.ActivityType + travel.Activity_Type__c,
                        whatId = travel.Id,
                        IsReminderSet = true,
                        ReminderDateTime = travelFromDateTime - 1));
            } 
            else if(travel.RecordTypeId == serviceRecordTypeId ){
                String subjectText;
                if(travel.Call_Name_Purpose_of_Visit__c != Null){
                  subjectText = travel.Call_Type__c + ' ( ' + travel.Call_Name_Purpose_of_Visit__c + ' ) '; 
                }
                else{
                  subjectText = travel.Call_Type__c; 
                }
                events.add(new Event(
                        StartDateTime = travelFromDateTime,
                        EndDateTime = travelToDateTime,
                        Subject = subjectText ,
                        Type = travel.Activity_Type__c,
                        OwnerId = travel.TravelUser__c,
                        Description = Constants.CompanyName + travel.Company_Name_Formula__c +
                                    '\n' + Constants.ContactName + travel.Contact_Name_Formula__c +
                                    '\n' + Constants.ContactNumber + travel.Contact_Number__c +
                                    '\n' + Constants.ContactEmail + travel.Contact_Email__c +
                                    '\n' + Constants.Case_Number + travel.Case__r.CaseNumber +
                                    '\n' + Constants.CallType + travel.Call_Type__c +
                                    '\n' + Constants.CallName + travel.Call_Name_Purpose_of_Visit__c +
                                    '\n' + Constants.CallCode + travel.Call_Code__c,
                        whatId = travel.Id,
                        IsReminderSet = true,
                        ReminderDateTime = travelFromDateTime - 1));
           }
        }
        insert events;
    }
    public void onAfterUpdate() {
        //..Write down on After Update.
    }
}