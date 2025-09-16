public class AM_SendCaseClosureSurveyHandler {
    public List<Case> failedCases {get;set;}
    public List<Case> successCases {get;set;}
    public List<WhatsApp_Messages__c> whatsAppMessages {get;set;}
    public List<Case> caseList {get;set;}
    
    public AM_SendCaseClosureSurveyHandler(List<Case> cases) {
        this.caseList = cases;
        initVariables();
        processWhatsAppMessages();
    }
    
    private void initVariables() {
        this.failedCases = new List<Case>();
        this.successCases = new List<Case>();
        this.whatsAppMessages = new List<WhatsApp_Messages__c>();
    }
    
    private void processWhatsAppMessages() {
        for(Case cs : this.caseList) {
            processCase(cs);
        }
    }
    
    private void processCase(Case cs) {
        try {
            if (String.isBlank(cs.Contact_WhatsApp_Number__c)) {
                handleFailedCase(cs, 'No WhatsApp number');
                return;
            }

            AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest req = new AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest();
            req.toPhone = cs.Contact_WhatsApp_Number__c;
            req.name = cs.Contact_Name__c;
            req.caseNumber = cs.CaseNumber;
            req.caseStage = cs.Case_Stage__c;
            req.caseActivityId = cs.Complaint_Activity_Id__c;
            req.surveyLink = cs.Survey_Invitation_URL__c;
            req.companyName = 'Propel Industries';

            String body = buildWhatsAppRequest(req);
            HttpResponse response = sendWhatsAppRequest(body);

            if (response.getStatusCode() == 200) {
                handleSuccessCase(cs, response, body);
            } else {
                handleFailedCase(cs, 'WhatsApp API Error: ' + response.getStatusCode());
            }
        } catch(Exception e) {
            handleFailedCase(cs, e.getMessage());
        }
    }

    private String buildWhatsAppRequest(AM_SendCaseClosureSurveyLinktoCustomer.CaseClosureRequest req) {
        return JSON.serialize(new Map<String, Object>{
            'messaging_product' => 'whatsapp',
            'recipient_type' => 'individual',
            'to' => req.toPhone,
            'type' => 'template',
            'template' => new Map<String, Object>{
                'name' => 'case_closure_template',
                'language' => new Map<String, String>{'code' => 'en'},
                'components' => new List<Object>{
                    new Map<String, Object>{
                        'type' => 'body',
                        'parameters' => new List<Object>{
                            new Map<String, String>{'type' => 'text', 'text' => req.name},
                            new Map<String, String>{'type' => 'text', 'text' => req.caseNumber},
                            new Map<String, String>{'type' => 'text', 'text' => req.caseStage},
                            new Map<String, String>{'type' => 'text', 'text' => req.caseActivityId},
                            new Map<String, String>{'type' => 'text', 'text' => req.surveyLink},
                            new Map<String, String>{'type' => 'text', 'text' => req.companyName}
                        }
                    }
                }
            }
        });
    }

    private HttpResponse sendWhatsAppRequest(String body) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://graph.facebook.com/v20.0/416555444874675/messages');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', 'Bearer ' + System.Label.WHATSAPPACCESSTOKEN);
        req.setBody(body);
        return new Http().send(req);
    }

    private void handleSuccessCase(Case cs, HttpResponse response, String body) {
        AM_WhatsAppUtils responseFromWA = (AM_WhatsAppUtils)JSON.deserialize(response.getBody(), AM_WhatsAppUtils.class);
        WhatsApp_Messages__c msg = new WhatsApp_Messages__c(
            CustomerPhone__c = cs.Contact_WhatsApp_Number__c,
            MessageID__c = responseFromWA.messages[0].id,
            MessageType__c = 'Case Closure Survey Link',
            Outgoing__c = true,
            AgentName__c = UserInfo.getFirstName() + ' ' + UserInfo.getLastName(),
            MessageContent__c = body
        );
        whatsAppMessages.add(msg);
        
        cs.WhatsApp_Survey_Invitation_Sent__c = true;
        cs.WhatsApp_Error_Reason__c = '';
        successCases.add(cs);
    }

    private void handleFailedCase(Case cs, String errorMessage) {
        cs.WhatsApp_Survey_Invitation_Sent__c = false;
        cs.WhatsApp_Error_Reason__c = errorMessage;
        failedCases.add(cs);
    }
}