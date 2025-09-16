public class AM_CaseActivityController {

    public class PickListWrapper {
        @AuraEnabled
        public String label { get; set; }
        @AuraEnabled
        public String value { get; set; }
    }
    
    @AuraEnabled
    public static List<PickListWrapper> getActivitySelectedMachineTypes(String accountId, String plantName) {
        system.debug('AccountId:' +accountId);
        system.debug('Plant Name:'+ plantName);
        List<PickListWrapper> machineTypeWrappers = new List<PickListWrapper>();
        try {
            List<Asset> assets = [SELECT Id, Machine_Type__c FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantName];
            system.debug('Assets:'+assets);
            Set<String> machineTypesName = new Set<String>();

            for (Asset ast : assets) {
                if(ast.Machine_Type__c != '' && !machineTypesName.contains(ast.Machine_Type__c)){
                    machineTypesName.add(ast.Machine_Type__c);
                    PickListWrapper machineTypeWrapper = new PickListWrapper();
                    machineTypeWrapper.label = ast.Machine_Type__c;
                    machineTypeWrapper.value = ast.Machine_Type__c;
                    machineTypeWrappers.add(machineTypeWrapper);
                }
            }
            system.debug(machineTypeWrappers);
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        return machineTypeWrappers;
    }
    @AuraEnabled
    public static List<PickListWrapper> getActivityMachineModels(String accountId, String plantName, List<String> selectedMachineTypes) {
        system.debug('accountId --> '+accountId);
        system.debug('plantName -> '+plantName);
        system.debug('selectedMachineTypes -> '+selectedMachineTypes);
        
        List<PickListWrapper> machineModelWrappers = new List<PickListWrapper>();
        try {
            Set<String> selectedMachineTypeSet = new Set<String>(selectedMachineTypes);
            system.debug('SelectedmachineTypeSet:'+selectedMachineTypeSet);
            
            Set<String> machineModelsName = new Set<String>();
            
            List<Asset> assets = [SELECT Id, Machine_Model__c FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantName AND Machine_Type__c IN :selectedMachineTypeSet];
            
            for (Asset ass : assets) {
                if(ass.Machine_Model__c != '' && !machineModelsName.contains(ass.Machine_Model__c)){
                	machineModelsName.add(ass.Machine_Model__c);
                    PickListWrapper machineModelWrapper = new PickListWrapper();
                    machineModelWrapper.label = ass.Machine_Model__c;
                    machineModelWrapper.value = ass.Machine_Model__c;
                    machineModelWrappers.add(machineModelWrapper);
            }
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        return machineModelWrappers;
    }
    
    @AuraEnabled
    public static List<PickListWrapper> getActivityMachineSerials(String accountId, String plantName, List<String> selectedMachineTypes, List<String> selectedMachineModels ) {
        List<PickListWrapper> machineSerialWrappers = new List<PickListWrapper>();
        try {
            Set<String> selectedMachineTypeSet = new Set<String>(selectedMachineTypes);
            system.debug('selectedMachineTypeSet:'+selectedMachineTypeSet);
            Set<String> selectedMachineModelSet = new Set<String>(selectedMachineModels);
            system.debug('selectedMachineModelSet:'+selectedMachineModelSet);
            
            Set<String> machineSerialsName = new Set<String>();
            
            List<Asset> assets = [SELECT Id, SerialNumber FROM Asset WHERE AccountId = :accountId AND Plant__c = :plantName AND Machine_Type__c IN :selectedMachineTypeSet AND Machine_Model__c IN :selectedMachineModelSet];
            system.debug('Assets:'+ assets);
            for (Asset ass : assets) {
                if(ass.SerialNumber != '' && !machineSerialsName.contains(ass.SerialNumber)){
                    machineSerialsName.add(ass.SerialNumber);
                    PickListWrapper machineSerialWrapper = new PickListWrapper();
                    machineSerialWrapper.label = ass.SerialNumber;
                    machineSerialWrapper.value = ass.SerialNumber;
                    machineSerialWrappers.add(machineSerialWrapper);
            }
            }
            system.debug(machineSerialWrappers);
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        return machineSerialWrappers;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContactsByAccount(String accountId) {
        system.debug('Account Id:' +accountId);
        return [SELECT Id, Name FROM Contact WHERE AccountId = :accountId];
    }
}