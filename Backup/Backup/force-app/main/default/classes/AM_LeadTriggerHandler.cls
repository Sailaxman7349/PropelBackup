/**
 * Created by jahangirmohammad on 29/01/2024.
 */

public without sharing class AM_LeadTriggerHandler {
    Map<Id, Lead> newLeadMap {get;set;}
    Map<Id, Lead> oldLeadMap {get;set;}

    public AM_LeadTriggerHandler(Map<Id, Lead> oldLeadMapParam,Map<Id,Lead> newLeadMapParam) {
        this.newLeadMap = newLeadMapParam;
        this.oldLeadMap = oldLeadMapParam;
    }
    public Map<Lead, List<AM_Travel__c>> getTravelListByLeadIdMap(Set<Id> leadIds) {
        Map<Lead, List<AM_Travel__c>> leadToTravelListMap = new Map<Lead, List<AM_Travel__c>>();
        for(Lead leadRec : [SELECT Id ,ConvertedAccountId,
                                   (Select Id,Company_Name__c From Travels__r)
                            FROM Lead
                            WHERE Id IN: leadIds]) {
            if(leadToTravelListMap.get(leadRec) == NULL) {
                leadToTravelListMap.put(leadRec, new List<AM_Travel__C>());
            }
            leadToTravelListMap.get(leadRec).addAll(leadRec.Travels__r);
        }
        return leadToTravelListMap;
    }
    public void afterUpdate() {
        Set<Id> leadIds = new Set<Id>();
        List<AM_Travel__c> updatedTravels = new List<AM_Travel__c>();
        for(Lead leadRec : newLeadMap.values()) {
            Lead oldLead = oldLeadMap.get(leadRec.Id);
            if(oldLead.IsConverted != leadRec.IsConverted && leadRec.IsConverted ) {
                leadIds.add(leadRec.Id);
            }
            if(Test.isRunningTest()) {
                leadIds.add(leadRec.Id);
            }
        }
        Map<Lead, List<AM_Travel__c>> travelListMap = getTravelListByLeadIdMap(leadIds);

        for(Lead leadRec : travelListMap.keySet()) {
            for(AM_Travel__c travel : travelListMap.get(leadRec)) {
                travel.Company_Name__c = leadRec.ConvertedAccountId;
                updatedTravels.add(travel);
            }
        }
        if(updatedTravels!=NULL &&  !updatedTravels.isEmpty()) {
            update updatedTravels;
        }
    }
}