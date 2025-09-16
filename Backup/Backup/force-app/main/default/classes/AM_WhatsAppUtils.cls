public class AM_WhatsAppUtils {
    public static WhatsApp_Messages__c sendTextMessage(String messageContent, String toPhone){
        
        HttpRequest httpReq = new HttpRequest();
        httpReq.setEndpoint(AM_Constants.WHATSAPP_ENDPOINT_URL);
        httpReq.setMethod(AM_Constants.POST_METHOD);
        httpReq.setHeader(AM_Constants.CONTENT_TYPE, AM_Constants.APPLICATION_JSON);
        httpReq.setHeader(AM_Constants.AUTHORIZATION, AM_Constants.BEARER+System.Label.WHATSAPPACCESSTOKEN);
        
        String messageBody = '{'+
            '    "messaging_product": "whatsapp",'+
            '    "recipient_type": "individual",'+
            '    "to": "'+toPhone+'",'+
            '    "type": "text",'+
            '    "text": {'+
            '        "preview_url": false,'+
            '        "body": "'+messageContent+'"'+
            '    }'+
            '}';
        
        httpReq.setBody(messageBody);
        
        Http http = new Http();
        WhatsApp_Messages__c salesforceMessage = new WhatsApp_Messages__c();
        try{
            HttpResponse response = http.send(httpReq);
            System.debug('response!'+response);
            if( response.getStatusCode() == AM_Constants.RESPONSE_CODE_200_I ){
                System.debug('Successful!');
                WhatsAppApiResponse responseFromWA = (WhatsAppApiResponse) JSON.deserialize( response.getBody() , WhatsAppApiResponse.class);
                if (responseFromWA != null && responseFromWA.messages != null && !responseFromWA.messages.isEmpty()) {
                    salesforceMessage.MessageContent__c = messageContent;
                    salesforceMessage.CustomerPhone__c = toPhone;
                    salesforceMessage.MessageID__c = responseFromWA.messages.get(0).id;
                    salesforceMessage.MessageType__c = AM_Constants.text;
                    salesforceMessage.Outgoing__c = True;
                    salesforceMessage.AgentName__c = UserInfo.getFirstName()+' '+ UserInfo.getLastName();
                    upsert salesforceMessage MessageID__c;
                }
            } else {
                System.debug('toPhone!'+toPhone);
            }
        }catch(System.CalloutException ex){
            System.debug(' CalloutException Executed '+ ex.getStackTraceString() );
            System.debug(' CalloutException Executed '+ ex.getMessage() );
        }catch(System.Exception ex){
            System.debug(' System.Exception Executed '+ ex.getStackTraceString() );
        }
        return salesforceMessage;
    }
    

    
    public String messaging_product;
    public contacts[] contacts;
    public messages[] messages;
    public class contacts {
        public String input;
        public String wa_id;
    }
    public class messages {
        public String id;
    }
    
    public class WhatsAppApiResponse {
        public List<MessageInfo> messages;
    }
    
    public class MessageInfo {
        public String id;
    }
}