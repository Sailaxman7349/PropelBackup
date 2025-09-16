public without sharing class AM_CaseEventBuilder {
	public Boolean isInsert;
    public Boolean isUpdate;
    public Id loggedInUserId;
    public List<Case> oldCaseList {get;set;}
    public List<Case> newCaseList {get;set;}
    public Map<Id, Case> newCaseMap {get;set;}
    public Map<Id, Case> oldCaseMap {get;set;}
    public AM_CaseEventBuilder(Boolean isInsertParam,
                                 Boolean isUpdateParam,
                                 List<Case> oldCaseListParam,
                                 List<Case> newCaseListParam,
                                 Map<Id, Case> newCaseMapParam,
                                 Map<Id, Case> oldCaseMapParam) {
                this.isInsert = isInsertParam;
                this.isUpdate = isUpdateParam;
                this.oldCaseList = oldCaseListParam;
                this.newCaseList = newCaseListParam;
                this.newCaseMap = newCaseMapParam;
                this.oldCaseMap = oldCaseMapParam;
                this.loggedInUserId = UserInfo.getUserId();
    }
    public void onAfterInsert() {
        List<Event> events = new List<Event>();
        for(Case C : this.newCaseList) {
            if(C.Activity_Description__c != 'Campaign') {
                continue;
            }
            String accountName;
            if(C.AccountId != null) {
                Account acc = [SELECT Name FROM Account WHERE Id = :C.AccountId LIMIT 1];
                accountName = acc.Name;
            }
            String plantName;
            String plantState;
            String plantCity;
            if(C.Plant__c != null){
                Plant__c p = [SELECT Name, Plant_State__c, Plant_City__c FROM Plant__c Where Customer__c = :C.AccountId Limit 1];
                plantName = p.Name;
                plantState = p.Plant_State__c;
                plantCity = p.Plant_City__c;                
            }
            DateTime CaseFromDateTime = C.Campaign_Start_Date__c == NULL ? System.now() :DateTime.newInstance(C.Campaign_Start_Date__c,Time.newInstance(0, 0, 0, 0));
            DateTime CaseToDateTime = C.Campaign_End_Date__c == NULL ? System.now() : DateTime.newInstance(C.Campaign_End_Date__c,Time.newInstance(23, 59, 59, 0));

            events.add(new Event(
                    StartDateTime = CaseFromDateTime,
                    EndDateTime = CaseToDateTime,
                	Subject =   accountName + ' '+ C.Activity_Description__c + ' ( ' + C.Activity_Code__c + ' )',
                	Type = C.Activity_Code__c,
                    OwnerId = C.OwnerId,
                    Description = 'A new campaign event is created.' +
                				'\n' + 'Complaint/Activity ID : ' + C.Complaint_Activity_Id__c +
                				'\n' + Constants.CompanyName + accountName +
                                '\n' + 'Activity : ' + C.Activity_Description__c ,
                	Location = plantName+' , '+plantCity+' , '+plantState,
                    whatId = C.Id,
                    IsReminderSet = true,
                    ReminderDateTime = CaseFromDateTime .addDays(-1)));

        }
        if (!events.isEmpty()) {
             system.debug('Events:'+ events);
        insert events;
        }
    }
}