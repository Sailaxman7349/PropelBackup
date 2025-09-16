public class AM_GetStockDetails {
    
    public class SAPResponse {
        @AuraEnabled
        public List<StockRecord> STOCK;
    }

    public class StockRecord {
        @AuraEnabled public String WERKS;
        @AuraEnabled public String MATNR;
        @AuraEnabled public String SLOC;
        @AuraEnabled public String BATCH;
        @AuraEnabled public Double UNRESSTK;
        @AuraEnabled public Double QLTSTK;
        @AuraEnabled public Double TRASTK;
        @AuraEnabled public Double BLKSTK;
        @AuraEnabled public Double BLKSTKRET;
    }

    @AuraEnabled(cacheable=true)
    public static LWCServerCalloutWrapper getMaterialStock(List<String> matnrList, String plant, List<String> slocList) {
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            String endpoint = AM_UtilClass.getEndpoint(AM_Constants.MB52);

            Map<String, Object> requestBody = new Map<String, Object>{
                'MATNR' => matnrList,
                'PLANT' => new List<String>{plant},
                'SLOC' => slocList
            };

            String jsonBody = JSON.serialize(requestBody);

            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('POST');
            String username = AM_UtilClass.getUserName(AM_Constants.MB52);
            String password = AM_UtilClass.getPassword(AM_Constants.MB52);
            String auth = username + ':' + password;
            String encodedAuth = EncodingUtil.base64Encode(Blob.valueOf(auth));
        
            req.setHeader('Authorization', 'Basic ' + encodedAuth);
            req.setHeader('Content-Type', 'application/json');
            req.setBody(jsonBody);
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            if (res.getStatusCode() == 200) {
                SAPResponse sapResponse = (SAPResponse) JSON.deserialize(res.getBody(), SAPResponse.class);
                wrapper.isSuccess = true;
                wrapper.result = sapResponse.STOCK;
                System.debug('wrapper.result: ' + wrapper.result);
            
            } else {
                wrapper.isSuccess = false;
                wrapper.errorMsg = 'Error: ' + res.getStatusCode() + ' - ' + res.getStatus();
                wrapper.messageList.add(wrapper.errorMsg);
                system.debug('wrapper.messageList'+wrapper.messageList);
            }
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = 'Exception: ' + e.getMessage();
            wrapper.messageList.add(wrapper.errorMsg);
            wrapper.exceptionStackTrace = e.getStackTraceString();
            system.debug('wrapper.exceptionStackTrace'+wrapper.exceptionStackTrace);
            system.debug('wrapper.messageList'+wrapper.messageList);
            system.debug('wrapper.errorMsg'+wrapper.errorMsg);
        }
        return wrapper;
    }
}