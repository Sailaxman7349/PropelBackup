public without sharing class AM_REST_Client {

    public static String buildHeaders(Map<String, String> additionalHeaders) {
        Map<String, String> headers = new Map<String, String>();
        if (!additionalHeaders.isEmpty()) {
            headers.putAll(additionalHeaders);
        }
        // if (postApiRecord != null) {
        //     headers.put(AM_Constants.HEADER_CONTENT_TYPE,postApiRecord.Content_Type__c);
        //     headers.put(AM_Constants.HEADER_ACCEPT_TYPE,postApiRecord.Accept_Type__c);

        // }
        String headersString = '';
        for (String key : headers.keySet()) {
            String value = headers.get(key);
            headersString += key + ': ' + value + '\n';
        }
        system.debug('headersString'+headersString);
        return headersString;
        // headers : {
        //  "cookie" : "abc"
        //}
    }

    public static AM_JSONResponse performPost(String body,String endPoint,Map<String, String> postHeaders,String payload){

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endPoint);
        if(postHeaders != NULL){
            for(String key :postHeaders.keyset()){
                System.debug('@@@@@ key @@@@ '+key);
                System.debug('@@@@@ Value @@@@ '+postHeaders.get(key));
                request.setHeader(key,postHeaders.get(key));
            }
            //request.setHeader('Headers',buildHeaders(postHeaders));
        }
        request.setBody(body);
        AM_JSONResponse response = (AM_JSONResponse) AM_HttpCallout.doPost(request, AM_JSONResponse.class);
        return response;
    }

    public static AM_JSONResponse performPatch(String body,String endPoint,Map<String, String> postHeaders,String payload){

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endPoint);
        request.setBody(body);
        if(postHeaders != NULL){
            for(String key :postHeaders.keyset()){
                request.setHeader(key,postHeaders.get(key));
            }
            //request.setHeader('Headers',buildHeaders(postHeaders));
        }
        //request.setBody(payload);
        AM_JSONResponse response = (AM_JSONResponse) AM_HttpCallout.doPatch(request, AM_JSONResponse.class);

        return response;
    }

    public static AM_JSONResponse performGet(String endPoint,Map<String, String> postHeaders,String payload){

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endPoint);
        if(postHeaders != NULL){
            for(String key :postHeaders.keyset()){
                request.setHeader(key,postHeaders.get(key));
            }
            //request.setHeader('Headers',buildHeaders(postHeaders));
        }
        //request.setBody(payload);
        AM_JSONResponse response = (AM_JSONResponse) AM_HttpCallout.doGet(request, AM_JSONResponse.class);

        return response;
    }
}