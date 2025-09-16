public with sharing class AM_SAPOrderCalloutDAO {
    public AM_SAPOrderCalloutDataObject dataObject {get;set;}
    public AM_SAPOrderCalloutDAO(String mode, Order ord, Map<String, String> configValuesMap, Map<String, String> changedValuesMap) {
        dataObject = new AM_SAPOrderCalloutDataObject(mode, ord,configValuesMap,changedValuesMap);
    }
    public String getRequestBody() {
        return dataObject.getJSON();
    }
}