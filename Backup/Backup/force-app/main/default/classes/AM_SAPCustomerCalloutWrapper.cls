public without sharing  class AM_SAPCustomerCalloutWrapper {
   public String NAME_1 {get;set;}
   public String NAME_2 {get;set;}
   public String FIRST_NAME {get;set;}
   public String LAST_NAME {get;set;}
   public String ROLE {get;set;}
   public String BISSPTNRTYPE {get;set;}
   public String LANGUAGE {get;set;}
   public String TITLE {get;set;}
   public String COUNTRY {get;set;}
   public String CITY {get;set;}
   public Date VALIDFROMDATE {get;set;}
   public Date VALIDTODATE {get;set;}
   public String POSTAL_CODE {get;set;}
   public String STREET_2 {get;set;}
   public String STREET_3 {get;set;}
   public String STREET_4 {get;set;}
   public String DISTRICT {get;set;}
   public String REGION {get;set;}
   public String TELEPHONE {get;set;}
   public String ACCOUNT_GROUP {get;set;}
   public String PAN {get;set;}
   public String TAX_TYPE {get;set;}
   public String ORDER_BLOCK {get;set;}
   public String SALES_ORGANISATION {get;set;}
   public String DISTRIBUTION_CHANNEL {get;set;}
   public String DIVISION {get;set;}
   public String CUSTOMERPRICEPROCEDURE {get;set;}
   public String SALES_DISTRICT {get;set;}
   public String CUSTOMERPRICEGROUP {get;set;}
   public String PRICELIST {get;set;}
   public String ORDERPROBABILITY {get;set;}
   public String INCOTERMS {get;set;}
   public String PARTIALLY_DELIVERY_ITEM {get;set;}
   public String DELIVERYPRIORITY {get;set;}
   public String SHIPMENTCONDITION {get;set;}
   public String CURRENCYVAL {get;set;}
   public String ACCOUNTASSESSMENTGROUPCUSTOMER {get;set;}
   public String PAYMENT_TERMS {get;set;}
   public String SALES_OFFICE {get;set;}
   public String EMAIL_ADDRESS {get;set;}
   public String CATEGORY {get;set;}
   public String TAX_NUMBER {get;set;}
   public String PARTNEREXTERNAL {get;set;}
   public String CUSTOMER_ID {get;set;}
   public String RECON_ACCT {get;set;}
   public String SORT_KEY {get;set;}
   public List<taxBillArray> TAX_BILL;

   public class taxBillArray {
		public String DEPATURE_COUNTRY_REGION;
		public String TAX_CATEGORY;
		public String TAX_CLASSIFICATION;

      public TaxBillArray(String departureCountryRegion, String taxCategory, String taxClassification) {
            this.DEPATURE_COUNTRY_REGION = departureCountryRegion;
            this.TAX_CATEGORY = taxCategory;
            this.TAX_CLASSIFICATION = taxClassification;
        }
	}
   
   public AM_SAPCustomerCalloutWrapper(Map<String, String> configValuesMap ,Account actParam, Integer sequence, OtherDetailsWrapper otherDetailsParam) {
       loadValuesForURL1(actParam,   configValuesMap);
   }
    
   public void loadValuesForURL1(Account act, Map<String, String> configValuesMap) {
        this.NAME_1 = act.Name;
        this.NAME_2 = act.Name;
        this.FIRST_NAME = '';
        this.LAST_NAME = '';
        this.Role = configValuesMap.get('Role');
        this.BISSPTNRTYPE = act.Business_Partner_Type__c;
        this.LANGUAGE = configValuesMap.get('LANGUAGE');
        this.TITLE = act.SAP_Customer_Callout_Title__c;
        this.COUNTRY = AM_util.getCountryCode(act.BillingCountry__c);
        this.CITY = act.Billing_Area__c;
        this.VALIDFROMDATE = act.Valid_From__c;
        this.VALIDTODATE = act.Valid_To__c;
        this.POSTAL_CODE = act.Billing_Postal_Code__c;
        this.STREET_2 = act.Billing_Address_1__c;
        this.STREET_3 = act.Billing_Address_2__c;
        this.STREET_4 = act.Billing_Address_3__c;
        this.DISTRICT = act.Billing_District__c;
        this.REGION = act.Billing_Region__c;
        this.TELEPHONE = act.Phone;
        this.ACCOUNT_GROUP = act.Account_Group__c;
        this.PAN =act.PAN_Number__c;
        this.TAX_TYPE = act.Tax_Type__c;
        this.ORDER_BLOCK = act.SAP_Customer_Callout_Order_Block__c;
        this.SALES_ORGANISATION = act.Sales_Organization__c;
        this.DISTRIBUTION_CHANNEL = act.Distribution_Channel__c;
        this.DIVISION = act.Division__c;
        this.CUSTOMERPRICEPROCEDURE = act.Cust_Pric_Procedure__c;
        this.SALES_DISTRICT = act.Sales_District__c;
        this.CUSTOMERPRICEGROUP = act.Customer_Price_Group__c;
        this.PRICELIST = act.Price_List__c;
        this.ORDERPROBABILITY = act.Order_Probability__c;
        this.INCOTERMS = act.Incoterms__c;
        this.PARTIALLY_DELIVERY_ITEM = act.Partially_Delivery_Item__c;
        this.DELIVERYPRIORITY = act.Delivery_Priority__c;
        this.SHIPMENTCONDITION = act.Shipping_Conditions__c;
        this.CURRENCYVAL = act.CurrencyIsoCode;
        this.ACCOUNTASSESSMENTGROUPCUSTOMER = act.Acct_Assmt_Grp_Customer__c;
        this.PAYMENT_TERMS = act.Payment_Terms__c;
        this.SALES_OFFICE = act.Sales_Office__c;
        this.EMAIL_ADDRESS = act.SAP_Customer_Callout_Email_Address__c;
        this.CATEGORY = configValuesMap.get('CATEGORY');
        this.TAX_NUMBER = act.GST_Number__c;
        this.PARTNEREXTERNAL = act.Id;
        this.CUSTOMER_ID = act.SAP_Customer_Number__c ;
        this.RECON_ACCT = AM_util.getRECON_ACCT(act.Account_Group__c);
        this.SORT_KEY = configValuesMap.get('SORT_KEY');
        if (act.Account_Group__c == 'YDOM') {
            this.TAX_BILL = new List<TaxBillArray>{
            new TaxBillArray('IN', 'JOSG', '00'),
            new TaxBillArray('IN', 'JOIG', '00'),
            new TaxBillArray('IN', 'JOUG', '00'),
            new TaxBillArray('IN', 'JTC1', '00'),
            new TaxBillArray('IN', 'JOCG', '00')};
        }
        
   }
   


   public without sharing class OtherDetailsWrapper {
      public String Client {get;set;}
      public String Customer {get;set;}
      public String role {get;set;}
      public String country {get;set;}
      public String salesOrganization {get;set;}
      public String category {get;set;}
      public String language {get;set;}
   }

   public String toJSON() {
        return JSON.serialize(this);
    }

}