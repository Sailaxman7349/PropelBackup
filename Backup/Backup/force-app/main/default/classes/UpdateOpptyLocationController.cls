public without sharing  class UpdateOpptyLocationController {
    @AuraEnabled(cacheable = false)
    public static LWCServerCalloutWrapper updateGeoLocation(String recordId, String latitude, String longitude){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            Opportunity opptyRecord = new Opportunity();
            opptyRecord.Id = recordId;
            opptyRecord.Latitude_and_Longitude__Latitude__s = Decimal.valueOf(latitude);
            opptyRecord.Latitude_and_Longitude__Longitude__s = Decimal.valueOf(longitude);
            Database.SaveResult sr = Database.update(opptyRecord, true);
            System.debug('sr : ' + sr);
            if(sr.isSuccess() == true){
                wrapper.isSuccess = true;
            }
        } catch (Exception e) {
            wrapper.errorMsg = e.getMessage();
            wrapper.isSuccess = false;
            
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }
}