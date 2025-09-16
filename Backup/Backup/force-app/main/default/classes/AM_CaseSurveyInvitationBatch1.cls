public class AM_CaseSurveyInvitationBatch1 implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {
    private List<Case> successCases = new List<Case>();
    private List<Case> failedCases = new List<Case>();
    private List<WhatsApp_Messages__c> whatsAppMessages = new List<WhatsApp_Messages__c>();

    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, Complaint_Activity_Id__c, Status, CaseNumber, Contact_Name__c, 
                   ClosedDate, Survey_Invitation_Sent__c, Case_Stage__c, 
                   Survey_Invitation_URL__c, WhatsApp_Survey_Invitation_Sent__c, 
                   Contact_WhatsApp_Number__c
            FROM Case 
            WHERE Survey_Invitation_URL__c != null 
            AND Case_Stage__c = 'Closed' 
            AND WhatsApp_Survey_Invitation_Sent__c = false 
            AND Survey_Invitation_Sent__c = true
        ]);
    }

    public void execute(Database.BatchableContext BC, List<Case> cases) {
        AM_SendCaseClosureSurveyHandler handler = new AM_SendCaseClosureSurveyHandler(cases);
        successCases.addAll(handler.successCases);
        failedCases.addAll(handler.failedCases);
        whatsAppMessages.addAll(handler.whatsAppMessages);
    }

    public void finish(Database.BatchableContext BC) {
        if (!whatsAppMessages.isEmpty()) {
            upsert whatsAppMessages;
        }
        if (!successCases.isEmpty()) {
            upsert successCases;
        }
        if (!failedCases.isEmpty()) {
            upsert failedCases;
        }
    }
}