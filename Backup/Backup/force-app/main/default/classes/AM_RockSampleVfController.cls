public with sharing class AM_RockSampleVfController {
    public Rock_Sample_Collection_Report__c rscRecord           { get; set; }
    public String imageURL                                      { get; set; }
    public List<AM_RockSamplesListWrapper> samplesListWrapper   { get; set; }

    public AM_RockSampleVfController(){
        this.imageURL = ApexPages.currentPage().getParameters().get('imageURL');
        Id caseId = ApexPages.CurrentPage().getParameters().get('id');
        List<Rock_Sample_Collection_Report__c> rscList = [SELECT Id, Name, Case__c, Case__r.Complaint_Activity_Id__c, Case__r.CaseNumber, Case__r.Asset.Date_of_Commission__c, Case__r.Account.Name, Case__r.Contact.Name, Case__r.ContactMobile, Case__r.Contact.Designation__c, Case__r.Region__c, Case__r.Commissioning_Date__c, Case__r.Plant__r.Plant_Type__c, Case__r.Plant__r.Name, Case__r.Plant__r.Plant_Address1__c, Case__r.Plant__r.Plant_Address_2__c, Case__r.Plant__r.Plant_Address_3__c, Case__r.Plant__r.Plant_City__c, Case__r.Plant__r.Plant_Country__c, Case__r.Plant__r.Plant_Pincode__c, Case__r.Plant__r.Plant_State__c, Case__r.Plant__r.Plant_District__c, Case__r.Plant__r.Service_Region__c, Case__r.Plant__r.TPH_Plant_Capacity__c, CreatedBy.Name, Service_Engineer_Mobile_No__c, Output_machine_1__c, Output_machine_2__c, Output_machine_3__c, Output_machine_4__c, Output_machine_5__c, Output_machine_6__c, Output_machine_7__c, Output_machine_8__c, Output_machine_9__c, Output_machine_10__c, Rock_sample_type_1__c, Rock_sample_type_2__c, Rock_sample_type_3__c, Rock_sample_type_4__c, Rock_sample_type_5__c, Rock_sample_type_6__c, Rock_sample_type_7__c, Rock_sample_type_8__c, Rock_sample_type_9__c, Rock_sample_type_10__c, No_of_sample_1__c, No_of_sample_2__c, No_of_sample_3__c, No_of_sample_4__c, No_of_sample_5__c, No_of_sample_6__c, No_of_sample_7__c, No_of_sample_8__c, No_of_sample_9__c, No_of_sample_10__c, Weight_of_the_sample_1__c, Weight_of_the_sample_2__c, Weight_of_the_sample_3__c, Weight_of_the_sample_4__c, Weight_of_the_sample_5__c, Weight_of_the_sample_6__c, Weight_of_the_sample_7__c, Weight_of_the_sample_8__c, Weight_of_the_sample_9__c, Weight_of_the_sample_10__c, Total_No_of_Samples__c, Total_Weight_of_the_Sample__c FROM Rock_Sample_Collection_Report__c WHERE Case__c =: caseId LIMIT 1];
        this.rscRecord = rscList.get(0);
        this.samplesListWrapper = new List<AM_RockSamplesListWrapper>();

        for (Integer i = 0; i < 10; i++) {
            Integer rowNo = i + 1;
            String outputMachineApi = 'Output_machine_' + rowNo + '__c';
            String rockSampleApi = 'Rock_sample_type_' + rowNo + '__c';
            String noOfSampleApi = 'No_of_sample_' + rowNo + '__c';
            String weightApi = 'Weight_of_the_sample_' + rowNo + '__c';

            AM_RockSamplesListWrapper wrapper = new AM_RockSamplesListWrapper();
            wrapper.outputMachine = (String)this.rscRecord.get(outputMachineApi);
            wrapper.rockSampleType = (String)this.rscRecord.get(rockSampleApi);
            wrapper.noOfSamples = (Decimal)this.rscRecord.get(noOfSampleApi);
            wrapper.weightOfTheSample = (Decimal)this.rscRecord.get(weightApi);

            this.samplesListWrapper.add(wrapper);
        }
    }
}