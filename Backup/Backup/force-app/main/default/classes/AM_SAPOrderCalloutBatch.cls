/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 11-28-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public without sharing class AM_SAPOrderCalloutBatch {
/*    public List<Account> newAccountsList {get;set;}
    public Map<Id, Account> oldAccountMap {get;set;}
    private static AM_TriggerRecursionHandler recursionHandler = new AM_TriggerRecursionHandler();
    
    public AM_AccountTriggerHandler(List<Account> newAccountsListParam, Map<Id, Account> oldAccountMapParam) {
        this.newAccountsList = newAccountsListParam;
        this.oldAccountMap = oldAccountMapParam;
    }
    
    public void beforeUpdate() {
        
    }
    
    public void afterUpdate() {
        if (recursionHandler.getIsExecuting('afterUpdate')) {
            return;
        }
        recursionHandler.setIsExecuting('afterUpdate');
        Set<Id> actIds = new Set<Id>();
        Set<Integer> sequences = new Set<Integer>();
        Boolean fullCallout = false;
        for(Account act : newAccountsList) {
            Account oldAccount = oldAccountMap.get(act.Id);
            if(act.Is_Insert_Processed_For_SAP__c == NULL) {
                continue;
            }
            if(canMakeACallout(act)) {
                fullCallout = true;
                actIds.add(act.Id);
            }
        }
        if(fullCallout){
            Database.executeBatch(new AM_SAPCustomerCalloutBatch(actIds, false, false, NULL, NULL, true));
        }
        System.debug('@@@@@Acc Ids @@@@@'+actIds);
    }
    
    public Boolean canMakeACallout(Account act) {
        Account oldAccount = oldAccountMap.get(act.Id);
        if(act.Name != oldAccount.Name) {
            return true;
        }
        if(act.Business_Partner_Type__c != oldAccount.Business_Partner_Type__c) {
            return true;
        }
        if(act.SAP_Customer_Callout_Title__c != oldAccount.SAP_Customer_Callout_Title__c) {
            return true;
        }
        if(act.Billing_Area__c != oldAccount.Billing_Area__c) {
            return true;
        }
        if(act.Billing_Postal_Code__c != oldAccount.Billing_Postal_Code__c) {
            return true;
        }
        if(act.Billing_Address_1__c != oldAccount.Billing_Address_1__c) {
            return true;
        }
        if(act.Billing_Address_2__c != oldAccount.Billing_Address_2__c) {
            return true;
        }
        if(act.Billing_Address_3__c != oldAccount.Billing_Address_3__c) {
            return true;
        }
        if(act.Billing_Region__c != oldAccount.Billing_Region__c) {
            return true;
        }
        if(act.Phone != oldAccount.Phone) {
            return true;
        }
        if(act.Account_Group__c != oldAccount.Account_Group__c) {
            return true;
        }
        if(act.PAN_Number__c != oldAccount.PAN_Number__c) {
            return true;
        }
        if(act.Tax_Type__c != oldAccount.Tax_Type__c) {
            return true;
        }
        if(act.SAP_Customer_Callout_Order_Block__c != oldAccount.SAP_Customer_Callout_Order_Block__c) {
            return true;
        }
        if(act.Sales_Organization__c != oldAccount.Sales_Organization__c) {
            return true;
        }
        if(act.Distribution_Channel__c != oldAccount.Distribution_Channel__c) {
            return true;
        }
        if(act.Division__c != oldAccount.Division__c) {
            return true;
        }
        if(act.Cust_Pric_Procedure__c != oldAccount.Cust_Pric_Procedure__c) {
            return true;
        }
        if(act.Sales_District__c != oldAccount.Sales_District__c) {
            return true;
        }
        if(act.Customer_Price_Group__c != oldAccount.Customer_Price_Group__c) {
            return true;
        }
        if(act.Price_List__c != oldAccount.Price_List__c) {
            return true;
        }
        if(act.Incoterms__c != oldAccount.Incoterms__c) {
            return true;
        }
        if(act.Delivery_Priority__c != oldAccount.Delivery_Priority__c) {
            return true;
        }
        if(act.Shipping_Conditions__c != oldAccount.Shipping_Conditions__c) {
            return true;
        }
        if(act.CurrencyIsoCode != oldAccount.CurrencyIsoCode) {
            return true;
        }
        if(act.Acct_Assmt_Grp_Customer__c != oldAccount.Acct_Assmt_Grp_Customer__c) {
            return true;
        }
        if(act.Payment_Terms__c != oldAccount.Payment_Terms__c) {
            return true;
        }
        if(act.Sales_Office__c != oldAccount.Sales_Office__c) {
            return true;
        }
        if(act.SAP_Customer_Callout_Tax_Classification__c != oldAccount.SAP_Customer_Callout_Tax_Classification__c) {
            return true;
        }
        if(act.SAP_Customer_Callout_Email_Address__c != oldAccount.SAP_Customer_Callout_Email_Address__c) {
            return true;
        }
        if(act.GST_Number__c != oldAccount.GST_Number__c) {
            return true;
        }
        if(act.Depature_Country_Region__c != oldAccount.Depature_Country_Region__c) {
            return true;
        }
        if(act.Tax_Category__c != oldAccount.Tax_Category__c) {
            return true;
        }
        if(act.Order_Probability__c != oldAccount.Order_Probability__c) {
            return true;
        }
        if(act.Partially_Delivery_Item__c != oldAccount.Partially_Delivery_Item__c) {
            return true;
        }
        if(act.Valid_From__c != oldAccount.Valid_From__c) {
            return true;
        }
        if(act.Valid_To__c != oldAccount.Valid_To__c) {
            return true;
        }
        if(act.Billing_Area__c != oldAccount.Billing_Area__c) {
            return true;
        }
        if(act.BillingState__c != oldAccount.BillingState__c) {
            return true;
        }
        if(Test.isRunningTest()) {
            
        }
        return false;
    }*/
}