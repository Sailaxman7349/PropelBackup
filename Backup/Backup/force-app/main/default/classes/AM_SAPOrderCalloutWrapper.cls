public without sharing  class AM_SAPOrderCalloutWrapper {
   public String SALES_ORGANIZATION {get;set;}
   public String SALES_DOCUMENT_TYPE {get;set;}
   public String DISTRIBUTION_CHANNEL {get;set;}
   public String DIVISION {get;set;}
   public String SALES_GROUP {get;set;}
   public String SALES_OFFICE {get;set;}
   public String INCOTERMS1 {get;set;}
   public String CUSTOMER_REFERENCE {get;set;}
   public String CUSTOMER_REFERNCE_DATE {get;set;}
   public String INCO_VERSION {get;set;}
   public String INCO_LOCATION1 {get;set;}
   public String PAYMENT_TERMS {get;set;}
   public String VALIDITY_FROM {get;set;}
   public String VALIDITY_TO {get;set;}
   public String CURRENCYval {get;set;}
   public String CREATED_BY {get;set;}
   public String BILLING_DATE {get;set;}
   public String PLANT_SIZE {get;set;}
   public List<ITEM> ITEMS {get;set;}
   public String SHIP_TO_PARTY {get;set;}
   public String SHIP_TO_PARTY_NAME {get;set;}
   public String SHIP_TO_PARTY_STREET {get;set;}
   public String SHIP_TO_PARTY_CITY {get;set;}
   public String SHIP_TO_PARTY_DISTRICT {get;set;}
   public String SHIP_TO_PARTY_REGION {get;set;}
   public String SHIP_TO_PARTY_COUNTRY {get;set;}
   public String SHIP_TO_PARTY_POSTL_CODE {get;set;}
   public String SOLD_TO_PARTY {get;set;}


    public AM_SAPOrderCalloutWrapper(Map<String, String> configValuesMap ,Order ordParam, Integer sequence) {
       this.ITEMS = new List<ITEM> ();
        loadValuesForURL1(ordParam,configValuesMap);
    }

    public void loadValuesForURL1(Order ord,Map<String, String> configValuesMap) {
      this.SALES_ORGANIZATION = '1000';
      this.DISTRIBUTION_CHANNEL = '10';
      this.DIVISION = '10';
      this.SALES_GROUP = '';
      this.SALES_OFFICE = '1000';
      this.INCOTERMS1 = 'Z001';
      this.CUSTOMER_REFERENCE = '0002000045';
      this.CUSTOMER_REFERNCE_DATE = '20240207';
      this.INCO_VERSION = '';
      this.INCO_LOCATION1 = '';
      this.PAYMENT_TERMS = '';
      this.VALIDITY_FROM = '20240207';
      this.VALIDITY_TO = '20240207';
      this.CURRENCYval = ord.CurrencyIsoCode;
      this.CREATED_BY = 'ABCD';
      this.BILLING_DATE = '20240207';
   
   }
    

    public class ITEM {
      public String ITEM_NUMBER {get;set;}
      public String MATERIAL {get;set;}
      public String PLANT {get;set;}
      public Integer SALES_UNIT {get;set;}
      public Date BILLING_DATE {get;set;}
      public Integer ORDER_QUANTITY {get;set;}
      public String ORDER_QUANTITY_UOM {get;set;}
      public List<CONDITION> CONDITIONS {get;set;}
      public ITEM() {
         this.CONDITIONS = new List<CONDITION>();
      }
    }


   public class CONDITION {
      public String ITEM_NUMBER {get;set;}
      public String CONDITION_TYPE {get;set;}
      public Integer UNIT_PRICE_VALUE {get;set;}
      public String CURRENCYval {get;set;}
      public Integer TOTAL_PRICE_VALUE {get;set;}
    }
}