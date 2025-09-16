public with sharing class AM_CreateCasesFromEquipmentDispatches {
    public static void execute(List<Equipment_Gate_Dispatch__c> dispatchList) {
        List<Case> casesToInsert = new List<Case>();
        Id recordTypeId = AM_RecordTypeFactory.getRecordTypeIdByDevName(AM_Constants.CASE_OBJECTNAME, AM_Constants.CASE_RECORDTYPE);   
        
        for (Equipment_Gate_Dispatch__c dispatch : dispatchList) {
            if (dispatch.Document_Type__c == AM_Constants.DOCUMENT_TYPE_ZDF2 || dispatch.Document_Type__c == AM_Constants.DOCUMENT_TYPE_ZTF2) {
            Case newCase = new Case();
            newCase.Equipment_Gate_Dispatch__c = dispatch.Id;
            newCase.RecordTypeId = recordTypeId;
            newCase.Status = AM_Constants.NEW_CASE_STATUS;
            newCase.Shipping_Country__c = dispatch.Shipping_Country__c;
            newCase.Shipping_District__c = dispatch.SH_District__c;
            newCase.Shipping_Name__c = dispatch.SH_Name__c;
            newCase.Shipping_Post_Code__c = dispatch.SH_Post_Code__c;
            newCase.Shipping_State__c = dispatch.SH_State__c;            

            if (dispatch.Customer_Code__c != null){
            List<Account> accounts = [SELECT Id FROM Account WHERE SAP_Customer_Number__c = :dispatch.Customer_Code__c LIMIT 1];
            	if (!accounts.isEmpty()) {
                newCase.AccountId = accounts[0].Id;
            	}
            }
            

            casesToInsert.add(newCase);
            }
        }

        if (!casesToInsert.isEmpty()) {
            try {
                insert casesToInsert;
            } catch (DmlException e) {
            }
        }
    }
}