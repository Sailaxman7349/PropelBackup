global class AM_PreventiveVisitTaskSchedularBatch implements Database.Batchable<sObject>,Database.Stateful {
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id, Unique_Identifier__c, Regional_Manager__c, LastPrevVisitEndDate__c, Unique_Identifier_Assignment__c FROM Plant__c  WHERE LastPrevVisitEndDate__c <= today OR LastPrevVisitEndDate__c = NULL]);
    }

    global void execute(Database.BatchableContext BC, List<Plant__c> plants) {
        Set<String> plantIdentifiers = new Set<String>();
        for (Plant__c plant : plants) {
            plantIdentifiers.add(plant.Unique_Identifier__c);
        }
        
        List<Preventive_Visit_Plan_Configuration__c> plans = [SELECT Id,
                                                               Unique_Identifier__c, 
                                                               Schedule_Days__c,
                                                               No_Of_Visits__c,
                                                               Visit_Frequency_In_Months__c,
                                                               PV_Plan_Status__c
                                                           FROM Preventive_Visit_Plan_Configuration__c
                                                           WHERE Unique_Identifier__c IN :plantIdentifiers AND PV_Plan_Status__c =: AM_Constants.PV_PLAN_STATUS];
        Map<String, Preventive_Visit_Plan_Configuration__c> planMap = new Map<String, Preventive_Visit_Plan_Configuration__c>();
        for (Preventive_Visit_Plan_Configuration__c plan : plans) {
            planMap.put(plan.Unique_Identifier__c, plan);
        }
        
        List<Task> tasksToInsert = new List<Task>();
        List<Plant__c> plantsToUpdate = new List<Plant__c>();
        
        Date today = Date.today();
        
        for (Plant__c plant : plants) {

            Preventive_Visit_Plan_Configuration__c matchingPlan = planMap.get(plant.Unique_Identifier__c);
            List<Service_Territory_User_Mapping__c> userMappings = [SELECT State__c,
                                                                      City__c,
                                                                      Regional_Manager__c,
                                                                      Substitute_RM__c,
                                                                      Unique_Identifier_Assignment__c 
                                                                  FROM Service_Territory_User_Mapping__c
                                                                  WHERE Regional_Manager__c = :plant.Regional_Manager__c];
            if (matchingPlan != null && !userMappings.isEmpty()) {
                Id regionalManagerId = plant.Regional_Manager__c;
                Id substituteRMId = userMappings[0].Substitute_RM__c;
                if (plant.LastPrevVisitEndDate__c != null && plant.LastPrevVisitEndDate__c > today) {
                    continue;
                }

                Decimal frequencyInDays = matchingPlan.Schedule_Days__c;
                Integer recurrenceInterval = frequencyInDays.intValue();
                Integer noVisits = Integer.valueOf(matchingPlan.No_Of_Visits__c);
                Integer noMonthsFreq = Integer.valueOf(matchingPlan.Visit_Frequency_In_Months__c);
                Date endDate = today.addMonths(noMonthsFreq);
                
				List<Leaves__c> leaves = [SELECT Id, Start_Date__c, End_Date__c, Service_Engineer__c FROM Leaves__c WHERE Start_Date__c <= :today AND End_Date__c >= :today AND Service_Engineer__c = :regionalManagerId LIMIT 1];
                
                for (Integer i = 0; i < noVisits; i++) {
                    Task task = new Task();
                    task.Subject = AM_Constants.PREVENTIVE_TASK_SUBJECT;
                    if(leaves!=null && !leaves.isEmpty() && substituteRMId != null){
                        task.OwnerId = substituteRMId;
                    } else{
                    	task.OwnerId = regionalManagerId;
                    }
                    task.WhatId = plant.Id;
                    task.ActivityDate = endDate;
                    task.Description = AM_Constants.PREVENTIVE_TASK_DESCRIPTION;
                    tasksToInsert.add(task);
                }
                
                plant.LastPrevVisitEndDate__c = endDate;
                plantsToUpdate.add(plant);
            }
        }
        
        if (!tasksToInsert.isEmpty()) {
            insert tasksToInsert;
        }
        
        if (!plantsToUpdate.isEmpty()) {
            update plantsToUpdate;
        }
    }
    
    public void finish(Database.BatchableContext bc) {

    }
}