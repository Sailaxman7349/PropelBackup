public without sharing  class AM_TravelTriggerHandler
{
    public Boolean isInsert;
    public Boolean isUpdate;
    public Id loggedInUserId;
    public List<AM_Travel__c> oldTravelList {get;set;}
    public List<AM_Travel__c> newTravelList {get;set;}
    public Map<Id, AM_Travel__c> newTravelMap {get;set;}
    public Map<Id, AM_Travel__c> oldTravelMap {get;set;}
    public AM_TravelExpenseBuilder travelExpenseBuilder {get;set;}
    public AM_TravelEventBuilder travelEventBuilder {get;set;}
    //  public calculateEngineerMandays calculateEngineerMandays {get;set;}
    
    public AM_TravelTriggerHandler(Boolean isInsertParam,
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
                                       this.loggedInUserId = UserInfo.getUserId();
                                   }
    
    public void beforeInsert() {
        travelExpenseBuilder = new AM_TravelExpenseBuilder(isInsert,
                                                           isUpdate,
                                                           oldTravelList,
                                                           newTravelList,
                                                           newTravelMap,
                                                           oldTravelMap);
        travelExpenseBuilder.execute();
    }
    public void afterInsert() {
        travelEventBuilder = new AM_TravelEventBuilder(isInsert,
                                                       isUpdate,
                                                       oldTravelList,
                                                       newTravelList,
                                                       newTravelMap,
                                                       oldTravelMap);
        travelEventBuilder.onAfterInsert();
        calculateEngineerMandays(newTravelList);
		TravelMemberHelper.createTravelMembers(newTravelList);
		
        
    } 
    public void beforeUpdate() {
        travelExpenseBuilder = new AM_TravelExpenseBuilder(isInsert,
                                                           isUpdate,
                                                           oldTravelList,
                                                           newTravelList,
                                                           newTravelMap,
                                                           oldTravelMap);
        travelExpenseBuilder.execute();
    }
    public void beforeDelete() {
        deleteExpenses(oldTravelList);
        manDaysCalculationForDelete(oldTravelList);
    }
    public void afterUpdate() {
        List<Am_Travel__c> oldDars = new List<Am_Travel__c>();
        List<Am_Travel__c> newDars = new List<Am_Travel__c>();
        for(AM_Travel__c dar : newTravelList){
            Am_Travel__c oldDar = oldTravelMap.get(dar.Id);
            if(dar.Case__c != oldDar.Case__C){
                oldDars.add(oldDar);
                newDars.add(dar);
            }
        }
        
        
        if(oldDars.size() > 0){
            manDaysCalculationForDelete(oldDars);
        }
        if(newDars.size() > 0){
            calculateEngineerMandays(newDars);
        }
        
    }
    
    private void calculateEngineerMandays(List<AM_Travel__c> newDARs){
        Set<Id> engineerIds = new Set<Id>();
        Set<Id> expenseIds = new Set<Id>();
        Map<Id, Decimal> userCountMap = new Map<Id, Decimal>();
        List<AM_Travel__c> updateList = new List<AM_Travel__c>();
        set<Id> caseIds = new set<Id>();
        List<Case> updateCases = new List<Case>();
        
        for(AM_Travel__c at : newDARs){
            expenseIds.add(at.Expense__c);    
        }
        List<AM_Travel__c> previousDars = [Select ID,CreatedbyID,Expense__c,Engineer_number_of_Mandays__c,Case__c from AM_Travel__c where Expense__c IN :expenseIds and Case__c != NULL];
        for(AM_Travel__c at : previousDars ){
            caseIds.add(at.Case__c);
            if (!userCountMap.containsKey(at.Expense__c)) {
                userCountMap.put(at.Expense__c, 1.0);
            }
            else{
                userCountMap.put(at.Expense__c, userCountMap.get(at.Expense__c) + 1.0);
            }
        }
        for(AM_Travel__c at : previousDars ){
            at.Engineer_number_of_Mandays__c = 1.0 / userCountMap.get(at.Expense__c);
            updateList.add(at);
        }
        
        Update updateList;
        List<AM_Travel__c> darList = new List<AM_Travel__c>();
        updateCaseEngineerMandays(caseIds,darList);
        
        
    }
    private void manDaysCalculationForDelete(List<AM_Travel__c> deletedDARs) {
        Set<Id> expenseIds = new Set<Id>();
        Set<Id> caseIds = new Set<Id>();
        system.debug('deletedDARs'+deletedDARs);
        // Collect Expense IDs from the DARs being deleted
        for (AM_Travel__c dar : deletedDARs) {
            if (dar.Expense__c != null) {
                expenseIds.add(dar.Expense__c);
                caseIds.add(dar.Case__c);
            }
        }
        
        if (expenseIds.isEmpty()) return; // No expenses, nothing to update
        
        for(AM_Travel__c dar : [SELECT Id, Expense__c, Engineer_number_of_Mandays__c, Case__c
                                            FROM AM_Travel__c
                                WHERE Expense__c IN :expenseIds]){
                                    caseIds.add(dar.Case__c);
                                }
        
        system.debug('caseIds'+caseIds);
        // Query remaining DARs related to the same Expense__c, excluding the ones being deleted
        List<AM_Travel__c> remainingDARs = [SELECT Id, Expense__c, Engineer_number_of_Mandays__c, Case__c
                                            FROM AM_Travel__c
                                            WHERE Expense__c IN :expenseIds
                                            AND Id NOT IN :deletedDARs];
        
        // Map to hold the DARs for each expense
        system.debug('remainingDARs'+remainingDARs);
        Map<Id, List<AM_Travel__c>> darByExpenseMap = new Map<Id, List<AM_Travel__c>>();
        
        for (AM_Travel__c dar : remainingDARs) {
            if (!darByExpenseMap.containsKey(dar.Expense__c)) {
                darByExpenseMap.put(dar.Expense__c, new List<AM_Travel__c>());
            }
            darByExpenseMap.get(dar.Expense__c).add(dar);
        }
        
        List<AM_Travel__c> darsToUpdate = new List<AM_Travel__c>();
        system.debug('darByExpenseMap'+darByExpenseMap);
        // Recalculate the Engineer Mandays for remaining DARs
        for (Id expenseId : darByExpenseMap.keySet()) {
            List<AM_Travel__c> dars = darByExpenseMap.get(expenseId);
            Integer darCount = dars.size();
            system.debug('darCount'+darCount);
            // Only recalculate if more than one DAR exists for the same expense
            if (darCount > 0) {
                Decimal engineerMandays = 1.0 / darCount;
                
                for (AM_Travel__c dar : dars) {
                    dar.Engineer_number_of_Mandays__c = engineerMandays;
                    darsToUpdate.add(dar);
                }
            }
        }
        
        // Update the remaining DARs
        if (!darsToUpdate.isEmpty()) {
            update darsToUpdate;
        }
        system.debug('darsToUpdate'+darsToUpdate);
        if(caseIds.size() > 0){
           updateCaseEngineerMandays(caseIds,deletedDARs);
        }
    }
    private void updateCaseEngineerMandays(Set<Id> caseIds,List<AM_Travel__c> deletedDARs) {
        List<Case> updateCases = new List<Case>();
        for(Case c : [Select Id,CaseNumber, Engineer_number_of_Mandays__c, 
                      (Select Id, Engineer_number_of_Mandays__c from Dars__R WHERE ID NOT IN :deletedDARs) 
                      from Case where Id IN :caseIds]) {
                          Decimal noOfMandays = 0.00;
                          
                          for(AM_Travel__c childAT : c.Dars__R) {
                              noOfMandays += childAT.Engineer_number_of_Mandays__c;
                          }
                          c.Engineer_number_of_Mandays__c = noOfMandays;
                          System.debug('Case Number :'+ c.CaseNumber +' Mandays : '+noOfMandays);
                          updateCases.add(c);
                      }
        system.debug('Good So Far3'+caseIds);
        if (!updateCases.isEmpty()) {
            update updateCases;
        }
    }
    // Private method to check and delete the related AM_Expense__c if no other DARs are related
    private static void deleteExpenses(List<AM_Travel__c> oldTravelRecords) {
        // Set to store AM_Expense__c IDs
        Set<Id> expenseIdsToCheck = new Set<Id>();
        
        // Collect AM_Expense__c lookup field from deleted travel records
        for (AM_Travel__c travel : oldTravelRecords) {
            if (travel.Expense__c != null) {
                expenseIdsToCheck.add(travel.Expense__c);
            }
        }
        
        // Query other AM_Travel__c records not being deleted that are linked to the same AM_Expense__c
        Map<Id, Integer> expenseRecordCount = new Map<Id, Integer>();
        if (!expenseIdsToCheck.isEmpty()) {
            List<AM_Travel__c> relatedTravelRecords = [
                SELECT Id, Expense__c 
                FROM AM_Travel__c 
                WHERE Expense__c IN :expenseIdsToCheck
                AND Id NOT IN :oldTravelRecords
            ];
            
            // Count the related records for each AM_Expense__c
            for (AM_Travel__c relatedTravel : relatedTravelRecords) {
                if (expenseRecordCount.containsKey(relatedTravel.Expense__c)) {
                    expenseRecordCount.put(relatedTravel.Expense__c, expenseRecordCount.get(relatedTravel.Expense__c) + 1);
                } else {
                    expenseRecordCount.put(relatedTravel.Expense__c, 1);
                }
            }
            
            // Delete the AM_Expense__c if there are no other related DARs
            List<AM_Expense__c> expensesToDelete = new List<AM_Expense__c>();
            for (Id expenseId : expenseIdsToCheck) {
                if (!expenseRecordCount.containsKey(expenseId)) {
                    // No other DARs linked to this expense, so we mark it for deletion
                    expensesToDelete.add(new AM_Expense__c(Id = expenseId));
                }
            }
            
            // Perform the delete operation
            if (!expensesToDelete.isEmpty()) {
                delete expensesToDelete;
            }
        }
    }

	
}