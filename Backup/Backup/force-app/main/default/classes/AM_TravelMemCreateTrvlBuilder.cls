public without sharing  class AM_TravelMemCreateTrvlBuilder {
    public Boolean isInsert;
    public Boolean isUpdate;
    public Boolean isDelete;
    public Id loggedInUserId;
    public List<AM_TravelMember__c> oldTravelMemberList {get;set;}
    public List<AM_TravelMember__c> newTravelMemberList {get;set;}
    public Map<Id, AM_TravelMember__c> newTravelMemberMap {get;set;}
    public Map<Id, AM_TravelMember__c> oldTravelMemberMap {get;set;}
    public AM_TravelMemCreateTrvlBuilder(Boolean isInsertParam,
                                         Boolean isUpdateParam,
                                         Boolean isDeleteParam,
                                         List<AM_TravelMember__c> oldTravelMemberListParam,
                                         List<AM_TravelMember__c> newTravelMemberListParam,
                                         Map<Id, AM_TravelMember__c> newTravelMemberMapParam,
                                         Map<Id, AM_TravelMember__c> oldTravelMemberMapParam) {
                                             this.isInsert = isInsertParam;
                                             this.isUpdate = isUpdateParam;
                                             this.isDelete = isDeleteParam;
                                             this.oldTravelMemberList = oldTravelMemberListParam;
                                             this.newTravelMemberList = newTravelMemberListParam;
                                             this.newTravelMemberMap = newTravelMemberMapParam;
                                             this.oldTravelMemberMap = oldTravelMemberMapParam;
                                         }
    public Map<Id, User> getUserMap(Set<Id> iDs) {
        return new Map<Id, User> ([SELECT Id, Name From User WHERE Id IN: iDs]);
    }
    public Map<Id, AM_Travel__c> getTravelMap(Set<Id> iDs) {
        return new Map<Id, AM_Travel__c> ([SELECT Id,
                                           Name,
                                           Travel_Date__c,
                                           From_Date__c,
                                           To_Date__c,
                                           Company_Name__c,
                                           Contact_Name__c,
                                           Main_Category__c,
                                           Activity_Type__c,
                                           Joint_Visit__c,
                                           Joint_Visit_Users__c,
                                           Activity_Category__c,
                                           Activity_Purpose__c,
                                           Activity_Result__c,
                                           MOM__c,
                                           Address_1__c,
                                           Address_2__c,
                                           Country__c,
                                           State__c,
                                           District__c,
                                           Area__c,
                                           District_Class__c,
                                           Postal_Code__c,
                                           RecordTypeId,
                                           CurrencyIsoCode
                                           FROM AM_Travel__C
                                           WHERE Id IN: iDs]);
    }
    public void onAfterInsert() {
        List<AM_Travel__c> travelList = new List<AM_Travel__c>();
        Set<Id> currentTravelIds = new Set<Id>();
        Set<Id> userIds = new Set<Id>();
        
        for(AM_TravelMember__c travelMember : newTravelMemberList) {
            currentTravelIds.add(travelMember.Travel__c);
            userIds.add(travelMember.User__c);
        }
        Map<Id, User> userMap =  getUserMap(userIds);
        Map<Id, AM_Travel__c> travelMap = getTravelMap(currentTravelIds);
        
        Map<Id, Set<String>> travelToUsersMap = new Map<Id, Set<String>>();
        
        for(AM_TravelMember__c travelMember : newTravelMemberList) {
            AM_Travel__c currentTravel = travelMap.get(travelMember.Travel__c);
            User userObj = userMap.get(travelMember.User__c);
            
            travelList.add(getClonedNewTravel(travelMember, currentTravel, userObj));
            
            if (!travelToUsersMap.containsKey(travelMember.Travel__c)) {
                travelToUsersMap.put(travelMember.Travel__c, new Set<String>());
            }
            travelToUsersMap.get(travelMember.Travel__c).add(userObj.Name);
            system.debug('80:'+travelToUsersMap);
            
        }
        System.debug('@@@@@ 66 Travel Builder @@@@@ '+travelList);
        insert travelList;
		
                
        List<AM_Travel__c> travelsToUpdate = new List<AM_Travel__c>();
        
        for (Id travelId : travelToUsersMap.keySet()) {
            AM_Travel__c travelToUpdate = travelMap.get(travelId);
            System.debug('Travel Records to Update Joint Visit:' + travelToUpdate);
            if (travelToUpdate != null) {
                Set<String> uniqueUsers = new Set<String>();
                
                // Ensure that existing Joint_Visit_Users__c values are added with trimming
                if (travelToUpdate.Joint_Visit_Users__c != null) {
                    List<String> existingUsers = travelToUpdate.Joint_Visit_Users__c.split(',');
                    for (String user : existingUsers) {
                        uniqueUsers.add(user.trim());  // Trim spaces and add to set
                    }
                }
                
                // Adding new users to the set
                Set<String> newUsers = new Set<String>();
                newUsers.addAll(travelToUsersMap.get(travelId));
                System.debug('New users:' + newUsers);
                
                for (String user : newUsers) {
                    uniqueUsers.add(user.trim());  // Trim spaces and add to set, ensuring no duplicates
                }
                System.debug('107 UniqueUsers:' + uniqueUsers);
                
                // Only update the field if the flag is true
                if (TravelMemberHelper.isTravelMemberInsert) {
                    travelToUpdate.Joint_Visit_Users__c = String.join(new List<String>(uniqueUsers), ', ');
                }
                // Do nothing if the flag is false
                travelsToUpdate.add(travelToUpdate);
                
            }
        }
        
        if (!travelsToUpdate.isEmpty()) {
            system.debug('Travel Records:'+ travelsToUpdate);
            update travelsToUpdate;
        }
    }
    public AM_Travel__c getClonedNewTravel(AM_TravelMember__c travelMember,
                                           AM_Travel__c currentTravel,
                                           User userObj){
                                               AM_Travel__c newTravel = new AM_Travel__c();
                                               newTravel.From_Date__c = currentTravel.From_Date__c;
                                               newTravel.To_Date__c = currentTravel.To_Date__c;
                                               newTravel.TravelUser__c = travelMember.User__c;
                                               //newTravel.Date__c = currentTravel.Date__c;
                                               //newTravel.Name = userObj.Name +'-'+newTravel.Date__c;
                                               //newTravel.Name = currentTravel.Name;
                                               newTravel.Company_Name__c = currentTravel.Company_Name__c;
                                               newTravel.Contact_Name__c = currentTravel.Contact_Name__c;
                                               newTravel.Main_Category__c = currentTravel.Main_Category__c;
                                               newTravel.Activity_Type__c = currentTravel.Activity_Type__c;
                                               newTravel.Joint_Visit__c = currentTravel.Joint_Visit__c;
                                               newTravel.Activity_Category__c = currentTravel.Activity_Category__c;
                                               newTravel.Activity_Purpose__c = currentTravel.Activity_Purpose__c;
                                               newTravel.Activity_Result__c = currentTravel.Activity_Result__c;
                                               newTravel.MOM__c = currentTravel.MOM__c;
                                               newTravel.Address_1__c = currentTravel.Address_1__c;
                                               newTravel.Address_2__c = currentTravel.Address_2__c;
                                               newTravel.Country__c = currentTravel.Country__c;
                                               newTravel.State__c = currentTravel.State__c;
                                               newTravel.District__c = currentTravel.District__c;
                                               newTravel.Area__c = currentTravel.Area__c;
                                               newTravel.District_Class__c = currentTravel.District_Class__c;
                                               newTravel.Postal_Code__c = currentTravel.Postal_Code__c;
                                               newTravel.ownerId = travelMember.User__c;
                                               newTravel.CurrencyIsoCode = currentTravel.CurrencyIsoCode;
                                               String recordTypeName = UtilDAR.getRecordTypeName(currentTravel.RecordTypeId,'AM_Travel__c');
                                               if (recordTypeName != null) {
                                                   Id salesRecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Travel__c', recordTypeName);
                                                   newTravel.RecordTypeId = salesRecordTypeId;
                                               }
                                               return newTravel;
                                           }
    
    private String getUpdatedJointVisitUsers(Id travelId) {
        List<AM_TravelMember__c> travelMembers = [
            SELECT User__c,User__r.Name 
            FROM AM_TravelMember__c
            WHERE Travel__c = :travelId
        ];
        system.debug('Travel Members:'+travelMembers);
        List<String> userNames = new List<String>();
        for (AM_TravelMember__c member : travelMembers) {
            userNames.add(member.User__r.Name);
        }
        return String.join(userNames, ',');
    }
    
    public void onAfterUpdate() {
        Set<Id> travelIds = new Set<Id>();
        for (AM_TravelMember__c travelMember : newTravelMemberList) {
            travelIds.add(travelMember.Travel__c);
        }
        
        Map<Id, AM_Travel__c> travelMap = getTravelMap(travelIds);
        List<AM_Travel__c> travelUpdates = new List<AM_Travel__c>();
        
        for (AM_TravelMember__c travelMember : newTravelMemberList) {
            AM_Travel__c travel = travelMap.get(travelMember.Travel__c);
            if (travel != null) {
                travel.Joint_Visit_Users__c = getUpdatedJointVisitUsers(travel.Id);
                travelUpdates.add(travel);
            }
        }
        
        if (!travelUpdates.isEmpty()) {
            update travelUpdates;
        }
    }
    
    public void onAfterDelete() {
        Set<Id> travelIds = new Set<Id>();
        for (AM_TravelMember__c travelMember : oldTravelMemberList) {
            travelIds.add(travelMember.Travel__c);
        }
        
        Map<Id, AM_Travel__c> travelMap = getTravelMap(travelIds);
        List<AM_Travel__c> travelUpdates = new List<AM_Travel__c>();
        
        for (AM_Travel__c travel : travelMap.values()) {
            if (travel != null) {
                travel.Joint_Visit_Users__c = getUpdatedJointVisitUsers(travel.Id);
                travelUpdates.add(travel);
            }
        }
        
        if (!travelUpdates.isEmpty()) {
            update travelUpdates;
        }
    }
    
}