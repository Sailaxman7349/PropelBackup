@isTest
public class AM_SurveyResponseHandlerTest {

    @isTest
    static void testUpdateCasesWithRatings() {
       List<Account> accountsToInsert = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            accountsToInsert.add(new Account(Name = 'Test Account ' + i));
        }
        insert accountsToInsert;

        List<Case> casesToInsert = new List<Case>();
        Set<Id> invitationIds = new Set<Id>();
        
        for (Integer i = 0; i < 5; i++) {
            Case caseRecord = new Case(
                Subject = 'Test Case ' + i,
                InvitationId__c = accountsToInsert[i].Id
            );
            casesToInsert.add(caseRecord);
            invitationIds.add(caseRecord.InvitationId__c);
        }
        
        insert casesToInsert;

        Map<Id, List<Decimal>> serviceRatings = new Map<Id, List<Decimal>>();
        Map<Id, List<Decimal>> spareRatings = new Map<Id, List<Decimal>>();

        for (Id invitationId : invitationIds) {
            serviceRatings.put(invitationId, new List<Decimal>{3.5, 2.5, 4.0});
            spareRatings.put(invitationId, new List<Decimal>{1.5, 2.0, 3.5});
        }

        Test.startTest();
        AM_SurveyResponseHandler.updateCasesWithRatings(serviceRatings, spareRatings, invitationIds);
        Test.stopTest();

        List<Case> updatedCases = [SELECT Id, Least_Service_Rating__c, Least_Spare_Rating__c FROM Case WHERE InvitationId__c IN :invitationIds];
        
        for (Case caseRecord : updatedCases) {
            System.assertNotEquals(null, caseRecord.Least_Service_Rating__c, 'Least Service Rating should not be null');
            System.assertNotEquals(null, caseRecord.Least_Spare_Rating__c, 'Least Spare Rating should not be null');
            System.assertEquals(2.5, caseRecord.Least_Service_Rating__c, 'Least Service Rating should be the minimum value (2.5)');
            System.assertEquals(1.5, caseRecord.Least_Spare_Rating__c, 'Least Spare Rating should be the minimum value (1.5)');
        }
    }

    @isTest
    static void testUpdateCasesWithEmptyRatings() {
        List<Account> accountsToInsert = new List<Account>();
        for (Integer i = 0; i < 3; i++) {
            accountsToInsert.add(new Account(Name = 'Test Account ' + i));
        }
        insert accountsToInsert;

        List<Case> casesToInsert = new List<Case>();
        Set<Id> invitationIds = new Set<Id>();
        
        for (Integer i = 0; i < 3; i++) {
            Case caseRecord = new Case(
                Subject = 'Test Case ' + i,
                InvitationId__c = accountsToInsert[i].Id 
            );
            casesToInsert.add(caseRecord);
            invitationIds.add(caseRecord.InvitationId__c); 
        }
        
        insert casesToInsert;

        Map<Id, List<Decimal>> serviceRatings = new Map<Id, List<Decimal>>();
        Map<Id, List<Decimal>> spareRatings = new Map<Id, List<Decimal>>();

        Test.startTest();
        AM_SurveyResponseHandler.updateCasesWithRatings(serviceRatings, spareRatings, invitationIds);
        Test.stopTest();

        List<Case> updatedCases = [SELECT Id, Least_Service_Rating__c, Least_Spare_Rating__c FROM Case WHERE InvitationId__c IN :invitationIds];
        
        for (Case caseRecord : updatedCases) {
            System.assertEquals(null, caseRecord.Least_Service_Rating__c, 'Least Service Rating should be null when no ratings provided');
            System.assertEquals(null, caseRecord.Least_Spare_Rating__c, 'Least Spare Rating should be null when no ratings provided');
        }
    }
}