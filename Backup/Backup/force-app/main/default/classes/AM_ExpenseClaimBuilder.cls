/**
 * Created by jahangirmohammad on 27/12/2023.
 */

public without sharing  class AM_ExpenseClaimBuilder
{
    public Boolean isInsert;
    public Boolean isUpdate;
    public Id expenseUserId;
    public List<AM_Expense__c> oldExpenseList {get;set;}
    public List<AM_Expense__c> newExpenseList {get;set;}
    public Map<Id, AM_Expense__c> newExpenseMap {get;set;}
    public Map<Id, AM_Expense__c> oldExpenseMap {get;set;}
    public Set<String> periodStringIdSet {get;set;}
    public List<AM_Claim__c> newClaims  {get;set;}
    public Map<String, AM_Claim__c> matchingClaimsMap {get;set;}
    public AM_ExpenseClaimBuilder(Boolean isInsertParam,
                                Boolean isUpdateParam,
                                List<AM_Expense__c> oldExpenseListParam,
                                List<AM_Expense__c> newExpenseListParam,
                                Map<Id, AM_Expense__c> newExpenseMapParam,
                                Map<Id, AM_Expense__c> oldExpenseMapParam) {
        this.isInsert = isInsertParam;
        this.isUpdate = isUpdateParam;
        this.oldExpenseList = oldExpenseListParam;
        this.newExpenseList = newExpenseListParam;
        this.newExpenseMap = newExpenseMapParam;
        this.oldExpenseMap = oldExpenseMapParam;
    }
    public void execute() {
        System.debug('@@@@ Execute Called @@@@ ');
        loadPeriodStringIdSet();
        loadMatchedClaimsMap();
        findNewClaimsToCreate();
        //this method needs to be called Second Time Since missing Claims
        //are created again
        loadMatchedClaimsMap();
        loadClaimsOnExpenses();
    }
    public Map<Id, User> getUserMap(Set<Id> iDs) {
        return new Map<Id, User> ([SELECT Id, Name From User WHERE Id IN: iDs]);
    }
    private void loadClaimsOnExpenses() {
        System.debug('@@@@ 42 matchingClaimsMap @@@@@ '+matchingClaimsMap);
        for(AM_Expense__c expense : this.newExpenseList){
            String periodString = getPeriodString(expense);
            System.debug('@@@@@ Period String @@@@@ '+periodString);
            expenseUserId = expense.ExpenseUser__c != NULL ? expense.ExpenseUser__c : UserInfo.getUserId();

            String keyStr = periodString+expenseUserId;
            System.debug('@@@@@ keyStr @@@@@ '+keyStr);

            if(matchingClaimsMap.keySet().contains(keyStr)) {
                expense.Claim__c = matchingClaimsMap.get(keyStr).Id;
                expense.PeriodAndUserIdKey__c = keyStr;
            }
            System.debug('@@@@@ Expense @@@@@ '+expense);
        }
    }
    private void findNewClaimsToCreate(){
        newClaims = new List<AM_Claim__c>();
        Set<Id> expenseUserIds = new Set<Id>();
        for(AM_Expense__c expense : this.newExpenseList){
            expenseUserIds.add(expense.ExpenseUser__c);
        }
        Map<Id, User> userMap = getUserMap(expenseUserIds);
        for(AM_Expense__c expense : this.newExpenseList){
            String periodString = getPeriodString(expense);
            expenseUserId = expense.ExpenseUser__c != NULL ? expense.ExpenseUser__c : UserInfo.getUserId();
            User u = userMap.get(expenseUserId);
            String keyStr = periodString+expenseUserId;
            if(!matchingClaimsMap.keySet().contains(keyStr)) {
                PeriodDateWrapper wrapper = new PeriodDateWrapper(periodString);
                AM_Claim__c claim = new AM_Claim__c(
                        From_Date__c = wrapper.fromDate,
                        To_Date__c = wrapper.toDate,
                        PeriodAndUserIdUniqueKey__c = keyStr,
                        Sales_User__c = expenseUserId,
                        Period__c = periodString,
                        CurrencyIsoCode = expense.CurrencyIsoCode,
                        OwnerId = expenseUserId);
                claim.Name = 'Claim : '+u.Name+' : '+periodString;
                String recordTypeName = UtilDAR.getRecordTypeName(expense.RecordTypeId,'AM_Expense__c');
				if (recordTypeName != null) {
                	Id salesRecordTypeId = UtilDAR.getRecordTypeIdByName('AM_Claim__c', recordTypeName);
                	claim.RecordTypeId = salesRecordTypeId;
            	}
                newClaims.add(claim);
            }
        }
        if(!newClaims.isEmpty()) {
            System.debug('@@@@ Insert Claims @@@@');
            insert newClaims;
        }
        System.debug('@@@@ 67 newClaims @@@@@ '+newClaims);

    }
    private void loadMatchedClaimsMap(){
        matchingClaimsMap = new Map<String, AM_Claim__c>();
         for(AM_Claim__c claim : [Select Id,
                                 PeriodAndUserIdUniqueKey__c
                                 From AM_Claim__c
                                 Where PeriodAndUserIdUniqueKey__c IN: periodStringIdSet]
                ) {
            System.debug('@@@@ 110 claim @@@@@ '+claim);

            matchingClaimsMap.put(claim.PeriodAndUserIdUniqueKey__c, claim);
        }
        System.debug('@@@@ 111 periodStringIdSet @@@@@ '+periodStringIdSet);

        System.debug('@@@@ 112 matchingClaimsMap @@@@@ '+matchingClaimsMap);

    }
    private void loadPeriodStringIdSet() {
        periodStringIdSet = new Set<String>();
        for(AM_Expense__c expense : this.newExpenseList){
            String periodString = getPeriodString(expense);
            expenseUserId = expense.ExpenseUser__c != NULL ? expense.ExpenseUser__c : UserInfo.getUserId();

            periodStringIdSet.add(periodString+expenseUserId);
        }
        System.debug('@@@@ 83 periodStringIdSet @@@@@ '+periodStringIdSet);

    }
    private String getPeriodString(AM_Expense__c expense) {
        System.debug('@@@@ 1 Expense @@@@@ '+expense);
        Date expenseDate = expense.Date__c;
        Integer day = expenseDate.day();
        Integer month = expenseDate.month();
        Integer year = expenseDate.year();
        String fromDateStr;
        String toDateStr;
        if(day<16) {
            fromDateStr = '01';
            toDateStr = '15';
        }
        else {
           Date nextMonthDate = expenseDate.addMonths(1);
           nextMonthDate = nextMonthDate.toStartOfMonth();
           Date thisMonthLastDay = nextMonthDate.addDays(-1);
           fromDateStr = '16';
           toDateStr = string.valueOf(thisMonthLastDay.day());
        }
        return fromDateStr+'-'+toDateStr+'/'+month+'/'+year;
    }

    private void handleAfterInsert(){

    }
    private Class PeriodDateWrapper {
        Date fromDate {get;set;}
        Date toDate {get;set;}
        public PeriodDateWrapper(String period) {
            List<String> periodArray = period.split('/');
            List<String> dates = periodArray.get(0).split('-');
            Integer from_Day = Integer.valueOf(dates.get(0));
            Integer to_Day = Integer.valueOf(dates.get(1));
            fromDate = Date.newInstance(Integer.valueOf(periodArray.get(2)),
                                        Integer.valueOf(periodArray.get(1)),
                                        from_Day );
            toDate = Date.newInstance(Integer.valueOf(periodArray.get(2)),
                                      Integer.valueOf(periodArray.get(1)),
                                        to_Day );
        }
    }
}