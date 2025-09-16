public without sharing class AM_ServiceClaimController {
    @AuraEnabled(cacheable=true)
    public static UserWrapper getUserDetails(String claimId) {
        UserWrapper wrapper = new UserWrapper();
        try {
            List<AM_Claim__c> claimRecords = [SELECT Id,Total_Claim_Amount__c, Sales_User__c, Sales_User__r.Employee_Code__c, ClaimId__c, Payment_Credited_Date__c, Credited_Amount__c, Cheque_Processed_Date__c, AM_Submitter_s_State__c, AM_Submitter_s_Manager__c, Total_Approved_Amount__c FROM AM_Claim__c WHERE Id = :claimId LIMIT 1];
            
            if (claimRecords.size() > 0) {
                AM_Claim__c claimRecord = claimRecords.get(0);
                if (claimRecord.Sales_User__c != null) {
                    List<User> userDetail = [SELECT Id, Name, Cader__c, Suppiler_Code__c, Designation__c FROM User WHERE Id = :claimRecord.Sales_User__c];
                    if (userDetail.size() > 0) {
                        User user = userDetail.get(0);
                        wrapper.name = user.Name;
                        wrapper.designation = user.Designation__c;
                        wrapper.cader = user.Cader__c;
                        wrapper.supplierCode = user.Suppiler_Code__c;
                    }
                }
                wrapper.managerName = claimRecord.AM_Submitter_s_Manager__c;
                wrapper.userState = claimRecord.AM_Submitter_s_State__c;
                wrapper.employeeCode = claimRecord.Sales_User__r.Employee_Code__c;
                wrapper.claimId = claimRecord.ClaimId__c;
                wrapper.paymentCreditedDate = claimRecord.Payment_Credited_Date__c;
                wrapper.chequeProcessedDate = claimRecord.Cheque_Processed_Date__c;
                wrapper.creditedAmount = claimRecord.Credited_Amount__c;
                wrapper.totalClaimAmount = claimRecord.Total_Claim_Amount__c;
                wrapper.totalApprovedAmount = claimRecord.Total_Approved_Amount__c;
            }
        } catch (Exception e) {
            System.debug('Error in getUserDetails: ' + e.getMessage());
        }
        return wrapper;
    }
    

    @AuraEnabled(cacheable=true)
    public static List<ExpenseWrapper> getExpenseList(String claimId){
        List<ExpenseWrapper> wrapper = new List<ExpenseWrapper>();
        try {
            List<AM_Expense__c> expenses = [
    SELECT Id, Date__c, AM_District_Class__c, Warranty_Status__c, Taxi_Hire_Toll_Fee__c, Courier__c, Scan_Xerox__c, Return_Cost_for_FOC_RDC__c, Site_Purchase__c,
           CurrencyIsoCode, VehicleType__c, Start_Km__c, End_Km__c, Distance__c, Fuel_Fare__c, Lodging__c, Food__c, Travelling_Bus_Train__c, Local_Conveyance__c, 
           Material_Purchase__c,Auto__c, Hardship_Allowance__c, Other_Expenses__c,Submitter_Remarks__c,Private_Bus__c,Conveyance__c, Total_Expense__c, Description__c,
           Approver_Remarks__c,Approver_1__c,HOD_Approved_2__c,Back_Office_Approved_3__c,HR_Approved_4__c,Approved_Amount__c,Finance_Approved_5__c,GST__C,Service_Expense_Date__c,
           (SELECT Id, Company_Name__r.Name, Case__r.Account.Name,Case__r.Complaint_Activity_Id__c,Service_Type__c,Spent_Amount__c FROM Travels__r) 
    FROM AM_Expense__c 
    WHERE Claim__c = :claimId 
    ORDER BY Date__c ASC
];
                                    for (AM_Expense__c exp : expenses) {
                                                ExpenseWrapper expWrap = new ExpenseWrapper();
                                                String dateOutput = exp.Date__c.format();
                                                expWrap.expensedate = dateOutput;
                                                expwrap.serviceExpenseDate = exp.Service_Expense_Date__c;
                                                expWrap.submitterRemarks = exp.Submitter_Remarks__c;
                                                expWrap.approverRemarks = exp.Approver_Remarks__c;
                                                expWrap.noOfCallsAttended = exp.Travels__r.size(); 
                                                expWrap.warrantyStatus = exp.Warranty_Status__c;
                                                //expWrap.serviceType = exp.Service_Type__c; 
                                                expWrap.districtClass = exp.AM_District_Class__c;
                                                expWrap.travellingBusTrain = exp.Travelling_Bus_Train__c;
                                                expWrap.hotel = exp.Lodging__c;
                                                expWrap.gst = exp.GST__C;
                                                expWrap.food = exp.Food__c;
                                                expWrap.approvedAmount = exp.Approved_Amount__c;
                                                expWrap.vehicleType = exp.VehicleType__c;
                                                expWrap.startKm = exp.Start_Km__c;
                                                expWrap.endKm = exp.End_Km__c;
                                                expWrap.distance = exp.Distance__c;
                                                expWrap.fuelFare = exp.Fuel_Fare__c;
                                                expWrap.taxiHireTollFee = exp.Taxi_Hire_Toll_Fee__c;
                                                expWrap.hardshipAllowance = exp.Hardship_Allowance__c;
                                                expWrap.courier = exp.Courier__c;
                                                expWrap.scanXerox = exp.Scan_Xerox__c;
                                                expWrap.returnCostforFOCRDC = exp.Return_Cost_for_FOC_RDC__c;
                                                expWrap.Others = exp.Other_Expenses__c;
                                                expWrap.sitePurchase = exp.Site_Purchase__c;
                                                expWrap.conveyance = exp.Conveyance__c;
                                                expWrap.total = exp.Total_Expense__c;
                                                expWrap.Id = exp.Id;
                                                expWrap.auto = exp.Auto__c;
                                                expWrap.privateBus = exp.Private_Bus__c;
                                                expWrap.managerApproval = exp.Approver_1__c;
                                                expWrap.hodApproval = exp.HOD_Approved_2__c;
                                                expWrap.backOfficeApproval = exp.Back_Office_Approved_3__c;
                                                expWrap.hrApproval = exp.HR_Approved_4__c;
                                                expWrap.financeApproval = exp.Finance_Approved_5__c;
                                                // Initialize lists for customer names and case numbers
                                                expWrap.customerNames = new List<String>();
                                                expWrap.caseNumbers = new List<String>();
                                                expWrap.serviceType = new List<String>();
                                                expWrap.spentAmount = new List<String>();
                                                // Loop through related AM_Travel__c records to populate customer names and case numbers
                                                for (AM_Travel__c travel : exp.Travels__r) {
                                                    expWrap.customerNames.add(travel.Case__r.Account.Name);
                                                    expWrap.caseNumbers.add(travel.Case__r.Complaint_Activity_Id__c);
                                                    expWrap.serviceType.add(travel.Service_Type__c);
                                                    expWrap.spentAmount.add(String.valueOf(travel.Spent_Amount__c));
                                                }
                                            
                                                wrapper.add(expWrap);
                                            }
                    return wrapper;
        } catch (Exception e) {
            System.debug('Error : ' + e.getMessage());
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }
    @AuraEnabled
    public static LWCServerCalloutWrapper uploadExpenseFile(String base64, String fileTitle, String pathOnClient, String expenseId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            System.debug(base64);
            System.debug(fileTitle);
            System.debug(pathOnClient);
            System.debug(expenseId);
            Blob data = EncodingUtil.base64Decode(base64);
            System.debug(data);
            ContentVersion cv = new ContentVersion ();
            cv.VersionData = EncodingUtil.base64Decode(base64);
            cv.Title = fileTitle;
            cv.PathOnClient = pathOnClient;
            cv.FirstPublishLocationId = expenseId;

            Database.SaveResult sr = Database.insert(cv, false);

            if(sr.isSuccess()){
                wrapper.isSuccess = true;
                wrapper.result = cv;
            }
            else{
                wrapper.isSuccess = false;
                System.debug('Error in upload : ' + sr.getErrors());
            }
        } 
        catch (Exception e) {
            System.debug('Error in upload : ' + e.getMessage());
            // throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }
    @AuraEnabled(cacheable=true)
    public static ExpenseLimitWrapper expenseLimitDetails(String claimId){
        ExpenseLimitWrapper wrapper = new ExpenseLimitWrapper();
        try {
            List<AM_Claim__c> claimRecords = [SELECT Id, Sales_User__c FROM AM_Claim__c WHERE Id =: claimId];
            List<User> userDetails = [SELECT Id, Cader__c FROM USER WHERE Id =: claimRecords.get(0).Sales_User__c];
            List<RecordType> recordTypeId = [SELECT Id, Name FROM RecordType WHERE DeveloperName =: Constants.domesticRecordTypeNameService AND SobjectType = 'AM_Expense_Policy__c'];

            List<AM_Expense_Policy__c> expensePolicyRecords = [SELECT Id, Name, AM_A_Class_Cities_Hotel__c, AM_A_Class_Cities_Daily_Allowance__c, 
                                                                AM_B_Class_Cities_Hotel__c, AM_B_Class_Cities_Daily_Allowance__c,
                                                                AM_C_Class_Cities_Hotel__c, AM_C_Class_Cities_Daily_Allowance__c
                                                                FROM AM_Expense_Policy__c WHERE Name =: userDetails.get(0).Cader__c AND RecordTypeId =: recordTypeId.get(0).Id];
                                                                
            if(expensePolicyRecords.size() > 0){
                wrapper.aClassCitiesHotel = String.valueOf(expensePolicyRecords.get(0).AM_A_Class_Cities_Hotel__c);
                wrapper.aClassCitiesDailyAllowance = String.valueOf(expensePolicyRecords.get(0).AM_A_Class_Cities_Daily_Allowance__c);
                wrapper.bClassCitiesHotel = String.valueOf(expensePolicyRecords.get(0).AM_B_Class_Cities_Hotel__c);
                wrapper.bClassCitiesDailyAllowance = String.valueOf(expensePolicyRecords.get(0).AM_B_Class_Cities_Daily_Allowance__c);
                wrapper.cClassCitiesHotel = String.valueOf(expensePolicyRecords.get(0).AM_C_Class_Cities_Hotel__c);
                wrapper.cClassCitiesDailyAllowance = String.valueOf(expensePolicyRecords.get(0).AM_C_Class_Cities_Daily_Allowance__c);
            }
        }
        catch(Exception e){
            System.debug('error expenseLimitDetails : ' + e.getMessage());
        }
        return wrapper;
    }
    @AuraEnabled
    public static void updateExpensesList(List<ExpenseWrapper> expensesList){
        try {
            List<AM_Expense__c> expensesNeedToUpdate = new List<AM_Expense__c>();
            for (ExpenseWrapper wrap : expensesList) {
                AM_Expense__c exp = new AM_Expense__c();
                exp.Id = wrap.Id;
                if (wrap.warrantyStatus != null) {
                    exp.Warranty_Status__c = wrap.warrantyStatus;
                }
                if (wrap.travellingBusTrain != null) {
                    exp.Travelling_Bus_Train__c = wrap.travellingBusTrain;
                }
                if (wrap.hotel != null) {
                    exp.Lodging__c = wrap.hotel;
                }
                if (wrap.food != null) {
                    exp.Food__c = wrap.food;
                }
                if (wrap.gst != null) {
                    exp.GST__C = wrap.gst;
                }
                if (wrap.vehicleType != null) {
                    exp.VehicleType__c = wrap.vehicleType;
                }
                if (wrap.startKm != null) {
                    exp.Start_Km__c = wrap.startKm;
                }
                if (wrap.endKm != null) {
                    exp.End_Km__c = wrap.endKm;
                }
                if (wrap.taxiHireTollFee != null) {
                    exp.Taxi_Hire_Toll_Fee__c = wrap.taxiHireTollFee;
                }
                if (wrap.hardshipAllowance != null) {
                    exp.Hardship_Allowance__c = wrap.hardshipAllowance;
                }
                if(wrap.approvedAmount != null){
                    exp.Approved_Amount__c = wrap.approvedAmount;
                }
                if (wrap.courier != null) {
                    exp.Courier__c = wrap.courier;
                }
                if (wrap.scanXerox != null) {
                    exp.Scan_Xerox__c = wrap.scanXerox;
                }
                if (wrap.returnCostforFOCRDC != null ) {
                    exp.Return_Cost_for_FOC_RDC__c = wrap.returnCostforFOCRDC;
                }
                if (wrap.Others != null ) {
                    exp.Other_Expenses__c = wrap.Others;
                }
                if (wrap.auto != null  ) {
                    exp.Auto__c = wrap.auto;
                }
                if (wrap.sitePurchase != null) {
                    exp.Site_Purchase__c = wrap.sitePurchase;
                }
                if (wrap.conveyance != null) {
                    exp.Conveyance__c = wrap.conveyance;
                }
                if (wrap.privateBus != null) {
                    exp.Private_Bus__c = wrap.privateBus;
                }if(wrap.submitterRemarks != null){
                    exp.Submitter_Remarks__c = wrap.submitterRemarks;
                }if(wrap.approverRemarks != null){
                    exp.Approver_Remarks__c = wrap.approverRemarks;
                }if(wrap.managerApproval != null){
                    exp.Approver_1__c = wrap.managerApproval;
                }if(wrap.hodApproval != null){
                    exp.HOD_Approved_2__c = wrap.hodApproval;
                }if(wrap.backOfficeApproval != null){
                    exp.Back_Office_Approved_3__c = wrap.backOfficeApproval;
                }if(wrap.hrApproval != null){
                    exp.HR_Approved_4__c = wrap.hrApproval;
                }if(wrap.financeApproval != null){
                    exp.Finance_Approved_5__c = wrap.financeApproval;
                }
                
                expensesNeedToUpdate.add(exp);
            }
            if(expensesNeedToUpdate.size() != 0){
                update expensesNeedToUpdate;
            }
        } catch (Exception e) {
            System.debug('Error in expense update : ' + e.getMessage());
            //throw new AuraHandledException(e.getMessage());
        }
    }
    
        @AuraEnabled(cacheable = true)
        public static ApprovalStatusWrapper checkApprovalStatus(Id recordId) {
            ApprovalStatusWrapper wrapper = new ApprovalStatusWrapper();
            string userId = UserInfo.getUserId();
            // Check if the record is in the approval stage
            List<ProcessInstance> approvalProcesses = [
                SELECT Status ,(SELECT Id, Actor.Name, ProcessInstanceId FROM Workitems ORDER BY CREATEDDATE DESC)
                FROM ProcessInstance 
                WHERE TargetObjectId = :recordId 
                AND Status = 'Pending'
            ];
            System.debug('approvalProcesses'+approvalProcesses);
            if(approvalProcesses.size() > 0){
            for(ProcessInstance pi : approvalProcesses ){
                if(pi.Workitems.size() > 0){
                    ProcessInstanceWorkitem step = pi.Workitems[0];
                    if (step.ActorId == userId) {
                            wrapper.isApprover = true;
                            break;
                        }
                    
                    // Check if the record is assigned to a queue and if the user is a member
                    Group queue = [
                        SELECT Id, Name 
                        FROM Group 
                        WHERE Id = :step.ActorId 
                        AND Type = 'Queue'
                        LIMIT 1
                    ];
                    System.debug('queue'+queue);
                    if (queue != null) {
                        List<GroupMember> members = [SELECT UserOrGroupId 
                        FROM GroupMember 
                        WHERE GroupId = :queue.Id 
                        AND UserOrGroupId = :userId
                    ];
                    System.debug('members'+members);
                    if (members.size() > 0) {
                        wrapper.isQueueMember = true;
                        break;
                    }
                }
                }else {
                    wrapper.isInApprovalStage = false;
                }
            }
            }else{
            wrapper.isInApprovalStage = false;
            }

            
            // Get the user's role
            User user = [SELECT UserRole.DeveloperName FROM User WHERE Id = :userId];
            wrapper.roleName = user.UserRole != null ? user.UserRole.DeveloperName : null;
            
            return wrapper;
        }
    @AuraEnabled(cacheable=true)
         public static HodConditionalwrapper getHODConditionlimits(String claimId){
           HodConditionalwrapper wrapper =  new HodConditionalwrapper();
           try{
              List<Service_Claim_HOD_Condition_Types__mdt> hodConditionsRecords = [SELECT Id , Condition_Type__c , Allowance_Limit__c FROM Service_Claim_HOD_Condition_Types__mdt];
             for (Service_Claim_HOD_Condition_Types__mdt hodRecords :hodConditionsRecords){
                if(hodRecords.Condition_Type__c == 'Auto'){
                    wrapper.autoExpenseLimit = String.valueof(hodRecords.Allowance_Limit__c);
                   } else if (hodRecords.Condition_Type__c == 'Site Purchase'){
                         wrapper.sitePurchaseLimit = String.valueof(hodRecords.Allowance_Limit__c);
                     }else if (hodRecords.Condition_Type__c == 'Private Bus'){
                         wrapper.privateBusExpenseLimit = String.valueof(hodRecords.Allowance_Limit__c);
                         }else if (hodRecords.Condition_Type__c == 'Fuel Fare'){
                         wrapper.fuelFareExpenseLimit = String.valueof(hodRecords.Allowance_Limit__c);
                  }
                }
               
                
              System.debug('HOD Conditions Fetched: ' + hodConditionsRecords);
           }catch(Exception e){
            System.debug('error expenseLimitDetails : ' + e.getMessage());
        }
        return wrapper;
}

    @AuraEnabled
    public static void updateHODRequiredInClaim(String recordId,Boolean exceedLimit){
        try {
            List<AM_Expense__c> exp = [SELECT Id,Boarding_Lodging_Exceed__c FROM AM_Expense__c WHERE Claim__c = :recordId];
            String currentUserProfile = [SELECT Profile.Name FROM User WHERE Id = :UserInfo.getUserId()].Profile.Name;

            // Check if the current user's profile is 'Service Engineer'
            if (currentUserProfile == 'Service Engineer') {
                // Set the HOD_Approval_Required__c field to true
                for (AM_Expense__c e : exp) {
                    e.Boarding_Lodging_Exceed__c = exceedLimit;
                }
            // Update the claim record
             update exp;
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled(cacheable=true)
    public static List<PicklistWrapper> getPicklistValues(String objectName, List<String> fieldNames) {
        List<PicklistWrapper> picklistValues = new List<PicklistWrapper>();

        try {
            // Describe the object
            Schema.SObjectType sObjectType = Schema.getGlobalDescribe().get(objectName);
            Schema.DescribeSObjectResult describeSObjectResult = sObjectType.getDescribe();
            Map<String, Schema.SObjectField> fieldMap = describeSObjectResult.fields.getMap();
            
            // Iterate over the field names
            for (String fieldName : fieldNames) {
                if (fieldMap.containsKey(fieldName)) {
                    Schema.DescribeFieldResult fieldDescribe = fieldMap.get(fieldName).getDescribe();
                    
                    // Check if the field is a picklist
                    if (fieldDescribe.getType() == Schema.DisplayType.Picklist) {
                        List<Schema.PicklistEntry> picklistEntries = fieldDescribe.getPicklistValues();
                        
                        // Loop through picklist values and add to the list
                        for (Schema.PicklistEntry entry : picklistEntries) {
                            picklistValues.add(new PicklistWrapper(fieldName, entry.getLabel(), entry.getValue()));
                        }
                    } else {
                        throw new IllegalArgumentException('Field ' + fieldName + ' is not a picklist');
                    }
                } else {
                    throw new IllegalArgumentException('Field ' + fieldName + ' does not exist');
                }
            }
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
        System.debug('Good so far'+picklistValues );
        return picklistValues;
    }
    
    public class ApprovalReassignmentRequest {
        @InvocableVariable(required=true)
        public Id recordId;
        
        @InvocableVariable(required=true)
        public Id userId;
    }
    public class ApprovalStatusWrapper {
        @AuraEnabled
        public Boolean isInApprovalStage { get; set; }
        
        @AuraEnabled
        public Boolean isApprover { get; set; }
        
        @AuraEnabled
        public Boolean isQueueMember { get; set; }
        
        @AuraEnabled
        public String roleName { get; set; }
    }

    public  class UserWrapper{
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String designation {get;set;}
        @AuraEnabled public String cader {get;set;}
        @AuraEnabled public String managerName {get;set;}
        @AuraEnabled public String userState {get;set;}
        @AuraEnabled public String employeeCode {get;set;}
        @AuraEnabled public String claimId {get;set;}
        @AuraEnabled public Date paymentCreditedDate {get;set;}
        @AuraEnabled public Date chequeProcessedDate {get;set;}
        @AuraEnabled public String supplierCode {get;set;}
        @AuraEnabled public Decimal creditedAmount {get;set;}
        @AuraEnabled public Decimal totalClaimAmount {get;set;}
        @AuraEnabled public Decimal totalApprovedAmount {get;set;}

        public UserWrapper(){
            this.name = '-';
            this.designation = '-';
            this.cader = '-';
            this.managerName = '-';
            this.userState = '-';
            this.employeeCode = '-';
            this.claimId = '-';
            this.supplierCode = '-';
        }
    }
    public  class ExpenseWrapper{
        @AuraEnabled public String expensedate {get;set;}
        @AuraEnabled public Decimal noOfCallsAttended {get;set;}
        @AuraEnabled public String warrantyStatus {get;set;}
        @AuraEnabled public List<String> serviceType {get;set;}
        @AuraEnabled public List<String> customerNames {get;set;}
        @AuraEnabled public List<String> caseNumbers {get;set;}
        @AuraEnabled public List<String> spentAmount {get;set;}
        @AuraEnabled public String districtClass {get;set;}
        @AuraEnabled public Decimal travellingBusTrain {get;set;}
        @AuraEnabled public Decimal hotel {get;set;}
        @AuraEnabled public Decimal food {get;set;}
        @AuraEnabled public String vehicleType {get;set;}
        @AuraEnabled public Decimal startKm {get;set;}
        @AuraEnabled public Decimal endKm {get;set;}
        @AuraEnabled public Decimal distance {get;set;}
        @AuraEnabled public Decimal fuelFare {get;set;}
        @AuraEnabled public Decimal taxiHireTollFee {get;set;}
        @AuraEnabled public Decimal hardshipAllowance {get;set;}
        @AuraEnabled public Decimal courier {get;set;}
        @AuraEnabled public Decimal scanXerox {get;set;}
        @AuraEnabled public Decimal returnCostforFOCRDC {get;set;}
        @AuraEnabled public Decimal Others {get;set;}
        @AuraEnabled public Decimal gst {get;set;}
        @AuraEnabled public Decimal auto {get;set;}
        @AuraEnabled public Decimal sitePurchase {get;set;}
        @AuraEnabled public String conveyance {get;set;}
        @AuraEnabled public Decimal total {get;set;}
        @AuraEnabled public Decimal approvedAmount {get;set;}
        @AuraEnabled public Decimal privateBus {get;set;}
        @AuraEnabled public String Id {get;set;}
        @AuraEnabled public String submitterRemarks {get;set;}
        @AuraEnabled public String approverRemarks {get;set;}
        @AuraEnabled public Boolean managerApproval {get;set;}
        @AuraEnabled public Boolean hodApproval {get;set;}
        @AuraEnabled public Boolean backOfficeApproval {get;set;}
        @AuraEnabled public Boolean hrApproval {get;set;}
        @AuraEnabled public Boolean financeApproval {get;set;}
        @AuraEnabled public Date serviceExpenseDate {get;set;}
    }
    public class ExpenseLimitWrapper{
        @AuraEnabled public String aClassCitiesHotel {get;set;}
        @AuraEnabled public String aClassCitiesDailyAllowance {get;set;}
        @AuraEnabled public String bClassCitiesHotel {get;set;}
        @AuraEnabled public String bClassCitiesDailyAllowance {get;set;}
        @AuraEnabled public String cClassCitiesHotel {get;set;}
        @AuraEnabled public String cClassCitiesDailyAllowance {get;set;}

        public ExpenseLimitWrapper(){
            this.aClassCitiesHotel = '';
            this.aClassCitiesDailyAllowance = '';
            this.bClassCitiesHotel = '';
            this.bClassCitiesDailyAllowance = '';
            this.cClassCitiesHotel = '';
            this.cClassCitiesDailyAllowance = '';
        }
    }
     public class HodConditionalwrapper{
        @AuraEnabled public String autoExpenseLimit {get;set;}
        @AuraEnabled public String sitePurchaseLimit {get;set;}
        @AuraEnabled public String privateBusExpenseLimit {get;set;}
        @AuraEnabled public String fuelFareExpenseLimit {get;set;}
      
    }
    public class PicklistWrapper {
        @AuraEnabled public String fieldName { get; set; }
        @AuraEnabled public String label { get; set; }
        @AuraEnabled public String value { get; set; }
        
        public PicklistWrapper(String fieldName, String label, String value) {
            this.fieldName = fieldName;
            this.label = label;
            this.value = value;
        }
    }
}