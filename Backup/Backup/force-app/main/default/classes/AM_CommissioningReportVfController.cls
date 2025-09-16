public with sharing class AM_CommissioningReportVfController {
    public Case caseRecord    { get; set; }
    public String imageURL    { get; set; }

    public AM_CommissioningReportVfController() {
        this.imageURL = ApexPages.currentPage().getParameters().get('imageURL');
        Id caseId = ApexPages.CurrentPage().getParameters().get('id');
        List<Case> caseList = [SELECT Id, Account.Name, CaseNumber, Complaint_Activity_Id__c, Contact.Name, Contact.Designation__c, ContactMobile, Plant__r.Name, Plant__r.Plant_Address1__c, Plant__r.Plant_Address_2__c, Plant__r.Plant_Address_3__c, Plant__r.Plant_District__c, Plant__r.Service_Region__c, Plant__r.Plant_Pincode__c, Plant__r.Plant_City__c, Plant__r.Plant_State__c, Plant__r.Plant_Country__c, Completion_Date_of_Erection__c, Completion_Date_of_Commissioning__c, Project_Engineer_Name__c, Project_Engineer_Mobile_No__c FROM Case WHERE Id = :caseId LIMIT 1];
        this.caseRecord = caseList.get(0);
    }
}