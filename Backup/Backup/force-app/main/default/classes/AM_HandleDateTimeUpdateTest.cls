@isTest
private class AM_HandleDateTimeUpdateTest {
    
    @isTest
    static void testBeforeInsert() {
        List<Equipment_Gate_Dispatch__c> dispatchList = new List<Equipment_Gate_Dispatch__c>();
        
        Equipment_Gate_Dispatch__c dispatch1 = new Equipment_Gate_Dispatch__c(Date__c = '2024-05-23', Time__c = '08:00:00');
        Equipment_Gate_Dispatch__c dispatch2 = new Equipment_Gate_Dispatch__c(Date__c = '2024-05-24', Time__c = '13:30:00');
        Equipment_Gate_Dispatch__c dispatch3 = new Equipment_Gate_Dispatch__c(Date__c = '2024-05-25', Time__c = '18:45:00');
        
        dispatchList.add(dispatch1);
        dispatchList.add(dispatch2);
        dispatchList.add(dispatch3);
        
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert dispatchList;
        }
        Test.stopTest();
        
        List<Equipment_Gate_Dispatch__c> insertedDispatches = [SELECT Id,Date__c,Time__c,Date_Time__c FROM Equipment_Gate_Dispatch__c WHERE Id IN :dispatchList];
        
        for (Equipment_Gate_Dispatch__c dispatch : insertedDispatches) {
            Date dateInstance = Date.valueOf(dispatch.Date__c);
            List<String> timeParts = dispatch.Time__c.split(':');
            Integer hours = Integer.valueOf(timeParts[0]);
            Integer minutes = Integer.valueOf(timeParts[1]);
            Integer seconds = Integer.valueOf(timeParts[2]);
            DateTime expectedDateTime = DateTime.newInstance(dateInstance.year(), dateInstance.month(), dateInstance.day(), 
                                                            hours, minutes, seconds);
            Assert.areEqual(expectedDateTime, dispatch.Date_Time__c, 'Date_Time__c field is not populated correctly.');
        }
    }
    
    @isTest
    static void testBeforeUpdate() {
        Equipment_Gate_Dispatch__c dispatch = new Equipment_Gate_Dispatch__c(Date__c = '2024-05-23', Time__c = '08:00:00');
        insert dispatch;
        
        dispatch.Date__c = '2024-05-24';
        dispatch.Time__c = '14:30:00';
        
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            update dispatch;
        }
        Test.stopTest();
        
        dispatch = [SELECT Id, Date__c,Time__c,Date_Time__c FROM Equipment_Gate_Dispatch__c WHERE Id = :dispatch.Id];
        
        Date dateInstance = Date.valueOf(dispatch.Date__c);
        List<String> timeParts = dispatch.Time__c.split(':');
        Integer hours = Integer.valueOf(timeParts[0]);
        Integer minutes = Integer.valueOf(timeParts[1]);
        Integer seconds = Integer.valueOf(timeParts[2]);
        DateTime expectedDateTime = DateTime.newInstance(dateInstance.year(), dateInstance.month(), dateInstance.day(), 
                                                        hours, minutes, seconds);
        Assert.areEqual(expectedDateTime, dispatch.Date_Time__c, 'Date_Time__c field is not updated correctly.');
    }
}