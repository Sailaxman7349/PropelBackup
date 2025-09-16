public with sharing class AM_CaseOwnerAssignment_FieldAssignment {
    public static void assignCaseOwnersBeforeInsert(List<Case> newCases) {
        Map<String, Service_Territory_User_Mapping__c> stateMap = new Map<String, Service_Territory_User_Mapping__c>();
        Map<String, Service_Territory_User_Mapping__c> stateDistrictMap = new Map<String, Service_Territory_User_Mapping__c>();
        Id recordTypeId = AM_RecordTypeFactory.getRecordTypeIdByDevName(AM_Constants.CASE_OBJECTNAME, AM_Constants.CASE_RECORDTYPE);

        for(Service_Territory_User_Mapping__c mapping : [SELECT State__c, City__c, Regional_Manager__c 
                                                 FROM Service_Territory_User_Mapping__c]) {
            String stateDistrict = mapping.State__c + '_' + mapping.City__c;
            if (mapping.City__c == null) {
                stateMap.put(mapping.State__c, mapping);
            } else {
                stateDistrictMap.put(stateDistrict, mapping);
            }
        }

        for(Case newCase : newCases) {
            if (newCase.RecordTypeId == recordTypeId){
                if (String.isNotBlank(newCase.Shipping_State__c) || String.isNotBlank(newCase.Shipping_District__c)) {
                    String stateDistrict = newCase.Shipping_State__c + '_' + newCase.Shipping_District__c;
                    if (stateDistrictMap.containsKey(stateDistrict)) {
                        newCase.OwnerId = stateDistrictMap.get(stateDistrict).Regional_Manager__c;
                        newCase.Regional_Manager__c = stateDistrictMap.get(stateDistrict).Regional_Manager__c;
                    } else if (stateMap.containsKey(newCase.Shipping_State__c)) {
                        newCase.OwnerId = stateMap.get(newCase.Shipping_State__c).Regional_Manager__c;
                        newCase.Regional_Manager__c = stateMap.get(newCase.Shipping_State__c).Regional_Manager__c;
                    }
                }
            }
        }
    }

    public static void assignCaseOwnersBeforeUpdate(Map<Id, Case> oldMap, List<Case> updatedCases) {
        Map<String, Service_Territory_User_Mapping__c> stateMap = new Map<String, Service_Territory_User_Mapping__c>();
        Map<String, Service_Territory_User_Mapping__c> stateDistrictMap = new Map<String, Service_Territory_User_Mapping__c>();
        Id recordTypeId = AM_RecordTypeFactory.getRecordTypeIdByDevName(AM_Constants.CASE_OBJECTNAME, AM_Constants.CASE_RECORDTYPE);

        for(Service_Territory_User_Mapping__c mapping : [SELECT State__c, City__c, Regional_Manager__c 
                                                 FROM Service_Territory_User_Mapping__c]) {
            String stateDistrict = mapping.State__c + '_' + mapping.City__c;
            if (mapping.City__c == null) {
                stateMap.put(mapping.State__c, mapping);
            } else {
                stateDistrictMap.put(stateDistrict, mapping);
            }
        }

        for(Case updatedCase : updatedCases) {
            if (updatedCase.RecordTypeId == recordTypeId){
                Case oldCase = oldMap.get(updatedCase.Id);
                if (oldCase.Shipping_State__c != updatedCase.Shipping_State__c || oldCase.Shipping_District__c != updatedCase.Shipping_District__c) {
                    String stateDistrict = updatedCase.Shipping_State__c + '_' + updatedCase.Shipping_District__c;
                    if (stateDistrictMap.containsKey(stateDistrict)) {
                        updatedCase.OwnerId = stateDistrictMap.get(stateDistrict).Regional_Manager__c;
                        updatedCase.Regional_Manager__c = stateDistrictMap.get(stateDistrict).Regional_Manager__c;
                    } else if (stateMap.containsKey(updatedCase.Shipping_State__c)) {
                        updatedCase.OwnerId = stateMap.get(updatedCase.Shipping_State__c).Regional_Manager__c;
                        updatedCase.Regional_Manager__c = stateMap.get(updatedCase.Shipping_State__c).Regional_Manager__c;
                    }
                }
            }
        }
    }

    public static void assignAndUpdateRMUserForJCPCase(Map<Id, Case> oldMap, List<Case> updatedCases) {
        Map<String, Service_Territory_User_Mapping__c> stateMap = new Map<String, Service_Territory_User_Mapping__c>();
        Map<String, Service_Territory_User_Mapping__c> stateDistrictMap = new Map<String, Service_Territory_User_Mapping__c>();
        Id recordTypeId = AM_RecordTypeFactory.getRecordTypeIdByDevName(AM_Constants.CASE_OBJECTNAME, AM_Constants.CASE_RECORDTYPE_JCP);

        for(Service_Territory_User_Mapping__c mapping : [SELECT State__c, City__c, Regional_Manager__c 
                                                 FROM Service_Territory_User_Mapping__c]) {
            String stateDistrict = mapping.State__c + '_' + mapping.City__c;
            if (mapping.City__c == null) {
                stateMap.put(mapping.State__c, mapping);
            } else {
                stateDistrictMap.put(stateDistrict, mapping);
            }
        }

        for(Case updatedCase : updatedCases) {
            if (updatedCase.RecordTypeId == recordTypeId){
                Case oldCase = oldMap.get(updatedCase.Id);

                if (oldCase.Status != AM_Constants.ASSIGNED_TO_SERVICE_TEAM_STATUS && updatedCase.Status == AM_Constants.ASSIGNED_TO_SERVICE_TEAM_STATUS) {
                    String stateDistrict = updatedCase.Shipping_State__c + '_' + updatedCase.Shipping_District__c;
                    if (stateDistrictMap.containsKey(stateDistrict)) {
                        updatedCase.Regional_Manager__c = stateDistrictMap.get(stateDistrict).Regional_Manager__c;
                        updatedCase.OwnerId = stateDistrictMap.get(stateDistrict).Regional_Manager__c;
                    } else if (stateMap.containsKey(updatedCase.Shipping_State__c)) {
                        updatedCase.Regional_Manager__c = stateMap.get(updatedCase.Shipping_State__c).Regional_Manager__c;
                        updatedCase.OwnerId = stateMap.get(updatedCase.Shipping_State__c).Regional_Manager__c;
                    }
                }
            }
        }
    }

    public static void caseManagersFieldAssignment(List<Case> newCases, Map<Id, Case> oldMap) {
        Id recordTypeId = AM_RecordTypeFactory.getRecordTypeIdByDevName(AM_Constants.CASE_OBJECTNAME, AM_Constants.CASE_RECORDTYPE);
        Id recordTypeIdJCP = AM_RecordTypeFactory.getRecordTypeIdByDevName(AM_Constants.CASE_OBJECTNAME, AM_Constants.CASE_RECORDTYPE_JCP);
        for (Case cs : newCases) {
         
            if (oldMap.containsKey(cs.Id) && oldMap.get(cs.Id).OwnerId != cs.OwnerId) {
                User newOwner = [SELECT Id,Name,Profile.Name FROM User WHERE Id = :cs.OwnerId];
                if (newOwner.Profile.Name == AM_Constants.REGIONAL_MANAGAER_LABEL) {
                    cs.Regional_Manager__c = cs.OwnerId;
                }
            }

            if (cs.Status == AM_Constants.ASSIGNED_TO_SERVICE_TEAM_STATUS && oldMap.containsKey(cs.Id) && oldMap.get(cs.Id).OwnerId != cs.OwnerId) {
                User newOwner = [SELECT Profile.Name FROM User WHERE Id = :cs.OwnerId];
                if (newOwner.Profile.Name == AM_Constants.REGIONAL_MANAGAER_LABEL) {
                    cs.Regional_Manager__c = cs.OwnerId;
                }
            }

            if (cs.RecordTypeId == recordTypeId){
                if (oldMap.containsKey(cs.Id) && oldMap.get(cs.Id).Service_Engineer__c != cs.Service_Engineer__c) {
                    if (cs.Service_Engineer__c != null) {
                        cs.OwnerId = cs.Service_Engineer__c;
                        cs.Status = AM_Constants.ASSIGNED_TO_SERVICE_ENGINEER_STATUS;
                    }
                }
            }

            if (cs.RecordTypeId == recordTypeIdJCP){
                if (oldMap.containsKey(cs.Id) && oldMap.get(cs.Id).Service_Engineer__c != cs.Service_Engineer__c) {
                    if (cs.Service_Engineer__c != null) {
                        cs.OwnerId = cs.Service_Engineer__c;
                    }
                }
            }

        }
    }

    public static void projectManagersFieldAssignment(List<Case> newCases, Map<Id, Case> oldMap) {
        Id recordTypeId = AM_RecordTypeFactory.getRecordTypeIdByDevName(AM_Constants.CASE_OBJECTNAME, AM_Constants.CASE_RECORDTYPE_JCP);
        for (Case cs : newCases) {
            if (cs.RecordTypeId == recordTypeId){
                User coOrdinatorOwner = [SELECT Id,Name,Email,Profile.Name FROM User WHERE Id = :cs.OwnerId];
                if (cs.OwnerId != null && (coOrdinatorOwner.Profile.Name == AM_Constants.PROJECT_TEAM_LABEL)) {
                    cs.Project_Team_Coordinator__c = cs.OwnerId;
                }
            }
        }
    }

}