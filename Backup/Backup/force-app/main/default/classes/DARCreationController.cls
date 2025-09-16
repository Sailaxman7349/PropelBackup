public with sharing class DARCreationController {
    
    public class accountRelatedWrapper{
        @AuraEnabled public List<Contact> contacts { get; set; }
        @AuraEnabled public List<Opportunity> opportunities { get; set; }	
    }
    @AuraEnabled
    public static accountRelatedWrapper getRelatedData(String accountId) {
        accountRelatedWrapper result = new accountRelatedWrapper();
        try {
            system.debug('Account Id: ' + accountId);
            
            result.contacts = [SELECT Id, Name FROM Contact WHERE AccountId = :accountId];
            system.debug('Related Contacts: ' + result.contacts);
            
            result.opportunities = [SELECT Id, Name FROM Opportunity WHERE AccountId = :accountId];
            system.debug('Related Opportunities: ' + result.opportunities);
            
        } catch (Exception ex) {
            system.debug('Error in getRelatedData: ' + ex.getMessage());
            throw new AuraHandledException('Failed to retrieve related data: ' + ex.getMessage());
        }
        system.debug('Related Data: ' + result);
        return result;
    }

    @AuraEnabled
    public static Opportunity getOpportunityRecord(Id OpportunityId){
        system.debug('Id ' + opportunityId);
        List<Opportunity> opportunities = [SELECT Id, Name, AccountId FROM Opportunity WHERE Id = :OpportunityId];
        System.debug(opportunities + 'oppty');
        if(opportunities !=null || opportunities.size() > 0 || !opportunities.isEmpty() ) {
            return opportunities[0];
        }
        return null;  
    }

    @AuraEnabled
    public static Contact getContactRecord(Id contactId){
        system.debug('Id ' + contactId);
        List<Contact> contacts = [SELECT Id, Name, AccountId FROM Contact WHERE Id = :contactId];
        System.debug('ContactList'+ contacts);
        if(contacts !=null || contacts.size() > 0 || !contacts.isEmpty() ) {
            return contacts[0];
        }
        return null;
    }

    @AuraEnabled
    public static case getCaseRelatedData(Id caseId) {
        Case caseRecord = [SELECT Id, Call_Type_Text__c, Service_type__c, Activity_Description__c, 
                           Plant_Pincode__c, Plant_Address1__c, Plant_Country_Formula__c,Plant_State_Formula__c, 
                           Plant_District_Formula__c, Plant_City_Formula__c, Service_Region__c, 
                           AccountId, ContactId, Contact_Name__c FROM Case Where Id = :caseId];
        return caseRecord;
    }
    
    
    public class stateCountryWrapper{
        @AuraEnabled 
        public string userState;
        @AuraEnabled
        public String userCountry;
        @AuraEnabled
        public String errorMsg;
    }
    
    @AuraEnabled(cacheable=true)
    public static stateCountryWrapper getLoggedInUserState() {
        
        Id currentUserId = UserInfo.getUserId();
        
        List<Territory_User_Mapping__c> mappings = [
            SELECT State__c, Country__c 
            FROM Territory_User_Mapping__c
            WHERE Sales_Manager__c = :currentUserId
            OR State_Head__c = :currentUserId
            OR Cluster_Head__c = :currentUserId
            OR Regional_Head__c = :currentUserId
            OR Country_Head__c = :currentUserId
            LIMIT 1
        ];
        system.debug('Record:'+mappings);
        stateCountryWrapper scWrapper = new stateCountryWrapper();
        
        if (!mappings.isEmpty()) {
            System.debug('State: ' + mappings[0].State__c);
            System.debug('Country: ' + mappings[0].Country__c);
            
            scWrapper.userState =  mappings[0].State__c;
            scWrapper.userCountry = mappings[0].Country__c;
            return scWrapper;
        } else {
            System.debug('No matching state found.');
            return null;
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<User> getAllUsers() {
        String currentUserId = UserInfo.getUserId();
        return [SELECT Id, Name 
                FROM User 
                WHERE IsActive = true 
                AND Department__c = 'Sales' 
                AND Profile.Name IN ('Sales Manager', 'Executive', 'Country Head India', 'Export Region Head', 'Global Region Head', 'MD', 'JMD', 'Country Head')
                AND Id != :currentUserId
                ORDER BY Name];
    }
    
    
    @AuraEnabled
    public static LWCServerCalloutWrapper darRecordDML(AM_Travel__c darRecord, Boolean isInsert, Boolean isUpdate) {
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            if (isInsert) {
                insert darRecord;
                wrapper.isSuccess = true;
                wrapper.messageList.add('DAR record has been created successfully.');
                wrapper.result = darRecord;  
                wrapper.resultList.add(darRecord);   
            } else {
                wrapper.isSuccess = false;
                wrapper.messageList.add('Invalid operation type.');
            }
        } catch (DmlException e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = 'Error: ' + e.getMessage();
            wrapper.exceptionObj = e;
            wrapper.exceptionStackTrace = e.getStackTraceString();
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = 'Unknown Error: ' + e.getMessage();
            wrapper.exceptionObj = e;
            wrapper.exceptionStackTrace = e.getStackTraceString();
        }
        
        return wrapper;
    }
}