@RestResource(urlMapping='/whatsapp/webhooks/v1/*')
global without sharing class AM_WhatsAppWebhook {
    
    
    @HttpGet
    global static void doGet() {
        RestResponse response = RestContext.response;
        RestRequest request = RestContext.request;
        if(request.params.get(AM_Constants.HUB_VERIFY_TOKEN) == AM_Constants.WHATSAPP_TOKEN){
            response.responseBody = Blob.valueOf( request.params.get(AM_Constants.HUB_CHALLENGE) );
        }
    }
    
    @HttpPost
    global static void doPost() {
        
        RestResponse response = RestContext.response;
        response.addHeader(AM_Constants.CONTENT_TYPE,AM_Constants.APPLICATION_JSON);
        String responseString = RestContext.request.requestBody.toString();
        Map<String, String> headers = RestContext.request.headers;
        String responseValid = validateWhatsAppSignature(RestContext.request, responseString);
        
        if(responseValid == AM_Constants.SIGNATURE_VALID_MESSAGE){
            System.debug(System.LoggingLevel.DEBUG, ' Headers Response From WhatsApp \n  '+ JSON.serialize(headers) );
            System.debug(System.LoggingLevel.DEBUG, ' Response From WhatsApp \n  '+ responseString);
            String finalResponseString = responseString.replaceAll(AM_Constants.TYPE_VAR, AM_Constants.TYPEX_VAR);
            AM_WhatsAppMessage parentMessage = (AM_WhatsAppMessage)JSON.deserialize( finalResponseString, AM_WhatsAppMessage.class);
            List<AM_WhatsAppMessage.entry> messageEntries = parentMessage.entry;
            if(messageEntries != null && messageEntries.size() > 0){
                AM_WhatsAppMessage.entry entryMessage = messageEntries.get(0);
                List<AM_WhatsAppMessage.changes> changeMessages = entryMessage.changes;
                if(changeMessages != null && changeMessages.size() > 0){
                    AM_WhatsAppMessage.changes changeMessage = changeMessages.get(0);
                    List<AM_WhatsAppMessage.contacts> contactList = changeMessage.value.contacts;
                    List<AM_WhatsAppMessage.messages> messageList = changeMessage.value.messages;
                    AM_WhatsAppMessage.metadata metadata = changeMessage.value.metadata;
                    WhatsApp_Messages__c salesforceMessage = new WhatsApp_Messages__c();
                    salesforceMessage.BusinessPhoneNumber__c = metadata != null ? metadata.display_phone_number : null;
                    
                    if(contactList != null && contactList.size() > 0){
                        AM_WhatsAppMessage.contacts contact = contactList.get(0);
                        salesforceMessage.CustomerPhone__c = contact.wa_id;
                        salesforceMessage.CustomerName__c = contact.profile.name;
                    }
                    
                    if(messageList != null && messageList.size() > 0){
                        AM_WhatsAppMessage.messages message = messageList.get(0);
                        salesforceMessage.MessageID__c = message.id;
                        salesforceMessage.MessageType__c = message.typex;
                        salesforceMessage.MessageSentTime__c = System.now();
                        salesforceMessage.MessageContent__c = message.text != null? message.text.body : null;
                        upsert salesforceMessage MessageID__c;
                        
                        WA_Message_Event__e platformEvent = new WA_Message_Event__e();
                        platformEvent.Message_Id__c = salesforceMessage.Id;
                        platformEvent.Customer_Phone__c = salesforceMessage.CustomerPhone__c;
                        Eventbus.publish( platformEvent );
                        
                    }
                    
                }
            }
        }else{
            response.responseBody = Blob.valueOf(AM_Constants.SUCCESS_FALSE_VAR1+responseValid+AM_Constants.SUCCESS_FALSE_VAR2);
            response.statusCode = AM_Constants.RESPONSE_CODE_401_I;
            return;
        }
        
        response.statusCode = AM_Constants.RESPONSE_CODE_200_I;
        response.responseBody = Blob.valueOf(AM_Constants.SUCCESS_TRUE_VAR);
    }
    
    private static String validateWhatsAppSignature(RestRequest request, String responseString) {
        Map<String, String> headers = request.headers;
        
        String whatsAppSignature = headers.get(AM_Constants.XHUB_SIGNATURE_256_VAR);
        
        String whatsAppPayload = RestContext.request.requestBody.toString();
        
        String whatsAppSecret = System.Label.WHATSAPPSECRET;
        Blob signedPayload = Crypto.generateMac(AM_Constants.HMAC256_VAR, Blob.valueOf(whatsAppPayload), Blob.valueOf( whatsAppSecret ));
        
        String encodedPayload = AM_Constants.SHA256_VAR+EncodingUtil.convertToHex(signedPayload);
        
        String response = (encodedPayload == whatsAppSignature)? AM_Constants.SIGNATURE_VALID_MESSAGE : AM_Constants.SIGNATURE_NOT_VALID_MESSAGE;
        return response;
    }
}