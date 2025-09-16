public without sharing class AM_SAPCustomerCalloutHelper {
    public Static Map<String,String> getConfigValuesMap(String category) {
        Map<String,String>configValuesMap = new Map<String,String>();
        for(System_Configuration_Values__c keyValue : [SELECT Category__c,
                                                       Name,
                                                       Value__c
                                                       FROM System_Configuration_Values__c
                                                       WHERE  Category__c =: category
                                                      ]) {
                                                          configValuesMap.put(keyValue.Name, keyValue.Value__c);
                                                      }
        return configValuesMap;
    }
    public Static Map<Integer, SAP_Endpoint_End_URL__mdt> getEndpointMap(String Category, String environment) {
        Map<Integer, SAP_Endpoint_End_URL__mdt> endPointMap = new Map<Integer, SAP_Endpoint_End_URL__mdt>();
        for(SAP_Endpoint_End_URL__mdt md : [SELECT Id,
                                            SAP_Endpoint__r.USERNAME__c,
                                            SAP_Endpoint__r.PASSWORD__c,
                                            SAP_Endpoint__r.LogFailureCallouts__c,
                                            SAP_Endpoint__r.LogSuccessfulCallouts__c,
                                            LAST_ENDPOINT_DESCRIPTION__c,
                                            SAP_Endpoint__r.ENVIRONMENT__c,
                                            SAP_Endpoint__r.Callout_For__c,
                                            Sequence__c,
                                            LastEndPoint__c,
                                            SAP_Endpoint__r.BaseURL__c,
                                            QualifiedApiName,
                                            Label,
                                            NamespacePrefix,
                                            Language,
                                            MasterLabel,
                                            DeveloperName
                                            FROM SAP_Endpoint_End_URL__mdt]) {
                                                if(md.SAP_Endpoint__r.Environment__c == environment &&
                                                   md.SAP_Endpoint__r.Callout_For__c == Category) {
                                                       md.LastEndPoint__c = md.LastEndPoint__c == NULL ? '':md.LastEndPoint__c;
                                                       md.LastEndPoint__c = md.SAP_Endpoint__r.BaseURL__c + md.LastEndPoint__c ;
                                                       endPointMap.put(Integer.valueOf(md.Sequence__c), md);
                                                   }
                                            }
        return endPointMap;
    }
    
    public Static AM_SAP_Callout_Log__c getOrderLostCalloutLog(String endPointUrl,
                                                               String requestJSON,
                                                               AM_JSONResponse response,
                                                               Order ord){
                                                                   AM_SAP_Callout_Log__c log = new AM_SAP_Callout_Log__c();
                                                                   log.Order__c = ord.Id;
                                                                   log.Callout_Name__c = 'SAP Order Lost Callout';
                                                                   log.Name = 'SAP Order Lost Callout'+System.now();
                                                                   log.Callout_Time__c = System.now();
                                                                   log.EndPoint__c = endPointUrl;
                                                                   log.RequestJSON__c = requestJSON;
                                                                   if(response!= NULL) {
                                                                       log.ResponseJSON__c = response.getBody();
                                                                       log.Status__c = response.getStatus();
                                                                       log.Successful__c = response.isSuccessful();
                                                                   }
                                                                   return log;
                                                               }
    
    public Static AM_SAP_Callout_Log__c getOrderCalloutLog2(String endPointUrl,
                                                            String requestJSON,
                                                            AM_JSONResponse response,
                                                            Order ord) {
                                                                AM_SAP_Callout_Log__c log = new AM_SAP_Callout_Log__c();
                                                                log.Order__c = ord.Id;
                                                                log.Callout_Name__c = 'SAP Order Callout';
                                                                log.Name = 'SAP Order Callout' + System.now();
                                                                log.Callout_Time__c = System.now();
                                                                log.EndPoint__c = endPointUrl;
                                                                log.RequestJSON__c = requestJSON;
                                                                
                                                                if(response != NULL) {
                                                                    log.ResponseJSON__c = response.getBody();
                                                                    log.Status__c = response.getStatus();
                                                                    System.debug('Response Body: ' + log.ResponseJSON__c);
                                                                    log.CalloutFailed__c = response.isSuccessful() == true ? false : true;
                                                                    log.Successful__c = response.isSuccessful();
                                                                    try {
                                                                        // First try to parse response
                                                                        Object parsedResponse = JSON.deserializeUntyped(response.getBody());
                                                                        
                                                                        if (parsedResponse instanceof List<Object>) {
                                                                            // Handle success response structure (list)
                                                                            List<Object> responseList = (List<Object>)parsedResponse;
                                                                            if (!responseList.isEmpty()) {
                                                                                Map<String, Object> jsonResponse = (Map<String, Object>)responseList[0];
                                                                                handleOrderResponse(jsonResponse, log, ord);
                                                                            }
                                                                        } else if (parsedResponse instanceof Map<String, Object>) {
                                                                            // Handle error response structure (single object)
                                                                            Map<String, Object> errorResponse = (Map<String, Object>)parsedResponse;
                                                                            handleOrderResponse(errorResponse, log, ord);
                                                                        }
                                                                    } catch (Exception e) {
                                                                        // Handle parsing errors
                                                                        log.Successful__c = false;
                                                                        log.Error_Message__c = 'Failed to parse response: ' + e.getMessage();
                                                                        handleOrderFailure(ord, response.getStatus());
                                                                    }
                                                                }
                                                                
                                                                return log;
                                                            }
    
    public Static AM_SAP_Callout_Log__c getCustomerCalloutLog(Integer sequence,
                                                              String endPointUrl,
                                                              String requestJSON,
                                                              AM_JSONResponse response,
                                                              Account act,
                                                              String uniqueIdentifer) {
                                                                  AM_SAP_Callout_Log__c log = new AM_SAP_Callout_Log__c();
                                                                  log.Account__c = act.Id;
                                                                  log.ParentExternalId__c = uniqueIdentifer;
                                                                  log.Callout_Name__c = 'SAP Customer Callout';
                                                                  log.Name = 'SAP Customer Callout' + System.now();
                                                                  log.Callout_Time__c = System.now();
                                                                  log.EndPoint__c = endPointUrl;
                                                                  log.RequestJSON__c = requestJSON;
                                                                  
                                                                  if(response != NULL) {
                                                                      log.ResponseJSON__c = response.getBody();
                                                                      log.Status__c = response.getStatus();
                                                                      
                                                                      try {
                                                                          // First try to parse as a list
                                                                          Object parsedResponse = JSON.deserializeUntyped(response.getBody());
                                                                          
                                                                          if (parsedResponse instanceof List<Object>) {
                                                                              // Handle success response structure (list)
                                                                              List<Object> responseList = (List<Object>)parsedResponse;
                                                                              if (!responseList.isEmpty()) {
                                                                                  Map<String, Object> jsonResponse = (Map<String, Object>)responseList[0];
                                                                                  handleCustomerResponse(jsonResponse, log, act);
                                                                              }
                                                                          } else if (parsedResponse instanceof Map<String, Object>) {
                                                                              // Handle error response structure (single object)
                                                                              Map<String, Object> errorResponse = (Map<String, Object>)parsedResponse;
                                                                              handleCustomerResponse(errorResponse, log, act);
                                                                          }
                                                                      } catch (Exception e) {
                                                                          // Handle parsing errors
                                                                          log.Successful__c = false;
                                                                          log.Error_Message__c = 'Failed to parse response: ' + e.getMessage();
                                                                      }
                                                                  }
                                                                  
                                                                  log.Sequence__c = sequence;
                                                                  return log;
                                                              }
    
    public static void handleOrderResponse(Map<String, Object> responseMap, AM_SAP_Callout_Log__c log, Order ord) {
        try {
            Object status = responseMap.get('STATUS');
            
            // Handle failure status
            if (STATUS == 'Fail') {
                handleOrderFailure(ord, JSON.serialize(responseMap));
                log.Successful__c = false;
                log.CalloutFailed__c = true;
                log.CalloutCount__c = log.CalloutCount__c == NULL ? 1 : log.CalloutCount__c + 1;
                log.Error_Message__c = String.valueOf(responseMap.get('MESSAGE'));
                return;
            }
            
            // Handle success case with sales order number
            if (responseMap.containsKey('SALES_ORDER_NUMBER')) {
                if (STATUS == 'Sucess') {
                    handleOrderSuccess(ord, responseMap);
                    log.Successful__c = true;
                    log.CalloutFailed__c = false;
                } else {
                    handleOrderFailure(ord, 'Invalid status: ' + status);
                    log.Successful__c = false;
                    log.CalloutFailed__c = true;
                    log.CalloutCount__c = log.CalloutCount__c == NULL ? 1 : log.CalloutCount__c + 1;
                    log.Error_Message__c = 'Invalid status: ' + status;
                }
            }
            // Handle error response structure
            else if (responseMap.containsKey('error') || responseMap.containsKey('ERROR')) {
                String errorMsg = String.valueOf(responseMap.get('error') != null ? 
                                                 responseMap.get('error') : responseMap.get('ERROR'));
                handleOrderFailure(ord, errorMsg);
                log.Successful__c = false;
                log.CalloutFailed__c = true;
                log.Error_Message__c = errorMsg;
            }
            // Handle unknown response structure
            else {
                String errorMsg = 'Unexpected response structure: ' + JSON.serialize(responseMap);
                handleOrderFailure(ord, errorMsg);
                log.Successful__c = false;
                log.CalloutFailed__c = true;
                log.Error_Message__c = errorMsg;
            }
        } catch (Exception e) {
            handleOrderFailure(ord, 'Error processing response: ' + e.getMessage());
            log.Successful__c = false;
            log.CalloutFailed__c = true;
            log.Error_Message__c = 'Error processing response: ' + e.getMessage();
        }
    }
    
    public static void handleCustomerResponse(Map<String, Object> responseMap, AM_SAP_Callout_Log__c log, Account act) {
        try {
            // Check for success response structure
            if (responseMap.containsKey('CUSTOMER_NUMBER')) {
                Object status = responseMap.get('STATUS');
                if (status == 'success' || status == 'Success' || status == 'SUCCESS') {
                    if (act.SAP_Customer_Number__c == NULL) {
                        act.SAP_Customer_Number__c = String.valueOf(responseMap.get('CUSTOMER_NUMBER'));
                    }
                    log.Successful__c = true;
                    log.CalloutFailed__c = false;
                    act.SAP_CustomerCalloutFailed__c = false;
                } else {
                    log.Successful__c = false;
                    log.CalloutFailed__c = true;
                    log.CalloutCount__c = log.CalloutCount__c == NULL ? 1 : log.CalloutCount__c + 1;
                    log.Error_Message__c = 'Status was not success: ' + status;
                    act.Is_Insert_Processed_For_SAP__c = false;
                }
            } 
            // Check for error response structure
            else if (responseMap.containsKey('error') || responseMap.containsKey('ERROR')) {
                log.Successful__c = false;
                log.CalloutFailed__c = true;
                Object errorMsg = responseMap.get('error');
                if (errorMsg == null) {
                    errorMsg = responseMap.get('ERROR');
                }
                log.Error_Message__c = String.valueOf(errorMsg);
                act.Is_Insert_Processed_For_SAP__c = false;
            }
            // Handle unknown response structure
            else {
                log.Successful__c = false;
                log.CalloutFailed__c = true;
                log.Error_Message__c = 'Unexpected response structure: ' + JSON.serialize(responseMap);
                act.Is_Insert_Processed_For_SAP__c = false;
            }
        } catch (Exception e) {
            log.Successful__c = false;
            log.CalloutFailed__c = true;
            log.Error_Message__c = 'Error processing response: ' + e.getMessage();
            act.Is_Insert_Processed_For_SAP__c = false;
        }
    }
    
    private static void handleOrderSuccess(Order ord, Map<String, Object> responseMap) {
        ord.SAP_Callout_Failed__c = false;
        ord.SAP_Callout_Failed_Reason__c = '';
        if (ord.SAP_Sale_Order_No__c == NULL) {
            ord.SAP_Sale_Order_No__c = String.valueOf(responseMap.get('SALES_ORDER_NUMBER'));
        }
    }
    
    private static void handleOrderFailure(Order ord, String failureReason) {
        ord.Status = 'Draft';
        ord.SAP_Callout_Failed__c = true;
        ord.SAP_Callout_Failed_Reason__c = failureReason;
        ord.Is_Insert_Processed_For_SAP__c = false;
    }    
}