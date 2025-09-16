public class AM_SurveyResponseHandler {
    @InvocableMethod
    public static void handleSurveyResponseFlow(List<Id> surveyResponseIds) {
        List<SurveyResponse> newResponses = [
            SELECT Id, Status, InvitationId 
            FROM SurveyResponse 
            WHERE Id IN :surveyResponseIds
        ];
        Map<Id, SurveyResponse> oldResponses = new Map<Id, SurveyResponse>([
            SELECT Id, Status 
            FROM SurveyResponse 
            WHERE Id IN :surveyResponseIds
        ]);

        handleAfterUpdate(newResponses, oldResponses);
    }
    
    public static void handleAfterUpdate(List<SurveyResponse> newResponses, Map<Id, SurveyResponse> oldResponses) {
        List<Id> completedSurveyIds = new List<Id>();
        Set<Id> invitationIds = new Set<Id>();
        
        for (SurveyResponse sr : newResponses) {
            SurveyResponse oldSurveyResponse = oldResponses.get(sr.Id);
            if (sr.Status == AM_Constants.CASE_COMPLETED_STATUS) {
                completedSurveyIds.add(sr.Id);
                invitationIds.add(sr.InvitationId);
            }
        }

        System.debug('Completed Survey IDs: ' + completedSurveyIds);
        System.debug('Invitation IDs: ' + invitationIds);

        if (!completedSurveyIds.isEmpty()) {
            processSurveyResponses(completedSurveyIds, invitationIds);
        }
    }

    private static void processSurveyResponses(List<Id> completedSurveyIds, Set<Id> invitationIds) {
        List<SurveyQuestionResponse> questionResponses = [
            SELECT Id, ResponseId, QuestionId, InvitationId, NumberValue 
            FROM SurveyQuestionResponse 
            WHERE ResponseId IN :completedSurveyIds
        ];

        System.debug('Fetched Survey Question Responses Count: ' + questionResponses.size());

        Map<Id, List<Decimal>> serviceRatings = new Map<Id, List<Decimal>>();
        Map<Id, List<Decimal>> spareRatings = new Map<Id, List<Decimal>>();

        for (SurveyQuestionResponse qResponse : questionResponses) {
            SurveyQuestion question = [
                SELECT Id, Name 
                FROM SurveyQuestion 
                WHERE Id = :qResponse.QuestionId
                LIMIT 1
            ];

            System.debug('Processing Question: ' + question.Name + ' for InvitationId: ' + qResponse.InvitationId);

            if (question.Name != null) {
                if (question.Name.contains(AM_Constants.SERVICE_VAR)) {
                    if (!serviceRatings.containsKey(qResponse.InvitationId)) {
                        serviceRatings.put(qResponse.InvitationId, new List<Decimal>());
                    }
                    serviceRatings.get(qResponse.InvitationId).add(qResponse.NumberValue);
                } else if (question.Name.contains(AM_Constants.SPARE_VAR)) {
                    if (!spareRatings.containsKey(qResponse.InvitationId)) {
                        spareRatings.put(qResponse.InvitationId, new List<Decimal>());
                    }
                    spareRatings.get(qResponse.InvitationId).add(qResponse.NumberValue);
                }
            }
        }

        updateCasesWithRatings(serviceRatings, spareRatings, invitationIds);
    }

    public static void updateCasesWithRatings(Map<Id, List<Decimal>> serviceRatings, Map<Id, List<Decimal>> spareRatings, Set<Id> invitationIds) {
        List<Case> casesToUpdate = [
            SELECT Id, Least_Service_Rating__c, Least_Spare_Rating__c, InvitationId__c 
            FROM Case 
            WHERE InvitationId__c IN :invitationIds
        ];

        System.debug('Fetched Cases Count: ' + casesToUpdate.size());

        for (Case caseRecord : casesToUpdate) {
            Decimal leastServiceRating = serviceRatings.containsKey(caseRecord.InvitationId__c) ? findMinimum(serviceRatings.get(caseRecord.InvitationId__c)) : null;
            Decimal leastSpareRating = spareRatings.containsKey(caseRecord.InvitationId__c) ? findMinimum(spareRatings.get(caseRecord.InvitationId__c)) : null;

            caseRecord.Least_Service_Rating__c = leastServiceRating;
            caseRecord.Least_Spare_Rating__c = leastSpareRating;

            System.debug('Updating Case ' + caseRecord.Id + ' with Least Service Rating: ' + leastServiceRating + ' and Least Spare Rating: ' + leastSpareRating);
        }

        if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
            System.debug('Updated Cases Count: ' + casesToUpdate.size());
        }
    }

    public static Decimal findMinimum(List<Decimal> values) {
        Decimal minValue = null;
        for (Decimal value : values) {
            if (minValue == null || value < minValue) {
                minValue = value;
            }
        }
        return minValue;
    }
}