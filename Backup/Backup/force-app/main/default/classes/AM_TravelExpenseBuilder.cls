public without sharing  class AM_TravelExpenseBuilder
{
    public Boolean isInsert;
    public Boolean isUpdate;
    public Id loggedInUserId;
    public List<AM_Travel__c> oldTravelList {get;set;}
    public List<AM_Travel__c> newTravelList {get;set;}
    public Map<Id, AM_Travel__c> newTravelMap {get;set;}
    public Map<Id, AM_Travel__c> oldTravelMap {get;set;}
    public Set<String> dateAndUserIdSet {get;set;}
    public List<AM_Expense__c> newExpenses  {get;set;}
    public Map<String, AM_Expense__c> matchingExpensesMap {get;set;}
    public Id travelUserId {get;set;}
    public AM_TravelExpenseBuilder(Boolean isInsertParam,
            Boolean isUpdateParam,
            List<AM_Travel__c> oldTravelListParam,
            List<AM_Travel__c> newTravelListParam,
            Map<Id, AM_Travel__c> newTravelMapParam,
            Map<Id, AM_Travel__c> oldTravelMapParam) {
        this.isInsert = isInsertParam;
        this.isUpdate = isUpdateParam;
        this.oldTravelList = oldTravelListParam;
        this.newTravelList = newTravelListParam;
        this.newTravelMap = newTravelMapParam;
        this.oldTravelMap = oldTravelMapParam;
    }
    public void execute() {
        System.debug('@@@@ Execute Called @@@@ ');
        updateStartDateAndTime();
        loaddateAndUserIdSet();
        loadMatchedExpensesMap();
        findNewExpensesToCreate();
        //this method needs to be called Second Time Since missing Expenses
        //are created again
        loadMatchedExpensesMap();
        loadExpensesOnTravels();
    }
    public void updateStartDateAndTime() {
        if(isInsert) {
            for(AM_Travel__c travel : this.newTravelList){
                if(travel.From_Date__c == NULL) {
                    travel.From_Date__c = System.now();
                }
                if(travel.To_Date__c == NULL) {
                    travel.To_Date__c = System.now().addHours(1);
                }
            }

        }
    }
    public Map<Id, User> getUserMap(Set<Id> iDs) {
        return new Map<Id, User> ([SELECT Id, Name From User WHERE Id IN: iDs]);
    }
    private void loadExpensesOnTravels() {
        System.debug('@@@@ 42 matchingExpensesMap @@@@@ '+matchingExpensesMap);
        for(AM_Travel__c travel : this.newTravelList){
            Date travelDate = travel.From_Date__c == NULL ? System.today() : travel.From_Date__c.date();

            travelUserId = travel.TravelUser__c != NULL ? travel.TravelUser__c : UserInfo.getUserId();
            String keyStr = String.valueOf(travelDate)+travelUserId;
            System.debug('@@@@@ keyStr @@@@@ '+keyStr);

            if(matchingExpensesMap.keySet().contains(keyStr)) {
                Travel.Expense__c = matchingExpensesMap.get(keyStr).Id;
                Travel.DateAndUserIdKey__c = keyStr;
            }
            System.debug('@@@@@ Travel @@@@@ '+Travel);

        }
    }
    private void findNewExpensesToCreate(){
        newExpenses = new List<AM_Expense__c>();
        Set<Id> uIds = new Set<Id>();
        for(AM_Travel__c travel : this.newTravelList){
            travelUserId = travel.TravelUser__c != NULL ? travel.TravelUser__c : UserInfo.getUserId();
            uIds.add(travelUserId);
        }
        Map<Id, User> userMap = getUserMap(uIds);
        for(AM_Travel__c travel : this.newTravelList){
            Date travelDate = travel.From_Date__c == NULL ? System.today() : travel.From_Date__c.date();

            travelUserId = travel.TravelUser__c != NULL ? travel.TravelUser__c : UserInfo.getUserId();
            User u = userMap.get(travelUserId);
            String keyStr = String.valueOf(travelDate)+travelUserId;
            if(!matchingExpensesMap.keySet().contains(keyStr)) {
                /*if(travel.From_Date__c == NULL) {
                    travel.Travel_Date__c
                }*/
                AM_Expense__c newExpense = new AM_Expense__c(Date__c = travelDate,
                                                             ExpenseUser__c = travelUserId,
                                                             DateAndUserIdKey__c = keyStr,
                                                             CurrencyIsoCode = travel.CurrencyIsoCode,
                                                             ownerId = travelUserId);
                newExpense.Name = 'Expense'+' - '+u.Name +' - '+travelDate;
                system.debug('record type Name'+travel.RecordType.Name);
                String recordTypeName = UtilDAR.getRecordTypeName(travel.RecordTypeId,'AM_Travel__c');
                SYSTEM.DEBUG('recordTypeName'+recordTypeName);
				if (recordTypeName != null) {
                	Id salesRecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Expense__c', recordTypeName);
                	newExpense.RecordTypeId = salesRecordTypeId;
            	}
                newExpenses.add(newExpense);
            }
        }
        if(!newExpenses.isEmpty()) {
            System.debug('@@@@ Insert Expenses @@@@');
            insert newExpenses;
        }
        System.debug('@@@@ 67 newExpenses @@@@@ '+newExpenses);

    }
    private void loadMatchedExpensesMap(){
        matchingExpensesMap = new Map<String, AM_Expense__c>();
        for(AM_Expense__c expense : [Select Id,
                DateAndUserIdKey__c
        From AM_Expense__c
        Where DateAndUserIdKey__c IN: dateAndUserIdSet]
        ) {
            System.debug('@@@@ 110 Expense @@@@@ '+expense);

            matchingExpensesMap.put(Expense.DateAndUserIdKey__c, expense);
        }
        System.debug('@@@@ 111 dateAndUserIdSet @@@@@ '+dateAndUserIdSet);

        System.debug('@@@@ 112 matchingExpensesMap @@@@@ '+matchingExpensesMap);

    }
    private void loaddateAndUserIdSet() {
        dateAndUserIdSet = new Set<String>();

        for(AM_Travel__c travel : this.newTravelList){
            Date travelDate = travel.From_Date__c == NULL ? System.today() : travel.From_Date__c.date();
            travelUserId = travel.TravelUser__c != NULL ? travel.TravelUser__c : UserInfo.getUserId();
            dateAndUserIdSet.add(String.valueOf(travelDate) +travelUserId);
        }
        System.debug('@@@@ 83 dateAndUserIdSet @@@@@ '+dateAndUserIdSet);
    }
}