public with sharing class AM_ServiceVisitReportVfController {
    public Service_Visit_Report__c svrRecord    { get; set; }
    public DateTime caseCreatedDate { get; set; }
    public String imageURL                      { get; set; }
    public List<ChildPagesWrapper> childPages   { get; set; }
    

    public AM_ServiceVisitReportVfController() {
        this.imageURL = ApexPages.currentPage().getParameters().get('imageURL');
        Id caseId = ApexPages.CurrentPage().getParameters().get('id');
        List<Service_Visit_Report__c> svrList = [SELECT Id, Name, Case__r.Complaint_Activity_Id__c, Case__r.Engineer_Reached_Date__c, Case__c, Case__r.CaseNumber, Case__r.ContactPhone, Case__r.CreatedDate, Case__r.Account.Name, Case__r.Plant__r.Name, Case__r.Plant__r.Plant_Address1__c, Case__r.Plant__r.Plant_Address_2__c, Case__r.Plant__r.Plant_Address_3__c, Case__r.Plant__r.Plant_City__c, Case__r.Plant__r.Plant_Country__c, Case__r.Plant__r.Plant_District__c, Case__r.Plant__r.Service_Region__c, Case__r.Plant__r.Plant_Pincode__c, Case__r.Plant__r.Plant_State__c, Case__r.Contact.Name, Case__r.Contact.Designation__c, Case__r.ContactEmail, Case__r.ContactMobile, Case__r.Voice_of_Customer__c, Case__r.Plant__r.TPH_Plant_Capacity__c, Case__r.Plant__r.Stage__c, Case__r.Scope_of_the_Plant__c, Action_Taken__c, Ambient_Temperature_in_Deg_Centigrade__c, Blasted_Ore_Rock_Braking_Ore__c, Commissioning_Month_Year__c, Complaint_Raised_by__c, Date_Time_of_Completion__c, Drill_Hole_Size_meant_for_Blasting_mm__c, Hour_Meter_Reading__c, Maintenance_Observation_Suggestions_fo__c, Maintenance_Observation__c, Model__c, Observations__c, Revised_Layout_without_Intimation__c, Size_of_Feeding_Equipment__c, Suggestions_for_Customer__c, Type_of_the_Feeding_Equipment__c FROM Service_Visit_Report__c WHERE Case__c = : caseId LIMIT 1];
        caseCreatedDate = convertToUserTimeZone(svrList.get(0).Case__r.CreatedDate);
        svrList.get(0).Case__r.Engineer_Reached_Date__c = convertToUserTimeZone(svrList.get(0).Case__r.Engineer_Reached_Date__c);
        svrList.get(0).Date_Time_of_Completion__c = convertToUserTimeZone(svrList.get(0).Date_Time_of_Completion__c);
        this.svrRecord = svrList.get(0);

        childPages = new List<ChildPagesWrapper>();

        List<UE_and_MP_Service_Report__c> equipmentRecords = [SELECT Id, RecordType.DeveloperName, Model__c, Serial_Number__c, Engine_Serial_Number__c, Weight_T__c, Mfg_Yr__c, Engine_kVA__c, Capacity_TPH_Designed__c, Capacity_TPH_Actual__c, Feed_Size_mm_Designed__c, Feed_Size_mm_Actual__c, Product_Size_mm_Actual__c, Speed_RPM_Designed__c, Speed_RPM_Actual__c, OSS_mm_Designed__c, OSS_mm_Actual__c, Teeth_Groove_Depth_mm_Fixed_Designed__c, Teeth_Groove_Depth_mm_Fixed_Actual__c, Teeth_Groove_Depth_mm_Movable_Designed__c, Teeth_Groove_Depth_mm_Movable_Actual__c, Motor_KW_Designed__c, Motor_KW_Actual__c, Make__c, SL_No__c, Frame_No__c, Mfg_Year__c, Current_Starting__c, Current_Idle__c, Current_Load__c, Current_FLC__c, RPM__c, Volts__c, KW_HP__c, Running_Hours__c, Connection__c, Weight_kgs__c, VFD_SS__c, CP_1_Status__c, CP_2_Status__c, CP_3_Status__c, CP_4_Status__c, CP_5_Status__c, CP_6_Status__c, CP_7_Status__c, CP_8_Status__c, CP_9_Status__c, CP_10_Status__c, CP_11_Status__c, CP_12_Status__c, CP_13_Status__c, CP_14_Status__c, CP_15_Status__c, CP_16_Status__c, CP_17_Status__c, CP_18_Status__c, CP_19_Status__c, CP_20_Status__c, CP_21_Status__c, CP_22_Status__c, CP_23_Status__c, CP_24_Status__c, CP_25_Status__c, CP_26_Status__c, CP_27_Status__c, CP_28_Status__c, CP_29_Status__c, CP_30_Status__c, CP_31_Status__c, CP_32_Status__c, CP_33_Status__c, CP_34_Status__c, CP_35_Status__c, CP_36_Status__c, CP_37_Status__c, CP_38_Status__c, CP_39_Status__c, CP_40_Status__c, CP_41_Status__c, CP_42_Status__c, CP_43_Status__c, CP_44_Status__c, CP_45_Status__c, CP_46_Status__c, CP_47_Status__c, CP_48_Status__c, CP_49_Status__c, CP_50_Status__c, CP_51_Status__c, CP_52_Status__c, CP_53_Status__c, CP_54_Status__c, CP_55_Status__c, CP_56_Status__c, CP_57_Status__c, CP_58_Status__c, CP_1_Remarks__c, CP_2_Remarks__c, CP_3_Remarks__c, CP_4_Remarks__c, CP_5_Remarks__c, CP_6_Remarks__c, CP_7_Remarks__c, CP_8_Remarks__c, CP_9_Remarks__c, CP_10_Remarks__c, CP_11_Remarks__c, CP_12_Remarks__c, CP_13_Remarks__c, CP_14_Remarks__c, CP_15_Remarks__c, CP_16_Remarks__c, CP_17_Remarks__c, CP_18_Remarks__c, CP_19_Remarks__c, CP_20_Remarks__c, CP_21_Remarks__c, CP_22_Remarks__c, CP_23_Remarks__c, CP_24_Remarks__c, CP_25_Remarks__c, CP_26_Remarks__c, CP_27_Remarks__c, CP_28_Remarks__c, CP_29_Remarks__c, CP_30_Remarks__c, CP_31_Remarks__c, CP_32_Remarks__c, CP_33_Remarks__c, CP_34_Remarks__c, CP_35_Remarks__c, CP_36_Remarks__c, CP_37_Remarks__c, CP_38_Remarks__c, CP_39_Remarks__c, CP_40_Remarks__c, CP_41_Remarks__c, CP_42_Remarks__c, CP_43_Remarks__c, CP_44_Remarks__c, CP_45_Remarks__c, CP_46_Remarks__c, CP_47_Remarks__c, CP_48_Remarks__c, CP_49_Remarks__c, CP_50_Remarks__c, CP_51_Remarks__c, CP_52_Remarks__c, CP_53_Remarks__c, CP_54_Remarks__c, CP_55_Remarks__c, CP_56_Remarks__c, CP_57_Remarks__c, CP_58_Remarks__c, CP_65_Status__c, CP_64_Status__c, CP_63_Status__c, CP_62_Status__c, CP_61_Status__c, CP_60_Status__c, CP_59_Status__c, CP_59_Remarks__c, CP_60_Remarks__c, CP_61_Remarks__c, CP_62_Remarks__c, CP_63_Remarks__c, CP_64_Remarks__c, CP_65_Remarks__c, Feed_Gradation__c, Choke_Feed__c, Central_Feed__c, Feed_Drop_Height__c, Discharge_Drop_Height__c, Fixed_Jaw_Plate_Set_1__c, Movable_Jaw_Plate_Set_1__c, Fixed_Jaw_Plate_Set_2__c, Movable_Jaw_Plate_Set_2__c, Fixed_Jaw_Plate_Set_3__c, Movable_Jaw_Plate_Set_3__c, Attachments_for_Fixed_Jaw_Plate_Document__c, Attached_Movable_Jaw_Plate_Documents__c, Remarks_for_Fixed_Jaw_Plate__c, Remarks_for_Movable_Jaw_Plate__c, Supplier_Name__c, Observations__c, Corrective_Action_Taken__c, Preventive_Action_Suggested__c, Customer_Remarks_if_any__c, Crusher_SL_No__c, Power_Pack_SL_No__c, Product_Size_mm_Designed__c, CSS_mm_Designed__c, CSS_mm_Actual__c, Stroke_mm_Designed__c, Stroke_mm_Actual__c, A_Dimension_mm_Designed__c, A_Dimension_mm_Actual__c, K_Dimension_mm_Designed__c, K_Dimension_mm_Actual__c, Concave_Set_1__c, Mantle_Set_1__c, Concave_Set_2__c, Mantle_Set_2__c, Concave_Set_3__c, Mantle_Set_3__c, Attached_Concave_Documents__c, Attached_Mantle_Documents__c, Remarks_for_Concave__c, Remarks_for_Mantle__c, Elect_Panel_Sl_No__c, Rotor_Dia_mm_Designed__c, Rotor_Dia_mm_Actual__c, Minimum_Wear_Dimension_mm_Designed__c, Minimum_Wear_Dimension_mm_Actual__c, Hour_Meter_Reading__c, Roter_Tip_Set_1__c, Distributer_Plate_Set_1__c, Roter_Tip_Set_2__c, Distributer_Plate_Set_2__c, Roter_Tip_Set_3__c, Distributer_Plate_Set_3__c, Remarks_for_Roter_Tip__c, Remarks_for_Distributer_Plate__c, Deck_Quantity__c, Bottom_Deck_Mesh_Size_mm_Designed__c, Bottom_Deck_Mesh_Size_mm_Actual__c, Grizzly_Opening_mm_Designed__c, Grizzly_Opening_mm_Actual__c, Minimum_Spring_Height_mm_Designed__c, Minimum_Spring_Height_mm_Actual__c, Service_Visit_Report__c, Counter_Wt__c, Feed_Distribution__c, PAN_Top_Deck_Set_1__c, Grizzly_Deck_1_Set_1__c, Wire_Mesh_Set_1__c, PAN_Top_Deck_Set_2__c, Grizzly_Deck_1_Set_2__c, Wire_Mesh_Set_2__c, PAN_Top_Deck_Set_3__c, Grizzly_Deck_1_Set_3__c, Wire_Mesh_Set_3__c, Attached_PAN_Top_Deck_Documents__c, Attached_Grizzly_Deck_1_Documents__c, Attached_Wire_Mesh_Documents__c, Remarks_for_PAN_Top_Deck__c, Remarks_for_Grizzly_Deck__c, Remarks_for_Wire_Mesh__c, Mesh_Opening_Designed__c, Mesh_Opening_Actual__c, Motor_Pump_Make__c, Water_Pump_SL_No__c, Water_Pump_Frame_No__c, Water_Pump_Mfg_Yr__c, Water_Pump_Current_Starting__c, Water_Pump_Current_Idle__c, Water_Pump_Current_Load__c, Water_Pump_Current_FLC__c, Water_Pump_RPM__c, Water_Pump_Volts__c, Water_Pump_KW_HP__c, Water_Pump_Running_Hours__c, Water_Pump_Connection__c, Water_Pump_Weight_kgs__c, Water_Pump_Pump_Specification__c, X1st_Deck_Set_1__c, X2nd_Deck_Set_1__c, X3rd_Deck_Set_1__c, X4th_Deck_Set_1__c, X1st_Deck_Set_2__c, X2nd_Deck_Set_2__c, X3rd_Deck_Set_2__c, X4th_Deck_Set_2__c, X1st_Deck_Set_3__c, X2nd_Deck_Set_3__c, X3rd_Deck_Set_3__c, X4th_Deck_Set_3__c, Punch_Plate_Wire_Mesh_1st_Deck__c, Punch_Plate_Wire_Mesh_2nd_Deck__c, Punch_Plate_Wire_Mesh_3rd_Deck__c, Punch_Plate_Wire_Mesh_4th_Deck__c, Documents_Attached_for_1st_Deck__c, Documents_Attached_for_2nd_Deck__c, Documents_Attached_for_3rd_Deck__c, Documents_Attached_for_4th_Deck__c, Remarks_for_1st_Deck__c, Remarks_for_2nd_Deck__c, Remarks_for_3rd_Deck__c, Remarks_for_4th_Deck__c, Bucket_Mesh_Set_1__c, Spiral_Blade_Set_1__c, Bucket_Mesh_Set_2__c, Spiral_Blade_Set_2__c, Bucket_Mesh_Set_3__c, Spiral_Blade_Set_3__c, Attached_Documents_for_Bucket_Mesh__c, Attached_Documents_for_Spiral_Blade__c, Remarks_for_Bucket_Mesh__c, Remarks_for_Spiral_Blade__c, Impeller_Speed_RPM_Designed__c, Impeller_Speed_RPM_Actual__c, Impeller_Mesh_Size_mm_Designed__c, Impeller_Mesh_Size_mm_Actual__c, Bucket_Quantity_Designed__c, Bucket_Quantity_Actual__c, Pump_Make__c, Pump_SL_No__c, Attached_Roter_Tip_Documents__c, Attached_Documents_for_Distributer_Plate__c, Water_Pump_Make__c, CP_1_Status_RLC__c, CP_2_Status_RLC__c, CP_3_Status_RLC__c, CP_4_Status_RLC__c, CP_5_Status_RLC__c, CP_6_Status_RLC__c, CP_7_Status_RLC__c, CP_8_Status_RLC__c, CP_9_Status_RLC__c, CP_10_Status_RLC__c, CP_11_Status_RLC__c, CP_12_Status_RLC__c, CP_13_Status_RLC__c, CP_14_Status_RLC__c, CP_15_Status_RLC__c, CP_16_Status_RLC__c, CP_17_Status_RLC__c, CP_18_Status_RLC__c, CP_19_Status_RLC__c, CP_20_Status_RLC__c, CP_21_Status_RLC__c, CP_22_Status_RLC__c, CP_23_Status_RLC__c, CP_24_Status_RLC__c, CP_25_Status_RLC__c, CP_26_Status_RLC__c, CP_27_Status_RLC__c, CP_28_Status_RLC__c FROM UE_and_MP_Service_Report__c WHERE Service_Visit_Report__c =: this.svrRecord.Id];

        for(UE_and_MP_Service_Report__c equipment:equipmentRecords){
            ChildPagesWrapper wrapper = new ChildPagesWrapper();
            if(equipment.RecordType.DeveloperName == 'Jaw_Crusher'){
                wrapper.equipmentName = 'Jaw_Crusher';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, 19, 40, 55);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'Cone_AVC_Sand_Master'){
                wrapper.equipmentName = 'Cone_AVC_Sand_Master';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, 25, 45, 60);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'AVC_Sand_Master_Interlocking'){
                wrapper.equipmentName = 'AVC_Sand_Master_Interlocking';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, null, null, null);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'CONE_QM_PM'){
                wrapper.equipmentName = 'CONE_QM_PM';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, 28, 47, 62);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'QM_PM_Interlocking'){
                wrapper.equipmentName = 'QM_PM_Interlocking';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, null, null, null);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'Feeder'){
                wrapper.equipmentName = 'Feeder';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails =  checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, 14, 25, 36);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'VSI'){
                wrapper.equipmentName = 'VSI';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, 10, 28, 45);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'Screen_1'){
                wrapper.equipmentName = 'Screen_1';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, 18, 34, 49);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'Sand_Washer'){
                wrapper.equipmentName = 'Sand_Washer';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, 12, 23, 37);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'Ecowash'){
                wrapper.equipmentName = 'Ecowash';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, 0, 8, 15, 29);
                childPages.add(wrapper);
            }
            else if(equipment.RecordType.DeveloperName == 'Prowash'){
                wrapper.equipmentName = 'Prowash';
                wrapper.equipmentDetails = equipment;
                wrapper.checkpointsDetails = checkpointsSetup(equipment, equipment.RecordType.DeveloperName, null, null, null, null);
                childPages.add(wrapper);
            }
            System.debug(equipment.RecordType.DeveloperName);
        }
        System.debug(this.childPages);
    }

    public static List<AM_SvrCheckpointsWrapper> checkpointsSetup(UE_and_MP_Service_Report__c equipment, String recordTypeName, Integer idleLoadIndex, Integer stopConditionIndex, Integer driveArrangementIndex, Integer othersIndex){
        List<sObject> customSettingRecords = new List<sObject>();
        List<AM_SvrCheckpointsWrapper> wrapper = new List<AM_SvrCheckpointsWrapper>();

        if(recordTypeName == 'Jaw_Crusher'){
            customSettingRecords = getCustomSettingRecords('Jaw_Crusher__c');
        }
        else if(recordTypeName == 'Cone_AVC_Sand_Master'){
            customSettingRecords = getCustomSettingRecords('Cone_AVC_and_Sand_Master__c');
        }
        else if(recordTypeName == 'AVC_Sand_Master_Interlocking'){
            customSettingRecords = getCustomSettingRecords('AVC_and_Sand_Master_Interlocking__c');
        }
        else if(recordTypeName == 'CONE_QM_PM'){
            customSettingRecords = getCustomSettingRecords('Cone_QM_and_PM__c');
        }
        else if(recordTypeName == 'QM_PM_Interlocking'){
            customSettingRecords = getCustomSettingRecords('QM_and_PM_Interlocking__c');
        }
        else if(recordTypeName == 'VSI'){
            customSettingRecords = getCustomSettingRecords('VSI__c');
        }
        else if(recordTypeName == 'Feeder'){
            customSettingRecords = getCustomSettingRecords('Feeder__c');
        }
        else if(recordTypeName == 'Screen_1'){
            customSettingRecords = getCustomSettingRecords('Screen_1__c');
        }
        else if(recordTypeName == 'Sand_Washer'){
            customSettingRecords = getCustomSettingRecords('Sand_Washer__c');
        }
        else if(recordTypeName == 'Ecowash'){
            customSettingRecords = getCustomSettingRecords('Ecowash__c');
        }
        else if(recordTypeName == 'Prowash'){
            customSettingRecords = getCustomSettingRecords('Prowash__c');
        }

        Integer index = 0;

        for(sObject csr:customSettingRecords){
            AM_SvrCheckpointsWrapper c = new AM_SvrCheckpointsWrapper();
            String statusLabel = 'CP_' + Integer.valueOf(csr.get('SL_No__c')) +'_Status__c';
            String statusRlcLabel;
            String remarksLabel;
            if(recordTypeName == 'AVC_Sand_Master_Interlocking' || recordTypeName == 'QM_PM_Interlocking'){
                statusRlcLabel = 'CP_' + Integer.valueOf(csr.get('SL_No__c')) +'_Status_RLC__c';
            }
            else{
                remarksLabel = 'CP_' + Integer.valueOf(csr.get('SL_No__c')) + '_Remarks__c';
            }
            c.slNo = Integer.valueOf(csr.get('SL_No__c'));
            c.checkPoint = (String)csr.get('Check_Points__c');
            c.parameter = (String)csr.get('Parameter__c');
            c.evaluationMethod = (String)csr.get('Evaluation_Method__c');
            c.status = (Boolean)equipment.get(statusLabel);
            if(recordTypeName == 'AVC_Sand_Master_Interlocking' || recordTypeName == 'QM_PM_Interlocking'){
                c.statusRlc = (Boolean)equipment.get(statusRlcLabel);
            }
            else{
                c.remarks = (String)equipment.get(remarksLabel);
            }
            c.idleLoad = false;
            c.stopCondition = false;
            c.driveArrangement = false;
            c.others = false;
            
            if(index == idleLoadIndex){
                c.idleLoad = true;
            }
            else if(index == stopConditionIndex){
                c.stopCondition = true;
            }
            else if(index == driveArrangementIndex){
                c.driveArrangement = true;
            }
            else if(index == othersIndex){
                c.others = true;
            }
            wrapper.add(c);
            index++;
        }
        System.debug(wrapper);
        return wrapper;
    }

    public static List<sObject> getCustomSettingRecords(String objectName){
        String queryString = 'SELECT Id, Name, SL_No__c, Check_Points__c, Parameter__c, Evaluation_Method__c FROM '+ objectName + ' ORDER BY SL_No__c ASC';
        List <sObject> sList = Database.query(queryString);
        return sList;
    }

    public class ChildPagesWrapper{
        public String equipmentName                         { get; set; }
        public UE_and_MP_Service_Report__c equipmentDetails { get; set; }
        public List<AM_SvrCheckpointsWrapper> checkpointsDetails  { get; set; }
        public ChildPagesWrapper(){
            this.equipmentDetails = new UE_and_MP_Service_Report__c();
            this.checkpointsDetails = new List<AM_SvrCheckpointsWrapper>();
        }
    }

    private DateTime convertToUserTimeZone(DateTime utcDateTime) {
        if (utcDateTime != null) {
            // Get the current user's time zone
            TimeZone userTimeZone = UserInfo.getTimeZone();
            return utcDateTime.addSeconds(userTimeZone.getOffset(utcDateTime) / 1000);
        }
        return null;
    }
}