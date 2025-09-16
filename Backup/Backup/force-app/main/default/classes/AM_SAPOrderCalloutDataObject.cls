public class AM_SAPOrderCalloutDataObject {
    public String SALES_ORGANIZATION {get;set;}
    public String SALES_DOCUMENT_TYPE {get;set;}
    public String DISTRIBUTION_CHANNEL {get;set;}
    public String DIVISION {get;set;}
    public String SALES_OFFICE {get;set;}
    public String INCOTERMS1 {get;set;}
    public String CUSTOMER_REFERENCE {get;set;}
    public Date CUSTOMER_REFERNCE_DATE {get;set;}
    public String INCO_LOCATION1 {get;set;}
    public String PAYMENT_TERMS {get;set;}
    public Date VALIDITY_FROM {get;set;}
    public Date VALIDITY_TO {get;set;}
    public String CURRENCYval {get;set;}
    public String CREATED_BY {get;set;}
    public Date BILLING_DATE {get;set;}
    public String PLANT_SIZE {get;set;}
    public List<Item> ITEMS {get;set;}
    public String SHIP_TO_PARTY {get;set;}
    public String SHIP_TO_PARTY_NAME {get;set;}
    public String SHIP_TO_PARTY_STREET {get;set;}
    public String SHIP_TO_PARTY_CITY {get;set;}
    public String SHIP_TO_PARTY_DISTRICT {get;set;}
    public String SHIP_TO_PARTY_REGION {get;set;}
    public String SHIP_TO_PARTY_COUNTRY {get;set;}
    public String SHIP_TO_PARTY_POSTL_CODE {get;set;}
    public String SOLD_TO_PARTY {get;set;}
    public String CUSTOMER_SEGREGATION {get;set;}
    public String CUSTOMER_SEGMENT {get;set;}
    public String CUSTOMER_CATEGORY {get;set;}
    public String PLANT_CATEGORY {get;set;}


    public AM_SAPOrderCalloutDataObject(String mode, Order ord,Map<String, String> configValuesMap, Map<String, String> changedValuesMap) {
        if(mode.equalsIgnoreCase('Edit')) {
        }
        populateCreateJSON(ord,configValuesMap);
    }

    public void populateCreateJSON(order ord,Map<String, String> configValuesMap) {
        populateOrderValues(ord,configValuesMap);
        populateItemsAndConditions(ord);
    }

    public void populateOrderValues(order ord,Map<String, String> configValuesMap) {
        this.SALES_ORGANIZATION = AM_util.getSalesOrg(ord.Product_Vertical__c);
        if (ord.PI_Type__c == 'Domestic') {
            this.SALES_DOCUMENT_TYPE = AM_util.getSalesDocumentType(ord.Product_Vertical__c);
            this.DISTRIBUTION_CHANNEL = '10';
        } else if (ord.PI_Type__c == 'Export') {
            this.SALES_DOCUMENT_TYPE = 'ZEOR';
            this.DISTRIBUTION_CHANNEL = '20';
        }
        this.DIVISION = AM_util.getDivision(ord.Product_Vertical__c);
        this.SALES_OFFICE = AM_util.getSalesOffice(ord.Product_Vertical__c);
        this.INCOTERMS1 = ord.SAP_Order_Callout_Incoterms__c;
        this.CUSTOMER_REFERENCE = ord.Id;
        this.CUSTOMER_REFERNCE_DATE = ord.Customer_Reference_Date__c;
        this.INCO_LOCATION1 = ord.Inco_Location1__c;
        this.PAYMENT_TERMS = ord.Payment_Terms__c;
        this.VALIDITY_FROM = ord.Validity_From__c;
        this.VALIDITY_TO = ord.Validity_To__c;
        this.CURRENCYval = ord.CurrencyIsoCode;
        this.CREATED_BY = ord.Created_By__c;
        this.BILLING_DATE = ord.Billing_Date__c;
        this.PLANT_SIZE = ord.Plant_Size__c;
        this.SHIP_TO_PARTY = ord.Ship_To_Party__c;
        this.SOLD_TO_PARTY = ord.Sold_To_Party__c;
        this.CUSTOMER_SEGREGATION = ord.Customer_Segregation__c;
        this.CUSTOMER_SEGMENT = ord.Customer_Segment__c;
        this.CUSTOMER_CATEGORY = ord.Customer_Category__c;
        this.PLANT_CATEGORY = ord.Plant_Category__c;
        if(ord.Shipping_Address_Status_Check_For_SAP__c == false){
            this.SHIP_TO_PARTY_NAME = ord.Ship_To_Party_Name__c;
    		this.SHIP_TO_PARTY_STREET = ord.Shipping_Address_1__c;
    		this.SHIP_TO_PARTY_CITY = ord.Shipping_Area__c;
    		this.SHIP_TO_PARTY_DISTRICT = ord.Shipping_District__c;
    		this.SHIP_TO_PARTY_REGION = ord.Shipping_Region__c;
    		this.SHIP_TO_PARTY_COUNTRY = AM_util.getCountryCode(ord.ShippingCountry__c);
    		this.SHIP_TO_PARTY_POSTL_CODE = ord.Shipping_Postal_Code__c;
        }
    }

    private void populateItemsAndConditions(Order ord) {
        Integer index = 0;
        this.ITEMS = new List<Item>();
        for(OrderItem ordItem : ord.OrderItems) {

            index += 10;
            this.ITEMS.add(getItemRec(index, ordItem));
        }
    }

    private Item getItemRec(Integer index,OrderItem ordItem) {
        Item itemRec = new Item();
        itemRec.ITEM_NUMBER = String.valueOf(index);
        itemRec.MATERIAL = ordItem.Material_Name__c;
        itemRec.PLANT = '1000';
        itemRec.ORDER_QUANTITY = ordItem.Quantity;
        itemRec.ORDER_QUANTITY_UOM = ordItem.Order_Quantity_UOM__c;
        itemRec.GROSS_WEIGHT = '23';
        itemRec.NET_WEIGHT = '16';
        itemRec.UNIT_OF_WEIGHT = 'KG';
        itemRec.CONDITIONS = getConditions(index, ordItem);
        return itemRec;
    }

    private List<Condition> getConditions(Integer index,OrderItem ordItem) {
        List<Condition> conditions = new List<Condition>();
        Condition cond1 = new Condition();
        cond1.ITEM_NUMBER = String.valueOf(index);
        cond1.CONDITION_TYPE = 'ZPR0';
        cond1.UNIT_PRICE_VALUE = ordItem.UnitPrice;
        cond1.TOTAL_PRICE_VALUE = ordItem.TotalPrice;
        conditions.add(cond1);
        return conditions;
    }

    public String getJSON() {
        String jsonVal = JSON.serialize(this);
        jsonVal = jsonVal.replace('CURRENCYval','CURRENCY');
        return jsonVal;
    }

    public class Item {
        public String ITEM_NUMBER {get;set;}
        public String MATERIAL {get;set;}
        public String PLANT {get;set;}
        public Decimal ORDER_QUANTITY {get;set;}
        public String ORDER_QUANTITY_UOM {get;set;}
        public String GROSS_WEIGHT {get;set;}
        public String NET_WEIGHT {get;set;}
        public String UNIT_OF_WEIGHT {get;set;}
        public List<Condition> CONDITIONS {get;set;}
    }

    public class Condition {
        public String ITEM_NUMBER {get;set;}
        public String CONDITION_TYPE {get;set;}
        public Decimal UNIT_PRICE_VALUE {get;set;}
        public Decimal TOTAL_PRICE_VALUE {get;set;}
    }
}