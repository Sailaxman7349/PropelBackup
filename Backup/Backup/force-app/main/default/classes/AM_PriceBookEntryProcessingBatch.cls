global class AM_PriceBookEntryProcessingBatch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {

    public List<PriceBookEntry> priceBookEntries { get; set; }
    public Map<Id, Product2> updatedProductsMap { get; set; }
    public Date onDate { get; set; }
    public Date yesterday { get; set; }

    public AM_PriceBookEntryProcessingBatch(Date onDateParam) {
        this.onDate = onDateParam;
    }

    public AM_PriceBookEntryProcessingBatch() {
        this.onDate = System.today();
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        if (onDate == null) {
            onDate = System.today();
        }

        yesterday = onDate.addDays(-1);

        return Database.getQueryLocator([
            SELECT Id,
                   Name,
                   Product2Id,
                   Pricebook2Id,
                   CurrencyIsoCode,
                   UnitPrice,
                   IsActive,
                   UseStandardPrice,
                   ProductCode,
                   Start_Date__c,
                   New_Price__c,
                   New_Start_Date__c,
                   New_End_Date__c,
                   End_Date__c
            FROM PricebookEntry
            WHERE New_Start_Date__c <= :onDate
               OR End_Date__c <= :yesterday
        ]);
    }

    global void execute(Database.BatchableContext BC, List<PriceBookEntry> pBookEntries) {
        try {
            if (priceBookEntries == null) {
                priceBookEntries = new List<PriceBookEntry>();
            }

            if (updatedProductsMap == null) {
                updatedProductsMap = new Map<Id, Product2>();
            }

            for (PriceBookEntry pBookEntry : pBookEntries) {

                Boolean isModified = false;

                // Activate and update pricing for new start date
                if (pBookEntry.New_Start_Date__c != null && pBookEntry.New_Start_Date__c <= onDate) {
                    pBookEntry.Start_Date__c = pBookEntry.New_Start_Date__c;
                    pBookEntry.New_Start_Date__c = null;

                    pBookEntry.End_Date__c = pBookEntry.New_End_Date__c;
                    pBookEntry.New_End_Date__c = null;

                    pBookEntry.UnitPrice = pBookEntry.New_Price__c;
                    pBookEntry.New_Price__c = null;

                    pBookEntry.IsActive = true;

                    priceBookEntries.add(pBookEntry);
                    updatedProductsMap.put(pBookEntry.Product2Id, new Product2(Id = pBookEntry.Product2Id, IsActive = true));
                    isModified = true;
                }

                // Deactivate expired pricing entries (no upcoming new values)
                if (!isModified &&
                    pBookEntry.End_Date__c != null &&
                    pBookEntry.End_Date__c <= yesterday &&
                    pBookEntry.New_Start_Date__c == null &&
                    pBookEntry.New_End_Date__c == null) {

                    pBookEntry.Start_Date__c = null;
                    pBookEntry.End_Date__c = null;

                    pBookEntry.UnitPrice = 0;
                    pBookEntry.New_Price__c = null;

                    pBookEntry.IsActive = false;

                    priceBookEntries.add(pBookEntry);
                    updatedProductsMap.put(pBookEntry.Product2Id, new Product2(Id = pBookEntry.Product2Id, IsActive = false));
                }
            }
        } catch (Exception e) {
            System.debug('Error in execute(): ' + e.getMessage());
        }
    }

    global void finish(Database.BatchableContext BC) {
        try {
            if (!priceBookEntries.isEmpty()) {
                update priceBookEntries;
            }

            if (!updatedProductsMap.isEmpty()) {
                update updatedProductsMap.values();
            }
        } catch (Exception e) {
            System.debug('Error in finish(): ' + e.getMessage());
        }
    }
}