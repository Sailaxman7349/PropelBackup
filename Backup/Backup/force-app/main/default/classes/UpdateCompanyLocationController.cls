public without sharing  class UpdateCompanyLocationController {
    @AuraEnabled(cacheable = false)
    public static LWCServerCalloutWrapper updateGeoLocation(String recordId, String latitude, String longitude){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            Account accountRecord = new Account();
            accountRecord.Id = recordId;
            accountRecord.Latitude_Longitude__Latitude__s = Decimal.valueOf(latitude);
            accountRecord.Latitude_Longitude__Longitude__s = Decimal.valueOf(longitude);
            Database.SaveResult sr = Database.update(accountRecord, true);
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