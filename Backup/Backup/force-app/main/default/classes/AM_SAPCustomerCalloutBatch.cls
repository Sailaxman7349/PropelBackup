global class AM_SAPCustomerCalloutBatch implements Database.Batchable<sObject>,Database.Stateful, Database.AllowsCallouts {
    public List<Account> actsToUpdate {get;set;}
    public List<AM_SAP_Callout_Log__c> logs { get;set; }
    public Map<Integer,SAP_Endpoint_End_URL__mdt> endPointMap {get;set;}
    public Map<String, String> configValuesMap {get;set;}
    public Set<Integer> sequences {get;set;}
    public Boolean allSequenceCallouts {get;set;}
    public Boolean isForRetry {get;set;}
    public Boolean isFromOrder {get;set;}
    public Set<Id> accountIds {get;set;}
    public Set<Id> orderIds {get;set;}
    public AM_SAPCustomerCalloutBatch(Set<Id> actIds,
                                      Boolean isForRetryParam,
                                      Boolean isFromOrderParam,
                                      Set<Id> orderIdsParam,
                                      Set<Integer> sequencesParam,
                                      Boolean allSequenceCalloutsParam) {
        this.accountIds = actIds;
        this.isForRetry = isForRetryParam;
        this.isFromOrder = isFromOrderParam;
        this.orderIds = orderIdsParam;
        this.sequences = sequencesParam;
        this.allSequenceCallouts = allSequenceCalloutsParam;
    }
    public AM_SAPCustomerCalloutBatch()
    {
        this.accountIds = new Set<Id>();
        this.isFromOrder = false;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        System_Configuration_Values__c batchesConfig;
            batchesConfig = [SELECT Id, Value__c FROM System_Configuration_Values__c WHERE Name = 'DontRunBatches' LIMIT 1];
            batchesConfig = new System_Configuration_Values__c(); 
        if (batchesConfig != null && batchesConfig.Value__c != null && batchesConfig.Value__c.equalsIgnoreCase('true')) {
            return null;
        } 
        if(this.accountIds.isEmpty()) {
            return Database.getQueryLocator([SELECT  Id,Valid_From__c,Valid_To__c,Order_Probability__c,Partially_Delivery_Item__c,Tax_Category__c, Depature_Country_Region__c,IsDeleted, MasterRecordId, Name, Customer_Price_Group__c, Sales_Organization__c, Type, ParentId, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, BillingLatitude, BillingLongitude, BillingGeocodeAccuracy, BillingAddress, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, ShippingCountry, ShippingLatitude, ShippingLongitude, ShippingGeocodeAccuracy, ShippingAddress, Phone, Website, PhotoUrl, Sic, Industry, NumberOfEmployees, TickerSymbol, Description, CurrencyIsoCode, OwnerId, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, LastActivityDate, LastViewedDate, LastReferencedDate, Jigsaw, JigsawCompanyId, AccountSource, SicDesc, Billing_Postal_Code__c, SAP_Customer_Number__c, Shipping_Postal_Code__c, Billing_Region__c, Shipping_Region__c, Account_Number__c, BillingCountry__c, Billing_Address_1__c, Billing_Address_2__c, Billing_Address_3__c, Billing_Area__c, Billing_District_Class__c, Business_Year__c, Comments__c, Company_Relation__c, Company_Segment__c, Company_Turnover__c, Latitude_Longitude__Latitude__s, Latitude_Longitude__Longitude__s, Latitude_Longitude__c, ShippingCountry__c, Shipping_Address_1__c, Shipping_Address_2__c, Shipping_Area__c, Shipping_District_Class__c, BillingState__c, Billing_District__c, Company_Location__c,Business_Partner_Type__c, ShippingState__c, Shipping_District__c,  Distribution_Channel__c, Division__c, Cust_Pric_Procedure__c, Delivery_Priority__c, Shipping_Conditions__c, Payment_Terms__c, Account_Group__c, Sales_District__c, Price_List__c, Customer_Group__c, Incoterms__c, Acct_Assmt_Grp_Customer__c, Sales_Office__c, Partner_Function__c, Tax_Type__c, SAP_Customer_Callout_Title__c, GST_Number__c, Billing_City__c,    SAP_Customer_Callout_Email_Address__c, PAN_Number__c, SAP_Customer_Callout_Order_Block__c, SAP_Customer_Callout_Tax_Classification__c,  SAP_Customer_Callout_Address_Number__c, SAP_CustomerCalloutFailed__c,
                    Is_Insert_Processed_For_SAP__c , SAP_Customer_Callout_Retry_Count__c  FROM Account
            Where Is_Insert_Processed_For_SAP__c = false]);
        }
        return Database.getQueryLocator([ SELECT Id,Valid_From__c,Valid_To__c,Order_Probability__c,Partially_Delivery_Item__c,Tax_Category__c, Depature_Country_Region__c,IsDeleted, MasterRecordId, Name, Customer_Price_Group__c, Sales_Organization__c, Type, ParentId, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, BillingLatitude, BillingLongitude, BillingGeocodeAccuracy, BillingAddress, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, ShippingCountry, ShippingLatitude, ShippingLongitude, ShippingGeocodeAccuracy, ShippingAddress, Phone, Website, PhotoUrl, Sic, Industry, NumberOfEmployees, TickerSymbol, Description, CurrencyIsoCode, OwnerId, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, LastActivityDate, LastViewedDate, LastReferencedDate, Jigsaw, JigsawCompanyId, AccountSource, SicDesc, Billing_Postal_Code__c, SAP_Customer_Number__c, Shipping_Postal_Code__c, Billing_Region__c, Shipping_Region__c, Account_Number__c, BillingCountry__c, Billing_Address_1__c, Billing_Address_2__c, Billing_Address_3__c,Billing_Area__c, Billing_District_Class__c, Business_Year__c, Comments__c, Company_Relation__c, Company_Segment__c, Company_Turnover__c, Latitude_Longitude__Latitude__s, Latitude_Longitude__Longitude__s, Latitude_Longitude__c, ShippingCountry__c, Shipping_Address_1__c, Shipping_Address_2__c, Shipping_Area__c, Shipping_District_Class__c, BillingState__c, Billing_District__c, Company_Location__c, Business_Partner_Type__c, ShippingState__c, Shipping_District__c,  Distribution_Channel__c, Division__c, Cust_Pric_Procedure__c, Delivery_Priority__c, Shipping_Conditions__c, Payment_Terms__c, Account_Group__c, Sales_District__c, Price_List__c, Customer_Group__c, Incoterms__c, Acct_Assmt_Grp_Customer__c, Sales_Office__c, Partner_Function__c, Tax_Type__c, SAP_Customer_Callout_Title__c, GST_Number__c, Billing_City__c,   SAP_Customer_Callout_Email_Address__c, PAN_Number__c, SAP_Customer_Callout_Order_Block__c, SAP_Customer_Callout_Tax_Classification__c,  SAP_Customer_Callout_Address_Number__c, SAP_CustomerCalloutFailed__c,
                    SAP_Customer_Callout_Retry_Count__c  FROM Account
        Where Id=:accountIds]);
    }


    private void loadConfigValuesMap() {
        configValuesMap = AM_SAPCustomerCalloutHelper.getConfigValuesMap('SAP Callout Customer');
    }
    global void execute(Database.BatchableContext BC, List<Account> acts) {
        try {
            actsToUpdate = actsToUpdate == NULL ? new List<Account>() : actsToUpdate;
            logs = logs == NULL ? new List<AM_SAP_Callout_Log__c>() : logs;

            if(configValuesMap == NULL) {
                loadConfigValuesMap();
            }
            if(endPointMap == NULL) {
                loadEndPointMap();
            }
            for(Account act : acts) {
                processAccount(act);
                actsToUpdate.add(act);
            }
        } catch(Exception e) {
            AM_SAP_Callout_Log__c log = new AM_SAP_Callout_Log__c();
            log.Callout_Time__c = System.now();
            log.Name = 'SAP Customer Callout Failed : '+System.now();
            log.Generic_Exception__c = e.getMessage() + '\n' +
                                       e.getStackTraceString() + '\n' +
                                       e.getMessage();
            log.Error_Message__c = e.getMessage();
            log.CalloutFailed__c = true;
            logs.add(log);
            System.Debug('@@@ Exeption e 1 @@@ '+e);
        }
    }
    public void processAccount(Account act) {
        AM_SAP_Callout_Log__c log = new AM_SAP_Callout_Log__c();
        log.Name = 'SAP Customer Callout Failed : ' + System.now();
        log.Callout_Time__c = System.now();
        log.Account__c = act.Id;
        
        try {
            AM_SAPCustomerCalloutHandler handler = new AM_SAPCustomerCalloutHandler(
                configValuesMap, endPointMap, logs, 1, act, allSequenceCallouts, sequences
            );
            handler.execute();
            
            act.Is_Insert_Processed_For_SAP__c = true;
            
            
        } catch (Exception e) {
            log.Generic_Exception__c = e.getMessage() + '\n' + e.getStackTraceString() + '\n' + e.getMessage();
            log.Error_Message__c = e.getMessage();
            log.CalloutFailed__c = true;
            
            act.SAP_Customer_Callout_Retry_Count__c = act.SAP_Customer_Callout_Retry_Count__c + 1;
            
            logs.add(log);
            
        }
    }

    private void loadEndPointMap() {
        String environment = System.Label.SAP_Environment;
        endPointMap = AM_SAPCustomerCalloutHelper.getEndpointMap('Customer', environment);
    }

    global void finish(Database.BatchableContext BC) {
        if(actsToUpdate!= NULL && !actsToUpdate.isEmpty()) {
            update actsToUpdate;
        }
        if(logs!= NULL && !logs.isEmpty()) {
            insert logs;
        }
        if(this.isFromOrder) {
            Database.executeBatch(new AM_SAPOrderCalloutBatch2(orderIds));
        }
    }
}