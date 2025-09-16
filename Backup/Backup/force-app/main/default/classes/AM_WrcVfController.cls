public with sharing class AM_WrcVfController {
    public List<WrcWrapper> allWrcPages   { get; set; }
    public List<Trainee_Details__c> traineeDetails { get; set; }
    public String imageURL                { get; set; }

    public AM_WrcVfController() {
        this.imageURL = ApexPages.currentPage().getParameters().get('imageURL');
        Id caseId = ApexPages.CurrentPage().getParameters().get('id');
        List<Trainee_Details__c> tdList = [SELECT Id, Name, Case__c, Designation__c, Email__c, Phone__c, Trainee_Name__c, Attented__c FROM Trainee_Details__c WHERE Case__c = :caseId ORDER BY CreatedDate ASC];
        List<Warranty_Registration_Certificate__c> wrcList = [SELECT Id, Name, RecordType.DeveloperName, Activity__c, Activity__r.Complaint_Activity_Id__c, Activity__r.CaseNumber, Activity__r.Account.Name, Activity__r.Contact.Name, Activity__r.Contact.Designation__c, Activity__r.ContactMobile, Activity__r.ContactPhone, Activity__r.Plant__r.Name, Activity__r.Plant__r.Plant_Address1__c, Activity__r.Plant__r.Plant_Address_2__c, Activity__r.Plant__r.Plant_Address_3__c, Activity__r.Plant__r.Service_Region__c, Activity__r.Plant__r.Plant_District__c, Activity__r.Plant__r.Plant_City__c, Activity__r.Plant__r.Plant_State__c, Activity__r.Plant__r.Plant_Country__c, Activity__r.Plant__r.Plant_Pincode__c, CreatedBy.Name, Commissioning_Date__c, Customer_Phone_Number__c, Training_of_safety_Installations__c, Working_Operation_of_the_Equipment__c, Maintenance_of_the_Equipment__c, Erection_Date__c, Application__c, Power_Pack_SL_No__c, CL_1_Status__c, CL_2_Status__c, CL_3_Status__c, CL_4_Status__c, CL_6_Status__c, CL_7_Status__c, CL_9_Status__c, CL_10_Status__c, CL_11_Status__c, CL_12_Status__c, CL_13_Status__c, CL_14_Status__c, CL_5_Status__c, CL_8_Status__c, Machine_Type_Name__c, Machine_Model_Name__c, Machine_Serial_Number__c, WRC_Status_1__c, WRC_Status_2__c, WRC_Status_3__c, WRC_Status_4__c, WRC_Status_5__c, WRC_Status_6__c, WRC_Status_7__c, WRC_Status_8__c FROM Warranty_Registration_Certificate__c WHERE Activity__c =:caseId];

        this.traineeDetails = new List<Trainee_Details__c>();
        this.traineeDetails = tdList;
        this.allWrcPages = new List<WrcWrapper>();
        Integer count = 1;
        for(Warranty_Registration_Certificate__c wrc : wrcList){
            WrcWrapper wrapper = new WrcWrapper();
            String recordTypeName = wrc.RecordType.DeveloperName;
            
            if(wrc.RecordType.DeveloperName == 'JAW_AVJ'){
                wrapper.equipmentName = 'JAW CRUSHER';
            }
            else if(wrc.RecordType.DeveloperName == 'CONE_AVC_F'){
                wrapper.equipmentName = 'CONE AVC-F';
            }
            else if(wrc.RecordType.DeveloperName == 'CONE_QM_PM'){
                wrapper.equipmentName = 'CONE QM & PM';
            }
            else if(wrc.RecordType.DeveloperName == 'VSI_AVVI'){
                wrapper.equipmentName = 'VSI AVVI';
            }
            else if(wrc.RecordType.DeveloperName == 'VIBRATING_SCREEN'){
                wrapper.equipmentName = 'VIBRATING SCREEN';
            }
            else if(wrc.RecordType.DeveloperName == 'SAND_WASHER'){
                wrapper.equipmentName = 'SAND WASHER';
            }
            else if(wrc.RecordType.DeveloperName == 'GRIZZLY_FEEDER'){
                wrapper.equipmentName = 'GRIZZLY FEEDER';
            }
            else if(wrc.RecordType.DeveloperName == 'SEMI_MOBILE'){
                wrapper.equipmentName = 'SEMI MOBILE';
            }
            else if(wrc.RecordType.DeveloperName == 'STATIONARY'){
                wrapper.equipmentName = 'STATIONARY';
            }
            else if(wrc.RecordType.DeveloperName == 'ECO_WASH'){
                wrapper.equipmentName = 'ECO WASH';
            }
            
            wrapper.checkpointsDetails = checkpointsSetup(wrc, recordTypeName);
            wrapper.wrcRecord = wrc;
            wrapper.isLast = false;
            if(wrcList.size() == count){
                wrapper.isLast = true;
            }
            this.allWrcPages.add(wrapper);
            count++;
        }
    }

    public static List<AM_WrcCheckpointsWrapper> checkpointsSetup(Warranty_Registration_Certificate__c wrc, String recordTypeName){
        List<sObject> customSettingRecords = new List<sObject>();
        List<AM_WrcCheckpointsWrapper> wrapper = new List<AM_WrcCheckpointsWrapper>();

        if(wrc.RecordType.DeveloperName == 'JAW_AVJ'){
            customSettingRecords = getCustomSettingRecords('JAWAVJ_Wrc__c');
        }
        else if(wrc.RecordType.DeveloperName == 'CONE_AVC_F'){
            customSettingRecords = getCustomSettingRecords('ConeAvc_F_Wrc__c');
        }
        else if(wrc.RecordType.DeveloperName == 'CONE_QM_PM'){
            customSettingRecords = getCustomSettingRecords('ConeAvc_F_Wrc__c');
        }
        else if(wrc.RecordType.DeveloperName == 'VSI_AVVI'){
            customSettingRecords = getCustomSettingRecords('VSIAVVI_Wrc__c');
        }
        else if(wrc.RecordType.DeveloperName == 'VIBRATING_SCREEN'){
            customSettingRecords = getCustomSettingRecords('VIBRATINGSCREEN_Wrc__c');
        }
        else if(wrc.RecordType.DeveloperName == 'SAND_WASHER'){
            customSettingRecords = getCustomSettingRecords('SANDWASHER_Wrc__c');
        }
        else if(wrc.RecordType.DeveloperName == 'GRIZZLY_FEEDER'){
            customSettingRecords = getCustomSettingRecords('GRIZZLYFEEDER_Wrc__c');
        }
        else if(wrc.RecordType.DeveloperName == 'SEMI_MOBILE'){
            customSettingRecords = getCustomSettingRecords('SEMIMOBILE_Wrc__c');
        }
        else if(wrc.RecordType.DeveloperName == 'STATIONARY'){
            customSettingRecords = getCustomSettingRecords('STATIONARY_Wrc__c');
        }
        else if(wrc.RecordType.DeveloperName == 'ECO_WASH'){
            customSettingRecords = getCustomSettingRecords('ECOWASH_Wrc__c');
        }

        for(sObject cs : customSettingRecords){
            AM_WrcCheckpointsWrapper w = new AM_WrcCheckpointsWrapper();
            w.slNo = Integer.valueOf(cs.get('SL_No__c'));
            w.checkPoint = (String)cs.get('Description__c');
            w.status = (Boolean)wrc.get((String)cs.get('Field_Api_Name__c'));
            wrapper.add(w);
        }
        return wrapper;
    }

    public static List<sObject> getCustomSettingRecords(String objectName){
        String queryString = 'SELECT Id, Name, SL_No__c, Description__c, Field_Api_Name__c FROM '+ objectName + ' ORDER BY SL_No__c ASC';
        List <sObject> sList = Database.query(queryString);
        return sList;
    }

    public class WrcWrapper{
        public String equipmentName                                 { get; set; }
        public Warranty_Registration_Certificate__c wrcRecord       { get; set; }
        public List<AM_WrcCheckpointsWrapper> checkpointsDetails    { get; set; }
        public Boolean isLast                                       { get; set; }
        public WrcWrapper(){
            this.wrcRecord = new Warranty_Registration_Certificate__c();
            this.checkpointsDetails = new List<AM_WrcCheckpointsWrapper>();
        }
    }
}