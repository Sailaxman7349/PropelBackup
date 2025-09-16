public with sharing class AM_TrainingPDFExtension {
    public Case currentCase { get;Set; }
    public List<Trainee_Details__c> traineeDetails{ get;set;}
    public Integer serialNo {get;set;}
     public String imageURL { get; set; }

    public AM_TrainingPDFExtension() {
        Id currentPageId = apexpages.currentpage().getparameters(). get('id');
        this.imageURL = ApexPages.currentPage().getParameters().get('imageURL');
        List<Case> CaseList = [Select id FROM Case WHERE Id =:currentPageId];
        this.currentCase = CaseList[0];
        serialNo = 1;
        traineeDetails = [SELECT Id,Trainee_Name__c,Designation__c,Phone__c,Email__c FROM Trainee_Details__c WHERE Case__c = :this.currentCase.Id];
    }
    public Integer getNextSerialNumber() {
        return serialNo;
    }
}