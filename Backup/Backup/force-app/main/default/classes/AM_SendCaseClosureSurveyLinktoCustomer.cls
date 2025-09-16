public class AM_SendCaseClosureSurveyLinktoCustomer {

    public class CaseClosureRequest {
        @InvocableVariable(required=true)
        public String toPhone;
        
        @InvocableVariable(required=true)
        public String name;
        
        @InvocableVariable(required=true)
        public String caseNumber;
        
        @InvocableVariable(required=true)
        public String caseStage;
        
        @InvocableVariable(required=true)
        public String caseActivityId;
        
        @InvocableVariable(required=true)
        public String surveyLink;
        
        @InvocableVariable(required=true)
        public String companyName;
    }

    @InvocableMethod(label='Send Case Closure SurveyLink to Customer' description='Send Case Closure SurveyLink to Customer')
    public static void sendWhatsAppTemplateToCustomer(List<CaseClosureRequest> requests) {
        List<WhatsApp_Messages__c> messagesToUpsert = new List<WhatsApp_Messages__c>();

        for (CaseClosureRequest req : requests) {
            if (String.isEmpty(req.toPhone)) {
                continue;
            }

            String body = '{' +
                '    "messaging_product": "whatsapp",' +
                '    "recipient_type": "individual",' +
                '    "to": "'+req.toPhone+'",' +
                '    "type": "template",' +
                '    "template": {' +
                '        "name": "case_closure_template",' +
                '        "language": {' +
                '            "code": "en"' +
                '        },' +
                '        "components": [' +
                '            {' +
                '                "type": "body",' +
                '                "parameters": [' +
                '                    {' +
                '                        "type": "text",' +
                '                        "text": "'+req.name+'"' +
                '                    },' +
                '                    {' +
                '                        "type": "text",' +
                '                        "text": "'+req.caseNumber+'"' +
                '                    },' +
                '                    {' +
                '                        "type": "text",' +
                '                        "text": "'+req.caseStage+'"' +
                '                    },' +
                '                    {' +
                '                        "type": "text",' +
                '                        "text": "'+req.caseActivityId+'"' +
                '                    },' +
                '                    {' +
                '                        "type": "text",' +
                '                        "text": "'+req.surveyLink+'"' +
                '                    },' +
                '                    {' +
                '                        "type": "text",' +
                '                        "text": "'+req.companyName+'"' +
                '                    }' +
                '                ]' +
                '            }' +
                '        ]' +
                '    }' +
                '}';

            HttpRequest httpReq = new HttpRequest();
            httpReq.setEndpoint('https://graph.facebook.com/v20.0/416555444874675/messages');
            httpReq.setMethod('POST');
            httpReq.setHeader('Content-Type', 'application/json');
            httpReq.setHeader('Authorization', 'Bearer ' + System.Label.WHATSAPPACCESSTOKEN);
            httpReq.setBody(body);

            Http http = new Http();
            try {
                HttpResponse response = http.send(httpReq);
                if (response.getStatusCode() == 200) {
                    System.debug('Successful!');
                    AM_WhatsAppUtils responseFromWA = (AM_WhatsAppUtils) JSON.deserialize(response.getBody(), AM_WhatsAppUtils.class);

                    WhatsApp_Messages__c salesforceMessage = new WhatsApp_Messages__c();
                    salesforceMessage.CustomerPhone__c = req.toPhone;
                    salesforceMessage.MessageID__c = responseFromWA.messages.get(0).id;
                    salesforceMessage.MessageType__c = 'Case Closure Survey Link';
                    salesforceMessage.Outgoing__c = True;
                    salesforceMessage.AgentName__c = UserInfo.getFirstName() + ' ' + UserInfo.getLastName();
                    salesforceMessage.MessageContent__c = body;

                    messagesToUpsert.add(salesforceMessage);
                } else {
                    System.debug('Failed to send message. Status: ' + response.getStatusCode() + ', Response: ' + response.getBody());
                }
            } catch (System.CalloutException ex) {
                System.debug('CalloutException Executed: ' + ex.getMessage());
                System.debug('CalloutException StackTrace: ' + ex.getStackTraceString());
            } catch (System.Exception ex) {
                System.debug('System.Exception Executed: ' + ex.getMessage());
                System.debug('System.Exception StackTrace: ' + ex.getStackTraceString());
            }
        }

        if (!messagesToUpsert.isEmpty()) {
            upsert messagesToUpsert;
        }
    }
}