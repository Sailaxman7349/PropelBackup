public without sharing  class ExpenseClaimCompController {
    @AuraEnabled(cacheable=true)
    public static LWCServerCalloutWrapper getExpenseList(String claimId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        List<AM_Expense__c> expenses = new List<AM_Expense__c>();
        try {
            expenses = [SELECT Id, Date__c, AM_District_Class__c, CurrencyIsoCode, VehicleType__c, Start_Km__c, End_Km__c, Distance__c, Fuel_Fare__c, Lodging__c, Food__c, Travelling_Bus_Train__c, Local_Conveyance__c, Material_Purchase__c, Hardship_Allowance__c, Other_Expenses__c, Total_Expense__c, Total_Expense_International__c, Description__c, Approver_1__c, Approver_2__c, Approver_3__c, Approver_4__c, Approver_Remarks__c FROM AM_Expense__c WHERE Claim__c =: claimId ORDER BY Date__c ASC];
            wrapper.resultList = expenses;
            wrapper.isSuccess = true;
            System.debug('Result : ' + wrapper.resultList);
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            System.debug('Error : ' + e.getMessage());
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper updateExpensesList(List<AM_Expense__c> expensesList){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            List<Database.SaveResult> srList = Database.update(expensesList, true);
            wrapper.isSuccess = true;
            List<String> errorMessages = new List<String>();
            for(Database.SaveResult sr : srList){
                if(!sr.isSuccess()){
                    wrapper.isSuccess = false;
                    for (Database.Error err : sr.getErrors()) {
                        errorMessages.add(err.getMessage());
                    }
                }
            }
            if (!errorMessages.isEmpty()) {
                wrapper.errorMsg = String.join(errorMessages, '; ');
            }
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.errorMsg = e.getMessage();
            System.debug('Error in expense update : ' + e.getMessage());
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled(cacheable=true)
    public static ColumnsVisibilityWrapper calculateColumnsVisibility(String claimId){
        ColumnsVisibilityWrapper wrapper = new ColumnsVisibilityWrapper();
        try {
            List<AM_Claim__c> claimRecords = [SELECT Id, Sales_User__c, Approval_Status__c, A_Class_Cities_Hotel__c, A_Class_Cities_Daily_Allowance__c, 
                                              B_Class_Cities_Hotel__c, B_Class_Cities_Daily_Allowance__c,
                                              C_Class_Cities_Hotel__c, C_Class_Cities_Daily_Allowance__c
                                              FROM AM_Claim__c WHERE Id =: claimId];
            List<User> userList = [SELECT Id, UserRoleId, ManagerId FROM User WHERE Id =: claimRecords.get(0).Sales_User__c];
            List<UserRole> approval2RoleId = [SELECT Id, Name FROM UserRole WHERE Name = :Constants.Approver2Role LIMIT 1];
            List<UserRole> approval2ManagerRoleId = [SELECT Id, Name FROM UserRole WHERE Name = :Constants.Approval2ManagerRole LIMIT 1];
            List<UserRole> approval3RoleId = [SELECT Id, Name FROM UserRole WHERE Name = :Constants.Approver3Role LIMIT 1];
            List<UserRole> approval4RoleId = [SELECT Id, Name FROM UserRole WHERE Name = :Constants.Approver4Role LIMIT 1];

            if(claimRecords.size() > 0 && userList.size() > 0 && approval2RoleId.size() > 0 && approval3RoleId.size() > 0 && approval4RoleId.size() > 0  && approval2ManagerRoleId.size() > 0){
                if(UserInfo.getUserId() == claimRecords.get(0).Sales_User__c && (claimRecords.get(0).Approval_Status__c == Constants.OpenStatus || claimRecords.get(0).Approval_Status__c == Constants.RejectedStatus)){
                    wrapper.userLoggedInBeforeApproval = true;
                }
                if(UserInfo.getUserId() == claimRecords.get(0).Sales_User__c && (claimRecords.get(0).Approval_Status__c == Constants.SubmittedStatus || claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerStatus || claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyOsoStatus || claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerHRDStatus || claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerFinanceStatus)){
                    wrapper.userLoggedInSubmittedStage = true;
                }
                else if(UserInfo.getUserId() == userList.get(0).ManagerId && claimRecords.get(0).Approval_Status__c == Constants.SubmittedStatus){
                    wrapper.approver1LoggedIn = true;
                    wrapper.disabledSelectAllApprover1 = false;
                }
                else if(UserInfo.getUserRoleId() == approval2RoleId.get(0).Id && claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerStatus || UserInfo.getUserRoleId() == approval2ManagerRoleId.get(0).Id && claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerStatus){
                    wrapper.approver2LoggedIn = true;
                    wrapper.disabledSelectAllApprover2 = false;
                }
                else if(UserInfo.getUserRoleId() == approval3RoleId.get(0).Id){
                    wrapper.hideHyperlinkInDate = true;
                    if(UserInfo.getUserRoleId() == approval3RoleId.get(0).Id && claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyOsoStatus){
                        wrapper.approver3LoggedIn = true;
                        wrapper.disabledSelectAllApprover3 = false;
                    }
                }
                else if(UserInfo.getUserRoleId() == approval4RoleId.get(0).Id){
                    wrapper.hideHyperlinkInDate = true;
                    if(UserInfo.getUserRoleId() == approval4RoleId.get(0).Id && claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerHRDStatus){
                        wrapper.approver4LoggedIn = true;
                        wrapper.disabledSelectAllApprover4 = false;
                    }
                }
            }

            List<AM_Expense__c> expenseList = [SELECT Id, (SELECT Id, District_Class__c, Country__c FROM Travels__r) FROM AM_Expense__c WHERE Claim__c =: claimId ORDER BY Date__c ASC];
            wrapper.expenseList = expenseList;

            for(AM_Expense__c expense : expenseList){
                wrapper.districtClassMap.put(expense.Id, '');
                for(AM_Travel__c travel : expense.Travels__r){
                    wrapper.countryMap.put(expense.Id, travel.Country__c);
                    if(travel.District_Class__c == 'A'){
                        wrapper.districtClassMap.put(expense.Id, 'A');
                        break;
                    }
                    else if(travel.District_Class__c == 'B'){
                        wrapper.districtClassMap.put(expense.Id, 'B');
                    }
                    else if(travel.District_Class__c == 'C'){
                        if(!wrapper.districtClassMap.containsKey(expense.Id)){
                            wrapper.districtClassMap.put(expense.Id, 'C');
                        }
                    }
                }
            }

            //List<AM_Claim__c> claimRecords = [SELECT Id, Sales_User__c FROM AM_Claim__c WHERE Id =: claimId];
            //List<User> userDetails = [SELECT Id, Cader__c FROM USER WHERE Id =: claimRecords.get(0).Sales_User__c];
            //List<RecordType> recordTypeId = [SELECT Id, Name FROM RecordType WHERE DeveloperName =: Constants.domesticRecordTypeName  AND SobjectType = 'AM_Expense_Policy__c'];

            /*List<AM_Expense_Policy__c> expensePolicyRecords = [SELECT Id, Name, AM_A_Class_Cities_Hotel__c, AM_A_Class_Cities_Daily_Allowance__c, 
                                                                AM_B_Class_Cities_Hotel__c, AM_B_Class_Cities_Daily_Allowance__c,
                                                                AM_C_Class_Cities_Hotel__c, AM_C_Class_Cities_Daily_Allowance__c
                                                                FROM AM_Expense_Policy__c WHERE Name =: userDetails.get(0).Cader__c AND RecordTypeId =: recordTypeId.get(0).Id];*/
            
            if(!claimRecords.isEmpty() && claimRecords.size() > 0){
                wrapper.expenseLimitMap.put('A_Hotel', String.valueOf(claimRecords.get(0).A_Class_Cities_Hotel__c));
                wrapper.expenseLimitMap.put('A_Allowance', String.valueOf(claimRecords.get(0).A_Class_Cities_Daily_Allowance__c));
                wrapper.expenseLimitMap.put('B_Hotel', String.valueOf(claimRecords.get(0).B_Class_Cities_Hotel__c));
                wrapper.expenseLimitMap.put('B_Allowance', String.valueOf(claimRecords.get(0).B_Class_Cities_Daily_Allowance__c));
                wrapper.expenseLimitMap.put('C_Hotel', String.valueOf(claimRecords.get(0).C_Class_Cities_Hotel__c));
                wrapper.expenseLimitMap.put('C_Allowance', String.valueOf(claimRecords.get(0).C_Class_Cities_Daily_Allowance__c));
            }
            // System.debug('expenseLimitMap : ' + wrapper.expenseLimitMap);

        } catch (Exception e) {
            System.debug('error : ' + e.getMessage());
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled(cacheable=true)
    public static ColumnsVisibilityWrapper calculateColumnsVisibilityInt(String claimId){
        ColumnsVisibilityWrapper wrapper = new ColumnsVisibilityWrapper();
        try {
            List<AM_Claim__c> claimRecords = [SELECT Id, Sales_User__c, Approval_Status__c, AFRICA_Food__c, AFRICA_Hotel__c, AFRICA_OPE__c,
                                              ANDEAN_Food__c, ANDEAN_Hotel__c, ANDEAN_OPE__c, CARIBBEAN_Food__c, CARIBBEAN_Hotel__c, CARIBBEAN_OPE__c, CENTRAL_AMERICA_Food__c,
                                              CENTRAL_AMERICA_Hotel__c, CENTRAL_AMERICA_OPE__c, CIS_Food__c, CIS_Hotel__c, CIS_OPE__c, EUROPE_Food__c, EUROPE_Hotel__c, EUROPE_OPE__c,
                                              MIDDLE_EAST_Food__c, MIDDLE_EAST_Hotel__c, MIDDLE_EAST_OPE__c, NORTH_AMERICA_Food__c, NORTH_AMERICA_Hotel__c, NORTH_AMERICA_OPE__c,
                                              OCEANIA_Food__c, OCEANIA_Hotel__c, OCEANIA_OPE__c, REST_OF_SOUTH_AMERICA_Food__c, REST_OF_SOUTH_AMERICA_Hotel__c, REST_OF_SOUTH_AMERICA_OPE__c,
                                              ROW_Food__c, ROW_Hotel__c, ROW_OPE__c, SAARC_Food__c, SAARC_Hotel__c, SAARC_OPE__c, SOUTH_EAST_ASIA_Food__c, SOUTH_EAST_ASIA_Hotel__c, SOUTH_EAST_ASIA_OPE__c 
                                              FROM AM_Claim__c WHERE Id =: claimId];
            List<User> userList = [SELECT Id, UserRoleId, ManagerId FROM User WHERE Id =: claimRecords.get(0).Sales_User__c];
            List<UserRole> approval2RoleId = [SELECT Id, Name FROM UserRole WHERE Name = :Constants.Approver2Role LIMIT 1];
            List<UserRole> approval2ManagerRoleId = [SELECT Id, Name FROM UserRole WHERE Name = :Constants.Approval2ManagerRole LIMIT 1];
            List<UserRole> approval3RoleId = [SELECT Id, Name FROM UserRole WHERE Name = :Constants.Approver3Role LIMIT 1];
            List<UserRole> approval4RoleId = [SELECT Id, Name FROM UserRole WHERE Name = :Constants.Approver4Role LIMIT 1];

            if(claimRecords.size() > 0 && userList.size() > 0 && approval2RoleId.size() > 0 && approval3RoleId.size() > 0 && approval4RoleId.size() > 0  && approval2ManagerRoleId.size() > 0){
                if(UserInfo.getUserId() == claimRecords.get(0).Sales_User__c && (claimRecords.get(0).Approval_Status__c == Constants.OpenStatus || claimRecords.get(0).Approval_Status__c == Constants.RejectedStatus)){
                    wrapper.userLoggedInBeforeApproval = true;
                }
                if(UserInfo.getUserId() == claimRecords.get(0).Sales_User__c && (claimRecords.get(0).Approval_Status__c == Constants.SubmittedStatus || claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerStatus || claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyOsoStatus || claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerHRDStatus || claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerFinanceStatus)){
                    wrapper.userLoggedInSubmittedStage = true;
                }
                else if(UserInfo.getUserId() == userList.get(0).ManagerId && claimRecords.get(0).Approval_Status__c == Constants.SubmittedStatus){
                    wrapper.approver1LoggedIn = true;
                    wrapper.disabledSelectAllApprover1 = false;
                }
                else if(UserInfo.getUserRoleId() == approval2RoleId.get(0).Id && claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerStatus || UserInfo.getUserRoleId() == approval2ManagerRoleId.get(0).Id && claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerStatus){
                    wrapper.approver2LoggedIn = true;
                    wrapper.disabledSelectAllApprover2 = false;
                }
                else if(UserInfo.getUserRoleId() == approval3RoleId.get(0).Id){
                    wrapper.hideHyperlinkInDate = true;
                    if(UserInfo.getUserRoleId() == approval3RoleId.get(0).Id && claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyOsoStatus){
                        wrapper.approver3LoggedIn = true;
                        wrapper.disabledSelectAllApprover3 = false;
                    }
                }
                else if(UserInfo.getUserRoleId() == approval4RoleId.get(0).Id){
                    wrapper.hideHyperlinkInDate = true;
                    if(UserInfo.getUserRoleId() == approval4RoleId.get(0).Id && claimRecords.get(0).Approval_Status__c == Constants.ApprovedbyManagerHRDStatus){
                        wrapper.approver4LoggedIn = true;
                        wrapper.disabledSelectAllApprover4 = false;
                    }
                }
            }

            List<AM_Expense__c> expenseList = [SELECT Id, (SELECT Id, District_Class__c, Country__c FROM Travels__r) FROM AM_Expense__c WHERE Claim__c =: claimId ORDER BY Date__c ASC];
            wrapper.expenseList = expenseList;

            for(AM_Expense__c expense : expenseList){
                wrapper.districtClassMap.put(expense.Id, '');
                for(AM_Travel__c travel : expense.Travels__r){
                    wrapper.countryMap.put(expense.Id, travel.Country__c);
                    wrapper.districtClassMap.put(expense.Id, travel.District_Class__c);
                }
            }

            // List<AM_Claim__c> claimRecords = [SELECT Id, Sales_User__c FROM AM_Claim__c WHERE Id =: claimId];
            //List<User> userDetails = [SELECT Id, Cader__c FROM USER WHERE Id =: claimRecords.get(0).Sales_User__c];
            //String caderName = userDetails.get(0).Cader__c + ' - International';
            //List<RecordType> recordTypeId = [SELECT Id, Name FROM RecordType WHERE DeveloperName =: Constants.internationalRecordTypeName AND SobjectType = 'AM_Expense_Policy__c'];
            
            /*List<AM_Expense_Policy__c> expensePolicyRecords = [SELECT Id, Name, AFRICA_Food__c, AFRICA_Hotel__c, AFRICA_OPE__c,
                                                                ANDEAN_Food__c, ANDEAN_Hotel__c, ANDEAN_OPE__c, CARIBBEAN_Food__c, CARIBBEAN_Hotel__c, CARIBBEAN_OPE__c, CENTRAL_AMERICA_Food__c,
                                                                CENTRAL_AMERICA_Hotel__c, CENTRAL_AMERICA_OPE__c, CIS_Food__c, CIS_Hotel__c, CIS_OPE__c, EUROPE_Food__c, EUROPE_Hotel__c, EUROPE_OPE__c,
                                                                MIDDLE_EAST_Food__c, MIDDLE_EAST_Hotel__c, MIDDLE_EAST_OPE__c, NORTH_AMERICA_Food__c, NORTH_AMERICA_Hotel__c, NORTH_AMERICA_OPE__c,
                                                                OCEANIA_Food__c, OCEANIA_Hotel__c, OCEANIA_OPE__c, REST_OF_SOUTH_AMERICA_Food__c, REST_OF_SOUTH_AMERICA_Hotel__c, REST_OF_SOUTH_AMERICA_OPE__c,
                                                                ROW_Food__c, ROW_Hotel__c, ROW_OPE__c, SAARC_Food__c, SAARC_Hotel__c, SAARC_OPE__c, SOUTH_EAST_ASIA_Food__c, SOUTH_EAST_ASIA_Hotel__c, SOUTH_EAST_ASIA_OPE__c
                                                                FROM AM_Expense_Policy__c WHERE Name =: caderName AND RecordTypeId =: recordTypeId.get(0).Id];*/
            
            if(!claimRecords.isEmpty() && claimRecords.size() > 0){
                Map<String, Object> values = claimRecords.get(0).getPopulatedFieldsAsMap();
                for(String fieldName: values.keySet()) {
                    wrapper.expenseLimitMap.put(fieldName, String.valueOf(values.get(fieldName)));
                }
                // System.debug('expenseLimitMap : ' + wrapper.expenseLimitMap);
            }

        } catch (Exception e) {
            System.debug('error : ' + e.getMessage());
            //throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled(cacheable=true)
    public static ExpenseLimitWrapper expenseLimitDetails(String claimId){
        ExpenseLimitWrapper wrapper = new ExpenseLimitWrapper();
        try {
            List<AM_Claim__c> claimRecords = [SELECT Id, Sales_User__c, A_Class_Cities_Hotel__c, A_Class_Cities_Daily_Allowance__c, 
                                              B_Class_Cities_Hotel__c, B_Class_Cities_Daily_Allowance__c,
                                              C_Class_Cities_Hotel__c, C_Class_Cities_Daily_Allowance__c,
                                              Two_Wheeler_Fuel_Reimbursement__c, Four_Wheeler_Fuel_Reimbursement__c 
                                              FROM AM_Claim__c WHERE Id =: claimId];
            //List<User> userDetails = [SELECT Id, Cader__c FROM USER WHERE Id =: claimRecords.get(0).Sales_User__c];
            //List<RecordType> recordTypeId = [SELECT Id, Name FROM RecordType WHERE DeveloperName =: Constants.domesticRecordTypeName AND SobjectType = 'AM_Expense_Policy__c'];

            /*List<AM_Expense_Policy__c> expensePolicyRecords = [SELECT Id, Name, AM_A_Class_Cities_Hotel__c, AM_A_Class_Cities_Daily_Allowance__c, 
                                                                AM_B_Class_Cities_Hotel__c, AM_B_Class_Cities_Daily_Allowance__c,
                                                                AM_C_Class_Cities_Hotel__c, AM_C_Class_Cities_Daily_Allowance__c
                                                                FROM AM_Expense_Policy__c WHERE Name =: userDetails.get(0).Cader__c AND RecordTypeId =: recordTypeId.get(0).Id];*/
                                                                
            if(claimRecords.size() > 0){
                wrapper.aClassCitiesHotel = String.valueOf(claimRecords.get(0).A_Class_Cities_Hotel__c);
                wrapper.aClassCitiesDailyAllowance = String.valueOf(claimRecords.get(0).A_Class_Cities_Daily_Allowance__c);
                wrapper.bClassCitiesHotel = String.valueOf(claimRecords.get(0).B_Class_Cities_Hotel__c);
                wrapper.bClassCitiesDailyAllowance = String.valueOf(claimRecords.get(0).B_Class_Cities_Daily_Allowance__c);
                wrapper.cClassCitiesHotel = String.valueOf(claimRecords.get(0).C_Class_Cities_Hotel__c);
                wrapper.cClassCitiesDailyAllowance = String.valueOf(claimRecords.get(0).C_Class_Cities_Daily_Allowance__c);
                wrapper.twoWheelerFuelAllowance = String.valueOf(claimRecords.get(0).Two_Wheeler_Fuel_Reimbursement__c);
                wrapper.fourWheelerFuelAllowance = String.valueOf(claimRecords.get(0).Four_Wheeler_Fuel_Reimbursement__c);
            }
        }
        catch(Exception e){
            System.debug('error expenseLimitDetails : ' + e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled(cacheable=true)
    public static ExpenseLimitIntWrapper expenseLimitDetailsInt(String claimId){
        ExpenseLimitIntWrapper wrapper = new ExpenseLimitIntWrapper();
        try {
            List<AM_Claim__c> claimRecords = [SELECT Id, Sales_User__c, AFRICA_Food__c, AFRICA_Hotel__c, AFRICA_OPE__c,
                                                                ANDEAN_Food__c, ANDEAN_Hotel__c, ANDEAN_OPE__c, CARIBBEAN_Food__c, CARIBBEAN_Hotel__c, CARIBBEAN_OPE__c, CENTRAL_AMERICA_Food__c,
                                                                CENTRAL_AMERICA_Hotel__c, CENTRAL_AMERICA_OPE__c, CIS_Food__c, CIS_Hotel__c, CIS_OPE__c, EUROPE_Food__c, EUROPE_Hotel__c, EUROPE_OPE__c,
                                                                MIDDLE_EAST_Food__c, MIDDLE_EAST_Hotel__c, MIDDLE_EAST_OPE__c, NORTH_AMERICA_Food__c, NORTH_AMERICA_Hotel__c, NORTH_AMERICA_OPE__c,
                                                                OCEANIA_Food__c, OCEANIA_Hotel__c, OCEANIA_OPE__c, REST_OF_SOUTH_AMERICA_Food__c, REST_OF_SOUTH_AMERICA_Hotel__c, REST_OF_SOUTH_AMERICA_OPE__c,
                                                                ROW_Food__c, ROW_Hotel__c, ROW_OPE__c, SAARC_Food__c, SAARC_Hotel__c, SAARC_OPE__c, SOUTH_EAST_ASIA_Food__c, SOUTH_EAST_ASIA_Hotel__c, SOUTH_EAST_ASIA_OPE__c 
                                                                FROM AM_Claim__c WHERE Id =: claimId];
            //List<User> userDetails = [SELECT Id, Cader__c FROM USER WHERE Id =: claimRecords.get(0).Sales_User__c];
            //String caderName = userDetails.get(0).Cader__c + ' - International';
            //List<RecordType> recordTypeId = [SELECT Id, Name FROM RecordType WHERE DeveloperName =: Constants.internationalRecordTypeName AND SobjectType = 'AM_Expense_Policy__c'];

            /*List<AM_Expense_Policy__c> expensePolicyRecords = [SELECT Id, Name, AFRICA_Food__c, AFRICA_Hotel__c, AFRICA_OPE__c,
                                                               ANDEAN_Food__c, ANDEAN_Hotel__c, ANDEAN_OPE__c, CARIBBEAN_Food__c, CARIBBEAN_Hotel__c, CARIBBEAN_OPE__c, CENTRAL_AMERICA_Food__c,
                                                               CENTRAL_AMERICA_Hotel__c, CENTRAL_AMERICA_OPE__c, CIS_Food__c, CIS_Hotel__c, CIS_OPE__c, EUROPE_Food__c, EUROPE_Hotel__c, EUROPE_OPE__c,
                                                               MIDDLE_EAST_Food__c, MIDDLE_EAST_Hotel__c, MIDDLE_EAST_OPE__c, NORTH_AMERICA_Food__c, NORTH_AMERICA_Hotel__c, NORTH_AMERICA_OPE__c,
                                                               OCEANIA_Food__c, OCEANIA_Hotel__c, OCEANIA_OPE__c, REST_OF_SOUTH_AMERICA_Food__c, REST_OF_SOUTH_AMERICA_Hotel__c, REST_OF_SOUTH_AMERICA_OPE__c,
                                                               ROW_Food__c, ROW_Hotel__c, ROW_OPE__c, SAARC_Food__c, SAARC_Hotel__c, SAARC_OPE__c, SOUTH_EAST_ASIA_Food__c, SOUTH_EAST_ASIA_Hotel__c, SOUTH_EAST_ASIA_OPE__c
                                                               FROM AM_Expense_Policy__c WHERE Name =: caderName AND RecordTypeId =: recordTypeId.get(0).Id];*/
            
            if(claimRecords.size() > 0){
                wrapper.africa_Food = String.valueOf(claimRecords.get(0).AFRICA_Food__c);
                wrapper.africa_Hotel = String.valueOf(claimRecords.get(0).AFRICA_Hotel__c);
                wrapper.africa_OPE = String.valueOf(claimRecords.get(0).AFRICA_OPE__c);
                wrapper.andean_Food = String.valueOf(claimRecords.get(0).ANDEAN_Food__c);
                wrapper.andean_Hotel = String.valueOf(claimRecords.get(0).ANDEAN_Hotel__c);
                wrapper.andean_OPE = String.valueOf(claimRecords.get(0).ANDEAN_OPE__c);
                wrapper.caribbean_Food = String.valueOf(claimRecords.get(0).CARIBBEAN_Food__c);
                wrapper.caribbean_Hotel = String.valueOf(claimRecords.get(0).CARIBBEAN_Hotel__c);
                wrapper.caribbean_OPE = String.valueOf(claimRecords.get(0).CARIBBEAN_OPE__c);
                wrapper.centralAmerica_Food = String.valueOf(claimRecords.get(0).CENTRAL_AMERICA_Food__c);
                wrapper.centralAmerica_Hotel = String.valueOf(claimRecords.get(0).CENTRAL_AMERICA_Hotel__c);
                wrapper.centralAmerica_OPE = String.valueOf(claimRecords.get(0).CENTRAL_AMERICA_OPE__c);
                wrapper.cis_Food = String.valueOf(claimRecords.get(0).CIS_Food__c);
                wrapper.cis_Hotel = String.valueOf(claimRecords.get(0).CIS_Hotel__c);
                wrapper.cis_OPE = String.valueOf(claimRecords.get(0).CIS_OPE__c);
                wrapper.europe_Food = String.valueOf(claimRecords.get(0).EUROPE_Food__c);
                wrapper.europe_Hotel = String.valueOf(claimRecords.get(0).EUROPE_Hotel__c);
                wrapper.europe_OPE = String.valueOf(claimRecords.get(0).EUROPE_OPE__c);
                wrapper.middleEast_Food = String.valueOf(claimRecords.get(0).MIDDLE_EAST_Food__c);
                wrapper.middleEast_Hotel = String.valueOf(claimRecords.get(0).MIDDLE_EAST_Hotel__c);
                wrapper.middleEast_OPE = String.valueOf(claimRecords.get(0).MIDDLE_EAST_OPE__c);
                wrapper.northAmerica_Food = String.valueOf(claimRecords.get(0).NORTH_AMERICA_Food__c);
                wrapper.northAmerica_Hotel = String.valueOf(claimRecords.get(0).NORTH_AMERICA_Hotel__c);
                wrapper.northAmerica_OPE = String.valueOf(claimRecords.get(0).NORTH_AMERICA_OPE__c);
                wrapper.oceania_Food = String.valueOf(claimRecords.get(0).OCEANIA_Food__c);
                wrapper.oceania_Hotel = String.valueOf(claimRecords.get(0).OCEANIA_Hotel__c);
                wrapper.oceania_OPE = String.valueOf(claimRecords.get(0).OCEANIA_OPE__c);
                wrapper.restOfSouthAmerica_Food = String.valueOf(claimRecords.get(0).REST_OF_SOUTH_AMERICA_Food__c);
                wrapper.restOfSouthAmerica_Hotel = String.valueOf(claimRecords.get(0).REST_OF_SOUTH_AMERICA_Hotel__c);
                wrapper.restOfSouthAmerica_OPE = String.valueOf(claimRecords.get(0).REST_OF_SOUTH_AMERICA_OPE__c);
                wrapper.row_Food = String.valueOf(claimRecords.get(0).ROW_Food__c);
                wrapper.row_Hotel = String.valueOf(claimRecords.get(0).ROW_Hotel__c);
                wrapper.row_OPE = String.valueOf(claimRecords.get(0).ROW_OPE__c);
                wrapper.saarc_Food = String.valueOf(claimRecords.get(0).SAARC_Food__c);
                wrapper.saarc_Hotel = String.valueOf(claimRecords.get(0).SAARC_Hotel__c);
                wrapper.saarc_OPE = String.valueOf(claimRecords.get(0).SAARC_OPE__c);
                wrapper.southEastAsia_Food = String.valueOf(claimRecords.get(0).SOUTH_EAST_ASIA_Food__c);
                wrapper.southEastAsia_Hotel = String.valueOf(claimRecords.get(0).SOUTH_EAST_ASIA_Hotel__c);
                wrapper.southEastAsia_OPE = String.valueOf(claimRecords.get(0).SOUTH_EAST_ASIA_OPE__c);
            }
        }
        catch(Exception e){
            System.debug('error : ' + e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper uploadExpenseFile(String base64, String fileTitle, String pathOnClient, String expenseId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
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

    @AuraEnabled
    public static List<ContentDocument> getAttachments(String expenseId){
        List<ContentDocument> cdList = new List<ContentDocument>();
        try {
            List<ContentDocumentLink> cdlList =  [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: expenseId];
            System.debug('cdlList : ' + cdlList);

            if(cdlList.size() > 0 && !cdlList.isEmpty()){
                Set<Id> cdIds = new Set<Id>();
                for(ContentDocumentLink cdl : cdlList){
                    cdIds.add(cdl.ContentDocumentId);
                }

                cdList = [SELECT Id, Title FROM ContentDocument WHERE Id IN :cdIds];
            }
        } 
        catch (Exception e) {
            System.debug('Error in upload : ' + e.getMessage());
            // throw new AuraHandledException(e.getMessage());
        }
        return cdList;
    }

    @AuraEnabled
    public static LWCServerCalloutWrapper deleteAttachment(String contentDocId){
        LWCServerCalloutWrapper wrapper = new LWCServerCalloutWrapper();
        try {
            List<ContentDocument> cdList =  [SELECT Id FROM ContentDocument WHERE Id =: contentDocId];
            wrapper.isSuccess = false;
            if(cdList.size() > 0 && !cdList.isEmpty()){
                delete cdList;
                wrapper.isSuccess = true;
            }
        } 
        catch (Exception e) {
            System.debug('Error in upload : ' + e.getMessage());
            // throw new AuraHandledException(e.getMessage());
        }
        return wrapper;
    }

    @AuraEnabled(cacheable=true)
    public static UserWrapper getUserDetails(String claimId){
        UserWrapper wrapper = new UserWrapper();
        try {
            List<AM_Claim__c> claimRecords = [SELECT Id, Sales_User__c, AM_Submitter_s_State__c, AM_Submitter_s_Manager__c FROM AM_Claim__c WHERE Id =: claimId LIMIT 1];
            if(claimRecords.get(0).Sales_User__c != null){
                List<User> userDetail = [SELECT Id, Name, Cader__c, Designation__c FROM User WHERE Id =: claimRecords.get(0).Sales_User__c];
                wrapper.name = userDetail.get(0).Name;
                if(userDetail.get(0).Designation__c != null){
                    wrapper.designation = userDetail.get(0).Designation__c;
                }
                if(userDetail.get(0).Cader__c != null){
                    wrapper.cader = userDetail.get(0).Cader__c;
                }
                if(claimRecords.get(0).AM_Submitter_s_Manager__c != null){
                    wrapper.managerName = claimRecords.get(0).AM_Submitter_s_Manager__c;
                }
                if(claimRecords.get(0).AM_Submitter_s_State__c != null){
                    wrapper.userState = claimRecords.get(0).AM_Submitter_s_State__c;
                }
            }
        } 
        catch (Exception e) {
            System.debug('Error in getUserDetails : ' + e.getMessage());
        }
        return wrapper;
    }

    public without sharing class ColumnsVisibilityWrapper{
        @AuraEnabled public Boolean userLoggedInBeforeApproval {get;set;}
        //@AuraEnabled public Boolean userLoggedInAfterApproval {get;set;}
        @AuraEnabled public Boolean userLoggedInSubmittedStage {get;set;}
        @AuraEnabled public Boolean approver1LoggedIn {get;set;}
        @AuraEnabled public Boolean approver2LoggedIn {get;set;}
        @AuraEnabled public Boolean approver3LoggedIn {get;set;}
        @AuraEnabled public Boolean approver4LoggedIn {get;set;}
        @AuraEnabled public Boolean disabledSelectAllApprover1 {get;set;}
        @AuraEnabled public Boolean disabledSelectAllApprover2 {get;set;}
        @AuraEnabled public Boolean disabledSelectAllApprover3 {get;set;}
        @AuraEnabled public Boolean disabledSelectAllApprover4 {get;set;}
        @AuraEnabled public Boolean hideHyperlinkInDate {get;set;}
        @AuraEnabled public List<AM_Expense__c> expenseList {get;set;}
        @AuraEnabled public Map<String, String> districtClassMap {get;set;}
        @AuraEnabled public Map<String, String> expenseLimitMap {get;set;}
        @AuraEnabled public Map<String, String> countryMap {get;set;}

        public ColumnsVisibilityWrapper(){
            this.userLoggedInBeforeApproval = false;
            //sthis.userLoggedInAfterApproval = false;
            this.userLoggedInSubmittedStage = false;
            this.approver1LoggedIn = false;
            this.approver2LoggedIn = false;
            this.approver3LoggedIn = false;
            this.approver4LoggedIn = false;
            this.disabledSelectAllApprover1 = true;
            this.disabledSelectAllApprover2 = true;
            this.disabledSelectAllApprover3 = true;
            this.disabledSelectAllApprover4 = true;
            this.hideHyperlinkInDate = false;
            this.expenseList = new List<AM_Expense__c>();
            this.districtClassMap = new Map<String, String>();
            this.expenseLimitMap = new Map<String, String>();
            this.countryMap = new Map<String, String>();
        }
    }

    public without sharing class ExpenseLimitWrapper{
        @AuraEnabled public String aClassCitiesHotel {get;set;}
        @AuraEnabled public String aClassCitiesDailyAllowance {get;set;}
        @AuraEnabled public String bClassCitiesHotel {get;set;}
        @AuraEnabled public String bClassCitiesDailyAllowance {get;set;}
        @AuraEnabled public String cClassCitiesHotel {get;set;}
        @AuraEnabled public String cClassCitiesDailyAllowance {get;set;}
        @AuraEnabled public String twoWheelerFuelAllowance {get;set;}
        @AuraEnabled public String fourWheelerFuelAllowance {get;set;}

        public ExpenseLimitWrapper(){
            this.aClassCitiesHotel = '';
            this.aClassCitiesDailyAllowance = '';
            this.bClassCitiesHotel = '';
            this.bClassCitiesDailyAllowance = '';
            this.cClassCitiesHotel = '';
            this.cClassCitiesDailyAllowance = '';
            this.twoWheelerFuelAllowance = '';
            this.fourWheelerFuelAllowance = '';
        }
    }

    public without sharing class UserWrapper{
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String designation {get;set;}
        @AuraEnabled public String cader {get;set;}
        @AuraEnabled public String managerName {get;set;}
        @AuraEnabled public String userState {get;set;}

        public UserWrapper(){
            this.name = '-';
            this.designation = '-';
            this.cader = '-';
            this.managerName = '-';
            this.userState = '-';
        }
    }

    public without sharing class ExpenseLimitIntWrapper{
        @AuraEnabled public String africa_Food  {get;set;}
        @AuraEnabled public String africa_Hotel {get;set;}
        @AuraEnabled public String africa_OPE   {get;set;}
        @AuraEnabled public String andean_Food  {get;set;}
        @AuraEnabled public String andean_Hotel {get;set;}
        @AuraEnabled public String andean_OPE   {get;set;}
        @AuraEnabled public String caribbean_Food  {get;set;}
        @AuraEnabled public String caribbean_Hotel {get;set;}
        @AuraEnabled public String caribbean_OPE   {get;set;}
        @AuraEnabled public String centralAmerica_Food  {get;set;}
        @AuraEnabled public String centralAmerica_Hotel {get;set;}
        @AuraEnabled public String centralAmerica_OPE   {get;set;}
        @AuraEnabled public String cis_Food  {get;set;}
        @AuraEnabled public String cis_Hotel {get;set;}
        @AuraEnabled public String cis_OPE   {get;set;}
        @AuraEnabled public String europe_Food  {get;set;}
        @AuraEnabled public String europe_Hotel {get;set;}
        @AuraEnabled public String europe_OPE   {get;set;}
        @AuraEnabled public String middleEast_Food  {get;set;}
        @AuraEnabled public String middleEast_Hotel {get;set;}
        @AuraEnabled public String middleEast_OPE   {get;set;}
        @AuraEnabled public String northAmerica_Food  {get;set;}
        @AuraEnabled public String northAmerica_Hotel {get;set;}
        @AuraEnabled public String northAmerica_OPE   {get;set;}
        @AuraEnabled public String oceania_Food  {get;set;}
        @AuraEnabled public String oceania_Hotel {get;set;}
        @AuraEnabled public String oceania_OPE   {get;set;}
        @AuraEnabled public String restOfSouthAmerica_Food  {get;set;}
        @AuraEnabled public String restOfSouthAmerica_Hotel {get;set;}
        @AuraEnabled public String restOfSouthAmerica_OPE   {get;set;}
        @AuraEnabled public String row_Food  {get;set;}
        @AuraEnabled public String row_Hotel {get;set;}
        @AuraEnabled public String row_OPE   {get;set;}
        @AuraEnabled public String saarc_Food  {get;set;}
        @AuraEnabled public String saarc_Hotel {get;set;}
        @AuraEnabled public String saarc_OPE   {get;set;}
        @AuraEnabled public String southEastAsia_Food  {get;set;}
        @AuraEnabled public String southEastAsia_Hotel {get;set;}
        @AuraEnabled public String southEastAsia_OPE   {get;set;}
    }
}