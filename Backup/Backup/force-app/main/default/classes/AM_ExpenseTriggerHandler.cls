public without sharing  class AM_ExpenseTriggerHandler
{
    public Boolean isInsert;
    public Boolean isUpdate;
    public Id loggedInUserId;
    public List<AM_Expense__c> oldExpenseList {get;set;}
    public List<AM_Expense__c> newExpenseList {get;set;}
    public Map<Id, AM_Expense__c> newExpenseMap {get;set;}
    public Map<Id, AM_Expense__c> oldExpenseMap {get;set;}
    public AM_ExpenseClaimBuilder claimBuilder {get;set;}
    public AM_ExpenseTriggerHandler(Boolean isInsertParam,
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
        this.loggedInUserId = UserInfo.getUserId();
        claimBuilder = new AM_ExpenseClaimBuilder(isInsert,
                                             isUpdate,
                                             oldExpenseList,
                                             newExpenseList,
                                             newExpenseMap,
                                             oldExpenseMap);

    }
    public void beforeInsert() {
        claimBuilder.execute();
    }
    public void beforeUpdate() {
        claimBuilder.execute();
    }
}