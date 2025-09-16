public with sharing class JcChecklistController {
    @AuraEnabled(cacheable=true)
    public static LWCServerCalloutWrapper getRecTypeAndCustomSettingsRecords(String recordId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        List<Joint_Commissioning_Report__c> jcRecords = [SELECT Id, RecordType.DeveloperName, PE_Observation_1__c, PE_Observation_2__c, PE_Observation_3__c, PE_Observation_4__c, PE_Observation_5__c, PE_Observation_6__c, PE_Observation_7__c, PE_Observation_8__c, PE_Observation_9__c, PE_Observation_10__c, PE_Observation_11__c, PE_Observation_12__c, PE_Observation_13__c, PE_Observation_14__c, SE_and_QE_Observation_1__c, Remarks_1__c, PE_Observation_15__c, PE_Observation_16__c, PE_Observation_17__c, PE_Observation_18__c, PE_Observation_19__c, PE_Observation_20__c, PE_Observation_21__c, PE_Observation_22__c, PE_Observation_23__c, PE_Observation_24__c, PE_Observation_25__c, PE_Observation_26__c, PE_Observation_27__c, PE_Observation_28__c, PE_Observation_29__c, PE_Observation_30__c, PE_Observation_31__c, PE_Observation_32__c, PE_Observation_33__c, PE_Observation_34__c, PE_Observation_35__c, PE_Observation_36__c, PE_Observation_37__c, PE_Observation_38__c, PE_Observation_39__c, PE_Observation_40__c, PE_Observation_41__c, PE_Observation_42__c, PE_Observation_43__c, PE_Observation_44__c, PE_Observation_45__c, PE_Observation_46__c, PE_Observation_47__c, PE_Observation_48__c, PE_Observation_49__c, PE_Observation_50__c, PE_Observation_51__c, PE_Observation_52__c, PE_Observation_53__c, PE_Observation_54__c, PE_Observation_55__c, PE_Observation_56__c, PE_Observation_57__c, PE_Observation_58__c, PE_Observation_59__c, PE_Observation_60__c, PE_Observation_61__c, PE_Observation_62__c, PE_Observation_63__c, PE_Observation_64__c, PE_Observation_65__c, PE_Observation_66__c, PE_Observation_67__c, PE_Observation_68__c, PE_Observation_69__c, PE_Observation_70__c, PE_Observation_71__c, PE_Observation_72__c, PE_Observation_73__c, PE_Observation_74__c, PE_Observation_75__c, PE_Observation_76__c, PE_Observation_77__c, PE_Observation_78__c, PE_Observation_79__c, PE_Observation_80__c, PE_Observation_81__c, PE_Observation_82__c, PE_Observation_83__c, PE_Observation_84__c, PE_Observation_85__c, PE_Observation_86__c, PE_Observation_87__c, PE_Observation_88__c, Remarks_10__c, Remarks_11__c, Remarks_12__c, Remarks_13__c, Remarks_14__c, Remarks_15__c, Remarks_16__c, Remarks_17__c, Remarks_18__c, Remarks_19__c, Remarks_20__c, Remarks_21__c, Remarks_22__c, Remarks_23__c, Remarks_24__c, Remarks_25__c, Remarks_26__c, Remarks_27__c, Remarks_28__c, Remarks_29__c, Remarks_2__c, Remarks_30__c, Remarks_31__c, Remarks_32__c, Remarks_33__c, Remarks_34__c, Remarks_35__c, Remarks_36__c, Remarks_37__c, Remarks_38__c, Remarks_39__c, Remarks_3__c, Remarks_40__c, Remarks_41__c, Remarks_42__c, Remarks_43__c, Remarks_44__c, Remarks_45__c, Remarks_46__c, Remarks_47__c, Remarks_48__c, Remarks_49__c, Remarks_4__c, Remarks_50__c, Remarks_51__c, Remarks_52__c, Remarks_53__c, Remarks_54__c, Remarks_55__c, Remarks_56__c, Remarks_57__c, Remarks_58__c, Remarks_59__c, Remarks_5__c, Remarks_60__c, Remarks_61__c, Remarks_62__c, Remarks_63__c, Remarks_64__c, Remarks_65__c, Remarks_66__c, Remarks_67__c, Remarks_68__c, Remarks_69__c, Remarks_6__c, Remarks_70__c, Remarks_71__c, Remarks_72__c, Remarks_73__c, Remarks_74__c, Remarks_75__c, Remarks_76__c, Remarks_77__c, Remarks_78__c, Remarks_79__c, Remarks_7__c, Remarks_80__c, Remarks_81__c, Remarks_82__c, Remarks_83__c, Remarks_84__c, Remarks_85__c, Remarks_86__c, Remarks_87__c, Remarks_88__c, Remarks_8__c, Remarks_9__c, SE_and_QE_Observation_10__c, SE_and_QE_Observation_11__c, SE_and_QE_Observation_12__c, SE_and_QE_Observation_13__c, SE_and_QE_Observation_14__c, SE_and_QE_Observation_15__c, SE_and_QE_Observation_16__c, SE_and_QE_Observation_17__c, SE_and_QE_Observation_18__c, SE_and_QE_Observation_19__c, SE_and_QE_Observation_20__c, SE_and_QE_Observation_21__c, SE_and_QE_Observation_22__c, SE_and_QE_Observation_23__c, SE_and_QE_Observation_24__c, SE_and_QE_Observation_25__c, SE_and_QE_Observation_26__c, SE_and_QE_Observation_27__c, SE_and_QE_Observation_28__c, SE_and_QE_Observation_29__c, SE_and_QE_Observation_2__c, SE_and_QE_Observation_30__c, SE_and_QE_Observation_31__c, SE_and_QE_Observation_32__c, SE_and_QE_Observation_33__c, SE_and_QE_Observation_34__c, SE_and_QE_Observation_35__c, SE_and_QE_Observation_36__c, SE_and_QE_Observation_37__c, SE_and_QE_Observation_38__c, SE_and_QE_Observation_39__c, SE_and_QE_Observation_3__c, SE_and_QE_Observation_40__c, SE_and_QE_Observation_41__c, SE_and_QE_Observation_42__c, SE_and_QE_Observation_43__c, SE_and_QE_Observation_44__c, SE_and_QE_Observation_45__c, SE_and_QE_Observation_46__c, SE_and_QE_Observation_47__c, SE_and_QE_Observation_48__c, SE_and_QE_Observation_49__c, SE_and_QE_Observation_4__c, SE_and_QE_Observation_50__c, SE_and_QE_Observation_51__c, SE_and_QE_Observation_52__c, SE_and_QE_Observation_53__c, SE_and_QE_Observation_54__c, SE_and_QE_Observation_55__c, SE_and_QE_Observation_56__c, SE_and_QE_Observation_57__c, SE_and_QE_Observation_58__c, SE_and_QE_Observation_59__c, SE_and_QE_Observation_5__c, SE_and_QE_Observation_60__c, SE_and_QE_Observation_61__c, SE_and_QE_Observation_62__c, SE_and_QE_Observation_63__c, SE_and_QE_Observation_64__c, SE_and_QE_Observation_65__c, SE_and_QE_Observation_66__c, SE_and_QE_Observation_67__c, SE_and_QE_Observation_68__c, SE_and_QE_Observation_69__c, SE_and_QE_Observation_6__c, SE_and_QE_Observation_70__c, SE_and_QE_Observation_71__c, SE_and_QE_Observation_72__c, SE_and_QE_Observation_73__c, SE_and_QE_Observation_74__c, SE_and_QE_Observation_75__c, SE_and_QE_Observation_76__c, SE_and_QE_Observation_77__c, SE_and_QE_Observation_78__c, SE_and_QE_Observation_79__c, SE_and_QE_Observation_7__c, SE_and_QE_Observation_80__c, SE_and_QE_Observation_81__c, SE_and_QE_Observation_82__c, SE_and_QE_Observation_83__c, SE_and_QE_Observation_84__c, SE_and_QE_Observation_85__c, SE_and_QE_Observation_86__c, SE_and_QE_Observation_87__c, SE_and_QE_Observation_88__c, SE_and_QE_Observation_8__c, SE_and_QE_Observation_9__c 
                                                         FROM Joint_Commissioning_Report__c 
                                                         WHERE Id = :recordId];

        wrapper.messageList.add(jcRecords.get(0).RecordType.DeveloperName);
        wrapper.result = jcRecords.get(0);
        String recordTypeName = jcRecords.get(0).RecordType.DeveloperName;
        List<sObject> customRecords = new List<sObject>();
        if(recordTypeName.equals('Primary_Station')){
            customRecords = [SELECT Id, Name, SL_No__c, Description__c, UOM__c, Specification__c, Checking_Method__c, Responsibility__c FROM Primary_Station_JC__c ORDER BY SL_No__c ASC];
            wrapper.resultList = customRecords;
        }
        else if(recordTypeName.equals('Secondary_Station')){
            customRecords = [SELECT Id, Name, SL_No__c, Description__c, UOM__c, Specification__c, Checking_Method__c, Type_of_Work__c, Responsibility__c FROM Secondary_Station_JC__c ORDER BY SL_No__c ASC];
            wrapper.resultList = customRecords;
        }
        else if(recordTypeName.equals('Tertiary_Station')){
            customRecords = [SELECT Id, Name, SL_No__c, Description__c, UOM__c, Specification__c, Checking_Method__c, Type_of_Work__c, Responsibility__c FROM Tertiary_Station_JC__c ORDER BY SL_No__c ASC];
            wrapper.resultList = customRecords;
        }
        wrapper.isSuccess = true;
        return wrapper;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper updateJcRecord(Joint_Commissioning_Report__c updatedDetails){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            Update updatedDetails;
            wrapper.isSuccess = true;
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            // throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }
}