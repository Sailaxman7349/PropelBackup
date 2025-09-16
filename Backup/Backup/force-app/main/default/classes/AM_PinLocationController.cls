public without sharing  class AM_PinLocationController {
    @AuraEnabled(cacheable=true)
    public static LWCServerCalloutWrapper getLocationDetails(String recordId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        List<AM_Travel__c> travelExpenseList = new List<AM_Travel__c>();
        try {
            travelExpenseList = [SELECT Id, Location__Latitude__s, Location__Longitude__s FROM AM_Travel__c WHERE Id=:recordId];
            if (!travelExpenseList.isEmpty()){
                wrapper.result = travelExpenseList.get(0);
                wrapper.isSuccess = true;
                System.debug('travelExpenseList : ' + wrapper.result);
            }
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            wrapper.exceptionObj = e.getCause();
            wrapper.exceptionStackTrace = e.getStackTraceString();
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper updateLocation(String recordId, Decimal latitude, Decimal longitude){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            List<AM_Travel__c> travelList = new List<AM_Travel__c>();
            AM_Travel__c travel = new AM_Travel__c();
            travel.Id = recordId;
            travel.Location__Latitude__s = latitude;
            travel.Location__Longitude__s = longitude;
            travelList.add(travel);
            Database.Update(travelList);
            wrapper.isSuccess = true;
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            wrapper.exceptionObj = e.getCause();
            wrapper.exceptionStackTrace = e.getStackTraceString();
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }
    @AuraEnabled(cacheable=true)
    public static LWCServerCalloutWrapper getLocationDetailsForService(Id recordId) {
        LWCServerCalloutWrapper response = new LWCServerCalloutWrapper();
        try {
            AM_Travel__c dar = [SELECT Location__Latitude__s, Location__Longitude__s, 
                                    Entry_DateTime__c, Exit_DateTime__c, 
                                    Entry_Location__Latitude__s, Entry_Location__Longitude__s,
                                    Exit_Location__Latitude__s, Exit_Location__Longitude__s
                                    FROM AM_Travel__c WHERE Id = :recordId];
                                    
            response.isSuccess = true;
            response.result = dar;
        } catch (Exception e) {
            response.isSuccess = false;
            response.errorMsg = e.getMessage();
            response.exceptionObj = e;
            response.exceptionStackTrace = e.getStackTraceString();
        }
        return response;
    }
    @AuraEnabled
    public static LWCServerCalloutWrapper updateEntryLocation(String recordId, Decimal latitude, Decimal longitude){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            List<AM_Travel__c> travelList = new List<AM_Travel__c>();
            AM_Travel__c travel = new AM_Travel__c();
            travel.Id = recordId;
            travel.Entry_Location__Latitude__s = latitude;
            travel.Entry_Location__Longitude__s = longitude;
            travel.Entry_DateTime__c = System.now();
            travelList.add(travel);
            Database.Update(travelList);
            wrapper.isSuccess = true;
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            wrapper.exceptionObj = e.getCause();
            wrapper.exceptionStackTrace = e.getStackTraceString();
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }
    @AuraEnabled
    public static LWCServerCalloutWrapper updateExitLocation(String recordId, Decimal latitude, Decimal longitude){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            List<AM_Travel__c> travelList = new List<AM_Travel__c>();
            AM_Travel__c travel = new AM_Travel__c();
            travel.Id = recordId;
            travel.Exit_Location__Latitude__s = latitude;
            travel.Exit_Location__Longitude__s = longitude;
            travel.Exit_DateTime__c = System.now();
            travelList.add(travel);
            Database.Update(travelList);
            wrapper.isSuccess = true;
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            wrapper.exceptionObj = e.getCause();
            wrapper.exceptionStackTrace = e.getStackTraceString();
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }
}