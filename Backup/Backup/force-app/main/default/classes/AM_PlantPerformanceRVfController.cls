public with sharing class AM_PlantPerformanceRVfController {
    public Plant_Performance_Report__c pprRecord    { get; set; }
    public List<Plant_Performance_Report_LineItem__c> pprLineItemList { get; set; }
    public String imageURL                          { get; set; }
    public DateTime caseCreatedDate { get; set; }

    public AM_PlantPerformanceRVfController(){
        this.imageURL = ApexPages.currentPage().getParameters().get('imageURL');
        Id caseId = ApexPages.CurrentPage().getParameters().get('id');
        List<Plant_Performance_Report__c> pprList = [SELECT Id, Name, Case__r.Engineer_Reached_Date__c, Case__r.CaseNumber, Case__r.Plant__r.Name, Case__r.Complaint_Activity_Id__c, Case__r.ContactPhone, Case__r.Plant__r.Service_Region__c, Case__r.Plant__r.Plant_Address1__c, Case__r.Plant__r.Plant_Address_2__c, Case__r.Plant__r.Plant_Address_3__c, Case__r.Plant__r.Plant_City__c, Case__r.Plant__r.Plant_State__c, Case__r.Plant__r.Plant_Country__c, Case__r.Plant__r.Plant_Pincode__c, Case__r.CreatedDate, Case__r.Account.Name, Case__r.Account.Billing_Address_1__c, Case__r.Account.Billing_Address_2__c, Case__r.Account.Billing_Address_3__c, Case__r.Account.Billing_Area__c, Case__r.Account.Billing_District__c, Case__r.Account.BillingState__c, Case__r.Account.Billing_Postal_Code__c, Case__r.Account.BillingCountry__c, Case__r.Contact.Name, Case__r.ContactMobile, Case__r.Contact.Designation__c, Case__r.ContactEmail, Case__r.Plant__r.TPH_Plant_Capacity__c, Case__r.Stage__c, Case__r.Plant__r.Stage__c, Case__r.Scope_of_the_Plant__c, Date_Time_of_Completion__c, Plant_Total_Running_Hours__c, Case__c, Plant_Total_Production_Till_Date_Tons__c, Commissioning_Date_Month__c, Model__c, Rock_Specific_Gravity_Bulk_Density__c, Application__c, Feed_Gradation_Actual__c, Product_Output_1__c, Product_Output_2__c, Product_Output_3__c, Designed_1__c, Designed_2__c, Designed_3__c, Remarks__c, Customer_Remarks_if_any__c, JawCrusher_Model__c, JawCursher_OSS_Fix_Teeth_to_Mov_Groove__c, JawCrusher_Fix_Mov_Jaw_Teeth_Height__c, JawCrusher_Load_Current_Amps__c, ConeCrusher1_Model__c, ConeCrusher1_CSS_mm__c, ConeCrusher1_A_Dimension_mm__c, ConeCrusher1_Load_Current_Amps__c, ConeCrusher2_Model__c, ConeCrushr2_CSS_mm__c, ConeCrusher2_A_Dimension_mm__c, ConeCrusher2_Load_Current_Amps__c, VSI_Model__c, VSI_Parallel_Flow_Yes_No__c, VSI_Rotor_Tip_Speed_m_s__c, VSI_Load_Current_Amps__c, GrizzlyFeeder_Model__c, GrizzlyFeeder_Opening_Size_mm__c, GrizzlyFeeder_Scalp_BC_Running__c, GrizzlyFeeder_1st_Deck_Mesh_Size__c, GrizzlyFeeder_2nd_Deck_Mesh_Size__c, GrizzlyScreen_Model__c, GrizzlyScreen_Scalp_BC_Running__c, GrizzlyScreen_1st_Deck_Mesh_Size__c, GrizzlyScreen_2nd_Deck_Mesh_Size__c, Screen1_Model__c, Screen1_1st_Deck_Mesh_Size__c, Screen1_2nd_Deck_Mesh_Size__c, Screen1_3rd_Deck_Mesh_Size__c, Screen1_4th_Deck_Mesh_Size__c, Screen2_Model__c, Screen2_1st_Deck_Mesh_Size__c, Screen2_2nd_Deck_Mesh_Size__c, Screen2_3rd_Deck_Mesh_Size__c, Screen2_4th_Deck_Mesh_Size__c, Screen3_Model__c, Screen3_1st_Deck_Mesh_Size__c, Screen3_2nd_Deck_Mesh_Size__c, Screen3_3rd_Deck_Mesh_Size__c, Screen3_4th_Deck_Mesh_Size__c, Screen4_Model__c, Screen4_1st_Deck_Mesh_Size__c, Screen4_2nd_Deck_Mesh_Size__c, Screen4_3rd_Deck_Mesh_Size__c, Screen4_4th_Deck_Mesh_Size__c, Screen5_Model__c, Screen5_1st_Deck_Mesh_Size__c, Screen5_2nd_Deck_Mesh_Size__c, Screen5_3rd_Deck_Mesh_Size__c, Screen5_4th_Deck_Mesh_Size__c, Washer_Model__c, Washer_Bucket_Speed_rpm__c, Washer_No_of_Pump_Type__c, Washer_Pump_Flow__c, Operational_Team_Details__c, Feeding_By__c, GrizzlyScreen_Opening_Size_mm__c FROM Plant_Performance_Report__c WHERE Case__c =: caseId LIMIT 1];
        caseCreatedDate = convertToUserTimeZone(pprList.get(0).Case__r.CreatedDate);
        pprList.get(0).Case__r.Engineer_Reached_Date__c = convertToUserTimeZone(pprList.get(0).Case__r.Engineer_Reached_Date__c);
        pprList.get(0).Date_Time_of_Completion__c = convertToUserTimeZone(pprList.get(0).Date_Time_of_Completion__c);
        this.pprRecord = pprList.get(0);

        this.pprLineItemList = [SELECT Id, Name, BC_Number__c, Conveyor_Identification__c, Sample_Product_Name__c, Speed__c, Material_Weight_Sample_1__c, Material_Weight_Sample_2__c, Material_Weight_Sample_3__c, Material_Weight_Sample_4__c, Capacity_Gradation__c, Capacity_TPH__c, Capacity_Percentage__c, Sample_1_tph__c, Sample_1_Percentage__c, Sample_2_tph__c, Sample_2_Percentage__c, Plant_Performance_Report__c FROM Plant_Performance_Report_LineItem__c WHERE Plant_Performance_Report__c = :pprList.get(0).Id ORDER BY CreatedDate ASC];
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