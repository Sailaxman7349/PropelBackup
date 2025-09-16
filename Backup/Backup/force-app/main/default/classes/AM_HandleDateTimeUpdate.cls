public with sharing class AM_HandleDateTimeUpdate {
    //Call this method on Update
    public static void execute(Map<Id,Equipment_Gate_Dispatch__c> oldRecords,
                               Map<Id,Equipment_Gate_Dispatch__c> newRecords) {
        List<Equipment_Gate_Dispatch__c> recordsToProcess = new List<Equipment_Gate_Dispatch__c>();

        for(Equipment_Gate_Dispatch__c equipment : newRecords.values()) {
            Equipment_Gate_Dispatch__c oldEquipment = oldRecords.get(equipment.Id);
            if(oldEquipment.Date__c != equipment.Date__c || oldEquipment.Time__c != equipment.Time__c) {
                recordsToProcess.add(equipment);
            }
        }
        execute(recordsToProcess);
    }

    //Call this method on Insert
    public static void execute(List<Equipment_Gate_Dispatch__c> newRecords) {
        for (Equipment_Gate_Dispatch__c dispatch : newRecords) {
            String dateValue = dispatch.Date__c;
            String timeValue = dispatch.Time__c;

            if (dateValue != null) {
                try {
                    timeValue = timeValue == NULL ? AM_Constants.DEFAULT_TIME : timeValue;
                    Date dateInstance = Date.valueOf(dateValue);

                    List<String> timeParts = timeValue.split(':');
                    if (timeParts.size() == 3) {
                        Integer hours = Integer.valueOf(timeParts[0]);
                        Integer minutes = Integer.valueOf(timeParts[1]);
                        Integer seconds = Integer.valueOf(timeParts[2]);

                        DateTime combinedDateTime = DateTime.newInstance(
                                dateInstance.year(),
                                dateInstance.month(),
                                dateInstance.day(),
                                hours,
                                minutes,
                                seconds
                        );

                        dispatch.Date_Time__c = combinedDateTime;
                    } else {
                        System.debug('Invalid time format: ' + timeValue);
                    }
                } catch (Exception e) {
                    System.debug('Error parsing date/time: ' + e.getMessage());
                }
            } else {
                System.debug('Date or Time value is null for dispatch record: ' + dispatch.Name);
            }
        }
    }
}