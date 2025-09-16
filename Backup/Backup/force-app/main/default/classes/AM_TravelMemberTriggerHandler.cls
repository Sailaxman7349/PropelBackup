public without sharing  class AM_TravelMemberTriggerHandler {
    public Boolean isInsert;
    public Boolean isUpdate;
	public Boolean isDelete;
    public Id loggedInUserId;
    public List<AM_TravelMember__c> oldTravelMemberList {get;set;}
    public List<AM_TravelMember__c> newTravelMemberList {get;set;}
    public Map<Id, AM_TravelMember__c> newTravelMemberMap {get;set;}
    public Map<Id, AM_TravelMember__c> oldTravelMemberMap {get;set;}
    public AM_TravelMemCreateTrvlBuilder travelMemCreateTravelBuilder {get;set;}
    public AM_TravelMemberTriggerHandler(Boolean isInsertParam,
            Boolean isUpdateParam,
            List<AM_TravelMember__c> oldTravelMemberListParam,
            List<AM_TravelMember__c> newTravelMemberListParam,
            Map<Id, AM_TravelMember__c> newTravelMemberMapParam,
            Map<Id, AM_TravelMember__c> oldTravelMemberMapParam) {
        this.isInsert = isInsertParam;
        this.isUpdate = isUpdateParam;
        this.oldTravelMemberList = oldTravelMemberListParam;
        this.newTravelMemberList = newTravelMemberListParam;
        this.newTravelMemberMap = newTravelMemberMapParam;
        this.oldTravelMemberMap = oldTravelMemberMapParam;
        this.loggedInUserId = UserInfo.getUserId();
        travelMemCreateTravelBuilder = new AM_TravelMemCreateTrvlBuilder(isInsert,
                isUpdate,
				isDelete,
                oldTravelMemberList,
                newTravelMemberList,
                newTravelMemberMap,
                oldTravelMemberMap);

    }
    public void afterInsert() {
        travelMemCreateTravelBuilder.onAfterInsert();
    }
    public void afterUpdate() {
       travelMemCreateTravelBuilder.onAfterUpdate();
    }
    public void afterDelete() {
        travelMemCreateTravelBuilder.onAfterDelete();
    }
}