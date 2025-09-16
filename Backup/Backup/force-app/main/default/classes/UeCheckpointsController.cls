public with sharing class UeCheckpointsController {
    
    @AuraEnabled(cacheable=true)
    public static LWCServerCalloutWrapper getRecTypeAndCustomRecords(String recordId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        List<UE_and_MP_Service_Report__c> ueMpList = new List<UE_and_MP_Service_Report__c>();
        try {
            ueMpList = [SELECT Id, RecordType.DeveloperName, CP_1_Status__c,CP_2_Status__c,CP_3_Status__c,CP_4_Status__c,CP_5_Status__c,CP_6_Status__c,CP_7_Status__c,CP_8_Status__c,CP_9_Status__c,CP_10_Status__c,CP_11_Status__c,CP_12_Status__c,CP_13_Status__c,CP_14_Status__c,CP_15_Status__c,CP_16_Status__c,CP_17_Status__c,CP_18_Status__c,CP_19_Status__c,CP_20_Status__c,CP_21_Status__c,CP_22_Status__c,CP_23_Status__c,CP_24_Status__c,CP_25_Status__c,CP_26_Status__c,CP_27_Status__c,CP_28_Status__c,CP_29_Status__c,CP_30_Status__c,CP_31_Status__c,CP_32_Status__c,CP_33_Status__c,CP_34_Status__c,CP_35_Status__c,CP_36_Status__c,CP_37_Status__c,CP_38_Status__c,CP_39_Status__c,CP_40_Status__c,CP_41_Status__c,CP_42_Status__c,CP_43_Status__c,CP_44_Status__c,CP_45_Status__c,CP_46_Status__c,CP_47_Status__c,CP_48_Status__c,CP_49_Status__c,CP_50_Status__c,CP_51_Status__c,CP_52_Status__c,CP_53_Status__c,CP_54_Status__c,CP_55_Status__c,CP_56_Status__c,CP_57_Status__c,CP_58_Status__c,CP_59_Status__c,CP_60_Status__c,CP_61_Status__c,CP_62_Status__c,CP_63_Status__c,CP_64_Status__c,CP_65_Status__c,CP_1_Remarks__c,CP_2_Remarks__c,CP_3_Remarks__c,CP_4_Remarks__c,CP_5_Remarks__c,CP_6_Remarks__c,CP_7_Remarks__c,CP_8_Remarks__c,CP_9_Remarks__c,CP_10_Remarks__c,CP_11_Remarks__c,CP_12_Remarks__c,CP_13_Remarks__c,CP_14_Remarks__c,CP_15_Remarks__c,CP_16_Remarks__c,CP_17_Remarks__c,CP_18_Remarks__c,CP_19_Remarks__c,CP_20_Remarks__c,CP_21_Remarks__c,CP_22_Remarks__c,CP_23_Remarks__c,CP_24_Remarks__c,CP_25_Remarks__c,CP_26_Remarks__c,CP_27_Remarks__c,CP_28_Remarks__c,CP_29_Remarks__c,CP_30_Remarks__c,CP_31_Remarks__c,CP_32_Remarks__c,CP_33_Remarks__c,CP_34_Remarks__c,CP_35_Remarks__c,CP_36_Remarks__c,CP_37_Remarks__c,CP_38_Remarks__c,CP_39_Remarks__c,CP_40_Remarks__c,CP_41_Remarks__c,CP_42_Remarks__c,CP_43_Remarks__c,CP_44_Remarks__c,CP_45_Remarks__c,CP_46_Remarks__c,CP_47_Remarks__c,CP_48_Remarks__c,CP_49_Remarks__c,CP_50_Remarks__c,CP_51_Remarks__c,CP_52_Remarks__c,CP_53_Remarks__c,CP_54_Remarks__c,CP_55_Remarks__c,CP_56_Remarks__c,CP_57_Remarks__c,CP_58_Remarks__c,CP_59_Remarks__c,CP_60_Remarks__c,CP_61_Remarks__c,CP_62_Remarks__c,CP_63_Remarks__c,CP_64_Remarks__c,CP_65_Remarks__c, CP_1_Status_RLC__c, CP_2_Status_RLC__c, CP_3_Status_RLC__c, CP_4_Status_RLC__c, CP_5_Status_RLC__c, CP_6_Status_RLC__c, CP_7_Status_RLC__c, CP_8_Status_RLC__c, CP_9_Status_RLC__c, CP_10_Status_RLC__c, CP_11_Status_RLC__c, CP_12_Status_RLC__c, CP_13_Status_RLC__c, CP_14_Status_RLC__c, CP_15_Status_RLC__c, CP_16_Status_RLC__c, CP_17_Status_RLC__c, CP_18_Status_RLC__c, CP_19_Status_RLC__c, CP_20_Status_RLC__c, CP_21_Status_RLC__c, CP_22_Status_RLC__c, CP_23_Status_RLC__c, CP_24_Status_RLC__c, CP_25_Status_RLC__c, CP_26_Status_RLC__c, CP_27_Status_RLC__c, CP_28_Status_RLC__c FROM UE_and_MP_Service_Report__c WHERE Id =: recordId];
            wrapper.messageList.add(ueMpList.get(0).RecordType.DeveloperName);
            wrapper.result = ueMpList.get(0);
            String recordTypeName = ueMpList.get(0).RecordType.DeveloperName;
            List<sObject> customRecords = new List<sObject>();
            if(recordTypeName.equals('Jaw_Crusher')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM Jaw_Crusher__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('Cone_AVC_Sand_Master')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM Cone_AVC_and_Sand_Master__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('AVC_Sand_Master_Interlocking')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM AVC_and_Sand_Master_Interlocking__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('CONE_QM_PM')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM Cone_QM_and_PM__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('QM_PM_Interlocking')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM QM_and_PM_Interlocking__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('VSI')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM VSI__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('Feeder')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM Feeder__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('Screen_1')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM Screen_1__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('Sand_Washer')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM Sand_Washer__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('Ecowash')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM Ecowash__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            else if(recordTypeName.equals('Prowash')){
                customRecords = [SELECT Id, Name, SL_No__c, Check_Points__c, Evaluation_Method__c, Parameter__c FROM Prowash__c ORDER BY SL_No__c ASC];
                wrapper.resultList = customRecords;
            }
            wrapper.isSuccess = true;
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            System.debug('Error : ' + e.getMessage());
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper updateUeMpRecord(UE_and_MP_Service_Report__c updatedDetails){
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