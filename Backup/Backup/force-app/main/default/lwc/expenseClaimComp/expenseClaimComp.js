import { LightningElement, api, wire, track } from 'lwc';
import {NavigationMixin} from 'lightning/navigation'
import getExpenseList from '@salesforce/apex/ExpenseClaimCompController.getExpenseList';
import calculateColumnsVisibility from '@salesforce/apex/ExpenseClaimCompController.calculateColumnsVisibility';
import calculateColumnsVisibilityInt from '@salesforce/apex/ExpenseClaimCompController.calculateColumnsVisibilityInt';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import AttachmentUrl1 from '@salesforce/label/c.Attachment_Url_1';
import AttachmentUrl2 from '@salesforce/label/c.Attachment_Url_2';
import updateExpensesList from '@salesforce/apex/ExpenseClaimCompController.updateExpensesList';
import expenseLimitDetails from '@salesforce/apex/ExpenseClaimCompController.expenseLimitDetails';
import expenseLimitDetailsInt from '@salesforce/apex/ExpenseClaimCompController.expenseLimitDetailsInt';
import uploadExpenseFile from '@salesforce/apex/ExpenseClaimCompController.uploadExpenseFile';
import getAttachments from '@salesforce/apex/ExpenseClaimCompController.getAttachments';
import deleteAttachment from '@salesforce/apex/ExpenseClaimCompController.deleteAttachment';
import ExpenseAttachmentTitles from '@salesforce/label/c.Expense_Attachment_Titles';
import getUserDetails from '@salesforce/apex/ExpenseClaimCompController.getUserDetails';

/* ##############  Private Property Start ############ */
let hasValueChange = false;
let hasValueChangeInt = false;
let oldData = [];
let oldDataInt = [];
let oldDataForReset = [];
let oldDataForResetInt = [];
let lstDraftValues = [];
let lstDraftValuesInt = [];
let exisitingData = [];
let exisitingDataInt = [];
let allData = [];
let allDataInt = [];

/* Using this property for display View Mode */
let obj = {
    "Travelling_Bus_Train__c": false,
    "VehicleType__c" : false,
    "Start_Km__c" : false,
    "End_Km__c" : false,
    "Fuel_Fare__c" : false,
    "Lodging__c" : false,
    "Food__c" : false,
    "Local_Conveyance__c" : false,
    "Material_Purchase__c" : false,
    "Hardship_Allowance__c" : false,
    "Other_Expenses__c" : false,
    "Description__c" : false,
    "Approver_1__c" : false,
    "Approver_2__c" : false,
    "Approver_3__c" : false,
    "Approver_4__c" : false,
    "Approver_Remarks__c" : false,
    "c_Travelling_Bus_Train__c": "",
    "c_VehicleType__c" : "",
    "c_Start_Km__c" : "",
    "c_End_Km__c" : "",
    "c_Fuel_Fare__c" : "",
    "c_Lodging__c" : "",
    "c_Food__c" : "",
    "c_Local_Conveyance__c" : "",
    "c_Material_Purchase__c" : "",
    "c_Hardship_Allowance__c" : "",
    "c_Other_Expenses__c" : "",
    "c_Description__c" : "",
    "c_Approver_1__c" : "",
    "c_Approver_2__c" : "",
    "c_Approver_3__c" : "",
    "c_Approver_4__c" : "",
    "c_Approver_Remarks__c" : ""
};

// let objInt = {
//     "Int_Lodging__c" : false,
//     "Int_Food__c" : false,
//     "Int_Other_Expenses__c" : false,
//     "Int_Description__c" : false,
//     "Int_Approver_1__c" : false,
//     "Int_Approver_2__c" : false,
//     "Int_Approver_3__c" : false,
//     "Int_Approver_4__c" : false,
//     "Int_Approver_Remarks__c" : false,
//     "c_Int_Lodging__c" : "",
//     "c_Int_Food__c" : "",
//     "c_Int_Other_Expenses__c" : "",
//     "c_Int_Description__c" : "",
//     "c_Int_Approver_1__c" : "",
//     "c_Int_Approver_2__c" : "",
//     "c_Int_Approver_3__c" : "",
//     "c_Int_Approver_4__c" : "",
//     "c_Int_Approver_Remarks__c" : ""
// };

let objInt = {
    "Lodging__c" : false,
    "Food__c" : false,
    "Other_Expenses__c" : false,
    "Description__c" : false,
    "Approver_1__c" : false,
    "Approver_2__c" : false,
    "Approver_3__c" : false,
    "Approver_4__c" : false,
    "Approver_Remarks__c" : false,
    "c_Lodging__c" : "",
    "c_Food__c" : "",
    "c_Other_Expenses__c" : "",
    "c_Description__c" : "",
    "c_Approver_1__c" : "",
    "c_Approver_2__c" : "",
    "c_Approver_3__c" : "",
    "c_Approver_4__c" : "",
    "c_Approver_Remarks__c" : ""
};

/* ############################################### */

/* Using this property for hide pencil Icon */
let displayEditButtonObj = {
    "Travelling_Bus_Train__c": '',
    "VehicleType__c" : '',
    "Start_Km__c" : '',
    "End_Km__c" : '',
    "Fuel_Fare__c" : '',
    "Lodging__c" : '',
    "Food__c" : '',
    "Local_Conveyance__c" : '',
    "Material_Purchase__c" : '',
    "Hardship_Allowance__c" : '',
    "Other_Expenses__c" : '',
    "Description__c" : '',
    "Approver_1__c" : '',
    "Approver_2__c" : '',
    "Approver_3__c" : '',
    "Approver_4__c" : '',
    "Approver_Remarks__c" : ''
};

// let displayEditButtonObjInt = {
//     "Int_Lodging__c" : 'c__iconHidden',
//     "Int_Food__c" : 'c__iconHidden',
//     "Int_Other_Expenses__c" : 'c__iconHidden',
//     "Int_Description__c" : 'c__iconHidden',
//     "Int_Approver_1__c" : 'c__iconHidden',
//     "Int_Approver_2__c" : 'c__iconHidden',
//     "Int_Approver_3__c" : 'c__iconHidden',
//     "Int_Approver_4__c" : 'c__iconHidden',
//     "Int_Approver_Remarks__c" : 'c__iconHidden'
// };

let displayEditButtonObjInt = {
    "Lodging__c" : 'c__iconHidden',
    "Food__c" : 'c__iconHidden',
    "Other_Expenses__c" : 'c__iconHidden',
    "Description__c" : 'c__iconHidden',
    "Approver_1__c" : 'c__iconHidden',
    "Approver_2__c" : 'c__iconHidden',
    "Approver_3__c" : 'c__iconHidden',
    "Approver_4__c" : 'c__iconHidden',
    "Approver_Remarks__c" : 'c__iconHidden'
};

let columnsDisabled = {
    "Travelling_Bus_Train__c": true,
    "VehicleType__c" : true,
    "Start_Km__c" : true,
    "End_Km__c" : true,
    "Fuel_Fare__c" : true,
    "Lodging__c" : true,
    "Food__c" : true,
    "Local_Conveyance__c" : true,
    "Material_Purchase__c" : true,
    "Hardship_Allowance__c" : true,
    "Other_Expenses__c" : true,
    "Description__c" : true,
    "Approver_1__c" : true,
    "Approver_2__c" : true,
    "Approver_3__c" : true,
    "Approver_4__c" : true,
    "Approver_Remarks__c" : true
}

// let columnsDisabledInt = {
//     "Int_Lodging__c" : true,
//     "Int_Food__c" : true,
//     "Int_Other_Expenses__c" : true,
//     "Int_Description__c" : true,
//     "Int_Approver_1__c" : true,
//     "Int_Approver_2__c" : true,
//     "Int_Approver_3__c" : true,
//     "Int_Approver_4__c" : true,
//     "Int_Approver_Remarks__c" : true
// }

let columnsDisabledInt = {
    "Lodging__c" : true,
    "Food__c" : true,
    "Other_Expenses__c" : true,
    "Description__c" : true,
    "Approver_1__c" : true,
    "Approver_2__c" : true,
    "Approver_3__c" : true,
    "Approver_4__c" : true,
    "Approver_Remarks__c" : true
}

let showHyperlink = {
    "showHyperlinkInDate" : true
}

let displayEndKmError = {
    "showErrorInStartKm" : false,
    "showErrorInEndKm" : false
}

const actions = [
    { label: 'Detele', name: 'delete' }
];

const columns = [
    { label: 'Attachment Name', fieldName: 'iFrameUrl', type: 'url', 
      typeAttributes: {
        label: {
            fieldName: 'Title'
        }},
    },
    {
        type: 'action',
        initialWidth:'50px',
        typeAttributes: {
            rowActions: actions
        }
    }
];


/* ############################################### */

/* ############  Private Property End ############ */
export default class ExpenseClaimComp extends NavigationMixin(LightningElement) {
    /* ##############  Public Property Starts ############ */

    @api recordId;
    @track displayFooter = false;
    @track displayFooterInt = false;
    @track isLoading = true;
    isFileLoading = false;
    @track allResponse = [];
    @track allResponseInt = [];
    @track lstRecords = [];
    @track haveLstRecords = false
    @track lstRecordsInt = [];
    @track haveLstRecordsInt = false
    @track disabledColumnsDetails = {};
    vehicleTypePickListValues;
    lstExpenseLimit = [];
    lstExpenseLimitInt = [];
    columns = columns;
    @track userInfo = {};
    @track disableSaveAction = false
    @track disableSaveActionInt = false

    fuelFareTotal = 0;
    lodgingTotal = 0;
    foodTotal = 0;
    travellingTotal = 0;
    localConveyanceTotal = 0;
    materialPurchaseTotal = 0;
    hardshipAllowanceTotal = 0;
    otherExpensesTotal = 0;
    totalExpense = 0;

    hotelInt = 0;
    foodInt = 0;
    opeInt = 0;
    totalExpenseInt = 0;

    label = {
        AttachmentUrl1,
        AttachmentUrl2,
        ExpenseAttachmentTitles
    }

    @wire(getUserDetails, {claimId : '$recordId'})
    userDetails({data, error}) {
        if(data){
            this.userInfo = data;
            // console.log('UserInfo : ' + JSON.stringify(this.userInfo));
        }
        else if(error){
            console.log('userInfo error=====> ' + JSON.stringify(error)); 
        }
    }

    /* ############## Fetching account Records ############ */
    @wire(getExpenseList, {claimId : '$recordId'}) 
    getRecords({data, error}) {
        //let { data, error } = response;
        if (data) {
            if(data.isSuccess === true){
                this.allResponse = data.resultList; //Store all the response for refresh data
                // console.log('response : ' + JSON.stringify(this.allResponse));
                hasValueChange = false;
                lstDraftValues = [];
                this.displayFooter = false;
                let result = JSON.parse(JSON.stringify(this.allResponse));
                // exisitingData = JSON.parse(JSON.stringify(this.allResponse));

                this.allResponse.forEach((item) => {
                    if(item.CurrencyIsoCode === 'INR'){
                        allData.push(item)
                        this.fuelFareTotal += item.Fuel_Fare__c || 0;
                        this.lodgingTotal += item.Lodging__c || 0;
                        this.foodTotal += item.Food__c || 0;
                        this.travellingTotal += item.Travelling_Bus_Train__c || 0;
                        this.localConveyanceTotal += item.Local_Conveyance__c || 0;
                        this.materialPurchaseTotal += item.Material_Purchase__c || 0;
                        this.hardshipAllowanceTotal += item.Hardship_Allowance__c || 0;
                        this.otherExpensesTotal += item.Other_Expenses__c || 0;
                        this.totalExpense += item.Total_Expense__c || 0;
                    }
                })
                // console.log('exisitingData : ' + JSON.stringify(exisitingData));

                let newData = []

                calculateColumnsVisibility({claimId : this.recordId})
                .then((visibilityData) => {
                    this.disabledColumnsDetails = visibilityData
                    // console.log('this.disabledColumnsDetails : ' + JSON.stringify(this.disabledColumnsDetails));

                    for (let i = 0; i < result.length; i++) {
                        let displayLimit = {
                            "Lodging__c" : false,
                            "Food__c" : false,
                            "Limit_Lodging__c" : "",
                            "Limit_Food__c" : ""
                        }
                        result[i].displayEditIcon = displayEditButtonObj;
                        result[i].manageEdit = obj;
                        result[i].attachmentUrl = this.label.AttachmentUrl1 + result[i].Id + this.label.AttachmentUrl2;
                        result[i].recordUrl = '/' + result[i].Id;
                        if(this.disabledColumnsDetails.expenseList[i].hasOwnProperty('Travels__r')){
                            result[i].No_of_Customer_Visited = this.disabledColumnsDetails.expenseList[i].Travels__r.length;
                        }
                        result[i].districtClass = this.disabledColumnsDetails.districtClassMap[result[i].Id];
                        result[i].columnsDisabled = columnsDisabled;
                        result[i].displayLimit = displayLimit;
                        result[i].displayEndKmError = displayEndKmError;
                        result[i].showHyperlink = showHyperlink;
                        if(this.disabledColumnsDetails.userLoggedInBeforeApproval){
                            //result[i].columnsDisabled.Edit = false
                            result[i].columnsDisabled.Travelling_Bus_Train__c = false
                            result[i].columnsDisabled.VehicleType__c = false
                            result[i].columnsDisabled.Start_Km__c = false
                            result[i].columnsDisabled.End_Km__c = false
                            result[i].columnsDisabled.Fuel_Fare__c = false
                            result[i].columnsDisabled.Lodging__c = false
                            result[i].columnsDisabled.Food__c = false
                            result[i].columnsDisabled.Local_Conveyance__c = false
                            result[i].columnsDisabled.Material_Purchase__c = false
                            result[i].columnsDisabled.Hardship_Allowance__c = false
                            result[i].columnsDisabled.Other_Expenses__c = false
                            result[i].columnsDisabled.Description__c = false
                        }
                        else if(this.disabledColumnsDetails.userLoggedInSubmittedStage){
                            result[i].columnsDisabled.Travelling_Bus_Train__c = true
                            result[i].columnsDisabled.VehicleType__c = true
                            result[i].columnsDisabled.Start_Km__c = true
                            result[i].columnsDisabled.End_Km__c = true
                            result[i].columnsDisabled.Fuel_Fare__c = true
                            result[i].columnsDisabled.Lodging__c = true
                            result[i].columnsDisabled.Food__c = true
                            result[i].columnsDisabled.Local_Conveyance__c = true
                            result[i].columnsDisabled.Material_Purchase__c = true
                            result[i].columnsDisabled.Hardship_Allowance__c = true
                            result[i].columnsDisabled.Other_Expenses__c = true
                            result[i].columnsDisabled.Description__c = true
                        }
                        else if(this.disabledColumnsDetails.approver1LoggedIn){
                            result[i].columnsDisabled.Approver_1__c = false;
                            result[i].columnsDisabled.Approver_Remarks__c = false;
                        }
                        else if(this.disabledColumnsDetails.approver2LoggedIn){
                            result[i].columnsDisabled.Approver_2__c = false;
                            result[i].columnsDisabled.Approver_Remarks__c = false;
                        }
                        else if(this.disabledColumnsDetails.approver3LoggedIn){
                            result[i].columnsDisabled.Approver_3__c = false;
                            result[i].columnsDisabled.Approver_Remarks__c = false;
                        }
                        else if(this.disabledColumnsDetails.approver4LoggedIn){
                            result[i].columnsDisabled.Approver_4__c = false;
                            result[i].columnsDisabled.Approver_Remarks__c = false;
                        }

                        if(this.disabledColumnsDetails.hideHyperlinkInDate){
                            result[i].showHyperlink.showHyperlinkInDate = false;
                        }

                        if(result[i].districtClass !== "" && result[i].districtClass === "A"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetails.expenseLimitMap.A_Hotel;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetails.expenseLimitMap.A_Allowance;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetails.expenseLimitMap.A_Hotel)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetails.expenseLimitMap.A_Allowance)){
                                result[i].displayLimit.Food__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "B"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetails.expenseLimitMap.B_Hotel;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetails.expenseLimitMap.B_Allowance;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetails.expenseLimitMap.B_Hotel)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetails.expenseLimitMap.B_Allowance)){
                                result[i].displayLimit.Food__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "C"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetails.expenseLimitMap.C_Hotel;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetails.expenseLimitMap.C_Allowance;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetails.expenseLimitMap.C_Hotel)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetails.expenseLimitMap.C_Allowance)){
                                result[i].displayLimit.Food__c = true;
                            }
                        }
                        if(this.disabledColumnsDetails.expenseList[i].hasOwnProperty('Travels__r') && this.disabledColumnsDetails.countryMap[result[i].Id] === 'India'){
                            newData.push(result[i])
                            const index = allData.findIndex(element => element.Id === result[i].Id);
                            exisitingData.push(allData[index]);
                        }
                        // console.log('result[i].displayLimit : ' + JSON.stringify(result[i].displayLimit));
                    }

                    this.isLoading = false;
                    oldData = JSON.parse(JSON.stringify(newData));
                    oldDataForReset = JSON.parse(JSON.stringify(newData));
                    this.lstRecords = newData;
                    if(this.lstRecords.length > 0){
                        this.haveLstRecords = true
                    }
                    // console.log('result : ' + JSON.stringify(newData));
                })
                .catch((visibilityError) => {
                    console.log('calculateColumnsVisibility Error : ' + visibilityError);
                })
            }
            else if(data.isSuccess === false){
                console.log('getRecords Error : ' + JSON.stringify(data.errorMsg));
            }
        } else if (error) {
            console.log('getRecords error=====> ' + error);
        }
    }
    /* ############## ######################## ############ */

    @wire(getExpenseList, {claimId : '$recordId'}) 
    getRecordInt({data, error}){
        if(data){
            if(data.isSuccess === true){
                this.allResponseInt = data.resultList; //Store all the response for refresh data
                
                hasValueChangeInt = false;
                lstDraftValuesInt = [];
                this.displayFooterInt = false;
                let result = JSON.parse(JSON.stringify(this.allResponseInt));
                // exisitingDataInt = JSON.parse(JSON.stringify(this.allResponseInt));

                this.allResponseInt.forEach((item) => {
                    if(item.CurrencyIsoCode === 'USD'){
                        allDataInt.push(item)
                        this.hotelInt += item.Lodging__c || 0;
                        this.foodInt +=  item.Food__c || 0;
                        this.opeInt +=  item.Other_Expenses__c || 0;
                        this.totalExpenseInt +=  item.Total_Expense_International__c || 0;
                    }
                })
                // console.log('exisitingDataInt : ' + JSON.stringify(exisitingDataInt));

                let newDataInt = []

                calculateColumnsVisibilityInt({claimId : this.recordId})
                .then((visibilityDataInt) => {
                    this.disabledColumnsDetailsInt = visibilityDataInt
                    // console.log('this.disabledColumnsDetailsInt : ' + JSON.stringify(this.disabledColumnsDetailsInt));

                    for (let i = 0; i < result.length; i++) {
                        let displayLimitInt = {
                            "Lodging__c" : false,
                            "Food__c" : false,
                            "Other_Expenses__c" : false,
                            "Limit_Lodging__c" : "",
                            "Limit_Food__c" : "",
                            "Limit_Other_Expenses__c" : ""
                        }
                        result[i].displayEditIcon = displayEditButtonObjInt;
                        result[i].manageEdit = objInt;
                        result[i].attachmentUrl = this.label.AttachmentUrl1 + result[i].Id + this.label.AttachmentUrl2;
                        result[i].recordUrl = '/' + result[i].Id;
                        if(this.disabledColumnsDetailsInt.expenseList[i].hasOwnProperty('Travels__r')){
                            result[i].No_of_Customer_Visited = this.disabledColumnsDetailsInt.expenseList[i].Travels__r.length;
                        }
                        result[i].districtClass = this.disabledColumnsDetailsInt.districtClassMap[result[i].Id];
                        result[i].columnsDisabled = columnsDisabledInt;
                        result[i].displayLimit = displayLimitInt;
                        result[i].showHyperlink = showHyperlink;
                        if(this.disabledColumnsDetailsInt.userLoggedInBeforeApproval){
                            result[i].columnsDisabled.Lodging__c = false
                            result[i].columnsDisabled.Food__c = false
                            result[i].columnsDisabled.Other_Expenses__c = false
                            result[i].columnsDisabled.Description__c = false
                        }
                        else if(this.disabledColumnsDetailsInt.userLoggedInSubmittedStage){
                            result[i].columnsDisabled.Lodging__c = true
                            result[i].columnsDisabled.Food__c = true
                            result[i].columnsDisabled.Other_Expenses__c = true
                            result[i].columnsDisabled.Description__c = true
                        }
                        else if(this.disabledColumnsDetailsInt.approver1LoggedIn){
                            result[i].columnsDisabled.Approver_1__c = false;
                            result[i].columnsDisabled.Approver_Remarks__c = false;
                        }
                        else if(this.disabledColumnsDetailsInt.approver2LoggedIn){
                            result[i].columnsDisabled.Approver_2__c = false;
                            result[i].columnsDisabled.Approver_Remarks__c = false;
                        }
                        else if(this.disabledColumnsDetailsInt.approver3LoggedIn){
                            result[i].columnsDisabled.Approver_3__c = false;
                            result[i].columnsDisabled.Approver_Remarks__c = false;
                        }
                        else if(this.disabledColumnsDetailsInt.approver4LoggedIn){
                            result[i].columnsDisabled.Approver_4__c = false;
                            result[i].columnsDisabled.Approver_Remarks__c = false;
                        }

                        if(this.disabledColumnsDetailsInt.hideHyperlinkInDate){
                            result[i].showHyperlink.showHyperlinkInDate = false;
                        }

                        if(result[i].districtClass !== "" && result[i].districtClass === "AFRICA"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.AFRICA_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.AFRICA_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.AFRICA_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.AFRICA_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.AFRICA_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.AFRICA_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "ANDEAN"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.ANDEAN_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.ANDEAN_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.ANDEAN_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.ANDEAN_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.ANDEAN_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.ANDEAN_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "CARIBBEAN"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.CARIBBEAN_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.CARIBBEAN_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.CARIBBEAN_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.CARIBBEAN_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.CARIBBEAN_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.CARIBBEAN_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "CENTRAL AMERICA"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.CENTRAL_AMERICA_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.CENTRAL_AMERICA_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.CENTRAL_AMERICA_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.CENTRAL_AMERICA_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.CENTRAL_AMERICA_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.CENTRAL_AMERICA_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "CIS"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.CIS_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.CIS_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.CIS_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.CIS_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.CIS_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.CIS_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "EUROPE"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.EUROPE_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.EUROPE_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.EUROPE_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.EUROPE_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.EUROPE_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.EUROPE_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "MIDDLE EAST"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.MIDDLE_EAST_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.MIDDLE_EAST_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.MIDDLE_EAST_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.MIDDLE_EAST_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.MIDDLE_EAST_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.MIDDLE_EAST_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "NORTH AMERICA"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.NORTH_AMERICA_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.NORTH_AMERICA_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.NORTH_AMERICA_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.NORTH_AMERICA_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.NORTH_AMERICA_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.NORTH_AMERICA_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "OCEANIA"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.OCEANIA_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.OCEANIA_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.OCEANIA_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.OCEANIA_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.OCEANIA_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.OCEANIA_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "REST OF SOUTH AMERICA"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.REST_OF_SOUTH_AMERICA_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.REST_OF_SOUTH_AMERICA_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.REST_OF_SOUTH_AMERICA_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.REST_OF_SOUTH_AMERICA_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.REST_OF_SOUTH_AMERICA_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.REST_OF_SOUTH_AMERICA_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "ROW"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.ROW_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.ROW_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.ROW_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.ROW_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.ROW_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.ROW_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "SAARC"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.SAARC_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.SAARC_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.SAARC_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.SAARC_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.SAARC_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.SAARC_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }
                        else if(result[i].districtClass !== "" && result[i].districtClass === "SOUTH EAST ASIA"){
                            result[i].displayLimit.Limit_Lodging__c = this.disabledColumnsDetailsInt.expenseLimitMap.SOUTH_EAST_ASIA_Hotel__c;
                            result[i].displayLimit.Limit_Food__c = this.disabledColumnsDetailsInt.expenseLimitMap.SOUTH_EAST_ASIA_Food__c;
                            result[i].displayLimit.Limit_Other_Expenses__c = this.disabledColumnsDetailsInt.expenseLimitMap.SOUTH_EAST_ASIA_OPE__c;
                            if(result[i].Lodging__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.SOUTH_EAST_ASIA_Hotel__c)){
                                result[i].displayLimit.Lodging__c = true;
                            }
                            if(result[i].Food__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.SOUTH_EAST_ASIA_Food__c)){
                                result[i].displayLimit.Food__c = true;
                            }
                            if(result[i].Other_Expenses__c > Number(this.disabledColumnsDetailsInt.expenseLimitMap.SOUTH_EAST_ASIA_OPE__c)){
                                result[i].displayLimit.Other_Expenses__c = true;
                            }
                        }

                        if(this.disabledColumnsDetailsInt.expenseList[i].hasOwnProperty('Travels__r') && this.disabledColumnsDetailsInt.countryMap[result[i].Id] !== 'India'){
                            newDataInt.push(result[i])
                            const index = allDataInt.findIndex(element => element.Id === result[i].Id);
                            exisitingDataInt.push(allDataInt[index]);
                        }
                        // console.log('result[i].displayLimit : ' + JSON.stringify(result[i].displayLimit));
                    }

                    this.isLoading = false;

                    oldDataInt = JSON.parse(JSON.stringify(newDataInt));
                    oldDataForResetInt = JSON.parse(JSON.stringify(newDataInt));
                    this.lstRecordsInt = newDataInt;
                    if(this.lstRecordsInt.length > 0){
                        this.haveLstRecordsInt = true
                        
                    }
                    // console.log('resultInt : ' + JSON.stringify(newDataInt));
                })
                .catch((visibilityError) => {
                    console.log('calculateColumnsVisibility Error : ' + visibilityError);
                })
            }
            else if(data.isSuccess === false){
                console.log('getRecords Error : ' + JSON.stringify(data.errorMsg));
            }
        } else if (error) {
            console.log('getRecords error=====> ' + error);
        }
    }

    @wire(expenseLimitDetails, {claimId : '$recordId'})
    expenseLimit({data, error}) {
        if(data){
            this.lstExpenseLimit = data;
            //console.log('this.lstExpenseLimit : ' + JSON.stringify(this.lstExpenseLimit));
        }
        else if(error){
            console.log('expenseLimitDetails error=====> ' + error); 
        }
    }

    @wire(expenseLimitDetailsInt, {claimId : '$recordId'})
    expenseLimitInt({data, error}) {
        if(data){
            this.lstExpenseLimitInt = data;
            // console.log('this.lstExpenseLimit : ' + JSON.stringify(this.lstExpenseLimit));
        }
        else if(error){
            console.log('expenseLimitDetails error=====> ' + error); 
        }
    }

    get titleOptions(){
        let labelValues = this.label.ExpenseAttachmentTitles.split(";");
        let pickListOptions = []
        for(let i = 0; i < labelValues.length; i++){
            let optonObj = {}
            optonObj.label = labelValues[i]
            optonObj.value = labelValues[i]
            pickListOptions.push(optonObj)
        }
        return pickListOptions
    }


    /* ############## Handle Input Change Event  ############ */
    handleInputChange(event) {
        //console.log('Called');
        this.helperMethod(event, 'handleInputChange');
    }

    handleInputChangeInt(event) {
        //console.log('Called');
        this.helperMethodInt(event, 'handleInputChangeInt');
    }

    /* ###############  It is the helper method of every event ############### */
    helperMethod(event, eventName) {
        let colname = event.target.dataset.colname;
        let rowNo = Number(event.target.dataset.rowindx);
        let currentRow = JSON.parse(JSON.stringify(this.lstRecords[rowNo]));
        let currentValue = '';
        if(event.target.dataset.type === 'checkbox'){
            currentValue = event.target.checked;
        }
        else{
            currentValue = event.target.value;
        }
        let self = this;
        let sTime = 500;


        // if (eventName === 'handleMouseover') {
        //     currentRow.displayEditIcon[colname] = '';
        // } 
        if (eventName === 'handleInputChange') {
            let oldValue = currentRow[colname];
            /* if value get change, changing the td background color */
            if (oldValue !== currentValue) {
                currentRow.manageEdit['c_' + colname] = 'c__tdBackgroundColor';
                hasValueChange = true;
                if(colname === 'VehicleType__c'){
                    this.displayFooter = hasValueChange;
                    this.helperFocusOut(event);
                }
            }
            currentRow[colname] = currentValue;
            // console.log('oldValue : ' + oldValue);
            // console.log('currentValue : ' + currentValue);
            // console.log('---------------------------------');
        }
        /* displaying the pencil icon */
        /*else if (eventName === 'handleMouseOut') {
            currentRow.displayEditIcon[colname] = 'c__iconHidden';
        }*/
        else if (eventName === 'handleBlur') {
            currentRow.manageEdit[colname] = false;
            this.displayFooter = hasValueChange;
        } 
        else if (eventName === 'handleFocusout') {
            sTime = 1;
            setTimeout(function () {
                currentRow.manageEdit[colname] = false;
                self.lstRecords[rowNo] = JSON.parse(JSON.stringify(currentRow));
                self.displayFooter = hasValueChange;
                //console.log('self.lstRecords[rowNo] : ' + JSON.stringify(self.lstRecords[rowNo]));
                //console.log(JSON.stringify(self.lstRecords[rowNo][colname]));
                if(colname === "Lodging__c"){
                    if(Number(self.lstRecords[rowNo][colname]) > Number(self.lstRecords[rowNo].displayLimit.Limit_Lodging__c)){
                        self.lstRecords[rowNo].displayLimit[colname] = true
                    }
                    else{
                        self.lstRecords[rowNo].displayLimit[colname] = false
                    }
                }
                else if(colname === "Food__c"){
                    if(Number(self.lstRecords[rowNo][colname]) > Number(self.lstRecords[rowNo].displayLimit["Limit_Food__c"])){
                        self.lstRecords[rowNo].displayLimit[colname] = true
                    }
                    else{
                        self.lstRecords[rowNo].displayLimit[colname] = false
                    }
                }
                else if(colname === "Start_Km__c"){
                    if(Number(self.lstRecords[rowNo]["End_Km__c"]) < Number(self.lstRecords[rowNo][colname])){
                        self.lstRecords[rowNo]["displayEndKmError"].showErrorInStartKm = true
                        self.disableSaveAction = true
                    }
                    else{
                        self.lstRecords[rowNo]["displayEndKmError"].showErrorInStartKm = false
                        self.lstRecords[rowNo]["displayEndKmError"].showErrorInEndKm = false
                        self.disableSaveAction = false
                    }
                }
                else if(colname === "End_Km__c"){
                    if(Number(self.lstRecords[rowNo][colname]) < Number(self.lstRecords[rowNo]["Start_Km__c"])){
                        self.lstRecords[rowNo]["displayEndKmError"].showErrorInEndKm = true
                        self.disableSaveAction = true
                    }
                    else{
                        self.lstRecords[rowNo]["displayEndKmError"].showErrorInEndKm = false
                        self.lstRecords[rowNo]["displayEndKmError"].showErrorInStartKm = false
                        self.disableSaveAction = false
                    }
                }
            }, sTime);
        }
        /* if event is handleEdit, do focus on input field */
        else if (eventName === 'handleEdit') {
            currentRow.manageEdit[colname] = true;

            setTimeout(function () {
                //console.log('colname : ' + colname);
                if(self.template.querySelector('.cls' + colname)){
                    self.template.querySelector('.cls' + colname).focus();
                }
                
            }, 100);
        }
        this.lstRecords[rowNo] = JSON.parse(JSON.stringify(currentRow));
        //console.log('this.lstRecords[rowNo] : ' + JSON.stringify(this.lstRecords[rowNo]));
    }

    helperMethodInt(event, eventName) {
        let colname = event.target.dataset.colname;
        let rowNo = Number(event.target.dataset.rowindx);
        let currentRow = JSON.parse(JSON.stringify(this.lstRecordsInt[rowNo]));
        let currentValue = '';
        if(event.target.dataset.type === 'checkbox'){
            currentValue = event.target.checked;
        }
        else{
            currentValue = event.target.value;
        }
        let self = this;
        let sTime = 500;


        if (eventName === 'handleMouseoverInt') {
            currentRow.displayEditIcon[colname] = '';
        } 
        else if (eventName === 'handleInputChangeInt') {
            let oldValue = currentRow[colname];
            /* if value get change, changing the td background color */
            if (oldValue !== currentValue) {
                currentRow.manageEdit['c_' + colname] = 'c__tdBackgroundColor';
                hasValueChangeInt = true;
                // if(colname === 'VehicleType__c'){
                //     this.displayFooterInt = hasValueChange;
                //     this.helperFocusOut(event);
                // }
            }
            currentRow[colname] = currentValue;
            // console.log('oldValue : ' + oldValue);
            // console.log('currentValue : ' + currentValue);
            // console.log('---------------------------------');
        }
        /* displaying the pencil icon */
        else if (eventName === 'handleMouseOutInt') {
            currentRow.displayEditIcon[colname] = 'c__iconHidden';
        } 
        else if (eventName === 'handleBlurInt') {
            currentRow.manageEdit[colname] = false;
            this.displayFooterInt = hasValueChangeInt;
        } 
        else if (eventName === 'handleFocusoutInt') {
            sTime = 1;
            setTimeout(function () {
                currentRow.manageEdit[colname] = false;
                self.lstRecordsInt[rowNo] = JSON.parse(JSON.stringify(currentRow));
                self.displayFooterInt = hasValueChangeInt;
                //console.log('self.lstRecords[rowNo] : ' + JSON.stringify(self.lstRecords[rowNo]));
                //console.log(JSON.stringify(self.lstRecords[rowNo][colname]));
                if(colname === "Lodging__c"){
                    if(Number(self.lstRecordsInt[rowNo][colname]) > Number(self.lstRecordsInt[rowNo].displayLimit["Limit_Lodging__c"])){
                        self.lstRecordsInt[rowNo].displayLimit[colname] = true
                    }
                    else{
                        self.lstRecordsInt[rowNo].displayLimit[colname] = false
                    }
                }
                else if(colname === "Food__c"){
                    if(Number(self.lstRecordsInt[rowNo][colname]) > Number(self.lstRecordsInt[rowNo].displayLimit["Limit_Food__c"])){
                        self.lstRecordsInt[rowNo].displayLimit[colname] = true
                    }
                    else{
                        self.lstRecordsInt[rowNo].displayLimit[colname] = false
                    }
                }
                else if(colname === "Other_Expenses__c"){
                    if(Number(self.lstRecordsInt[rowNo][colname]) > Number(self.lstRecordsInt[rowNo].displayLimit["Limit_Other_Expenses__c"])){
                        self.lstRecordsInt[rowNo].displayLimit[colname] = true
                    }
                    else{
                        self.lstRecordsInt[rowNo].displayLimit[colname] = false
                    }
                }
                // else if(colname === "End_Km__c"){
                //     if(Number(self.lstRecords[rowNo][colname]) < Number(self.lstRecords[rowNo]["Start_Km__c"])){
                //         self.lstRecords[rowNo]["displayEndKmError"].showErrorInEndKm = true
                //         self.disableSaveAction = true
                //     }
                //     else{
                //         self.lstRecords[rowNo]["displayEndKmError"].showErrorInEndKm = false
                //         self.disableSaveAction = false
                //     }
                // }
            }, sTime);
        }
        /* if event is handleEdit, do focus on input field */
        else if (eventName == 'handleEditInt') {
            currentRow.manageEdit[colname] = true;

            setTimeout(function () {
                self.template.querySelector('.cls' + colname).focus();
            }, 100);
        }
        this.lstRecordsInt[rowNo] = JSON.parse(JSON.stringify(currentRow));
        // console.log('this.lstRecordsInt[rowNo] : ' + JSON.stringify(this.lstRecordsInt[rowNo]));
    }

    /* ################# It is the focusout and blur helperMethod ################# */
    helperFocusOut(event) {
        let recId = event.target.dataset.recid;
        let colname = event.target.dataset.colname;
        let rowNo = Number(event.target.dataset.rowindx);
        let currentValue = '';
        if(event.target.dataset.type == 'checkbox'){
            currentValue = event.target.checked;
            // console.log('current value : ' + currentValue);
        }
        else{
            currentValue = event.target.value;
        }

        let oldRecord = JSON.parse(JSON.stringify(oldData[rowNo]));
        let exisitingRecord = JSON.parse(JSON.stringify(exisitingData[rowNo]));

        if (oldRecord[colname] != currentValue) {
            oldData[rowNo][colname] = currentValue
            if (exisitingRecord.Id == recId) {
                exisitingRecord[colname] = currentValue;
            }

            if (lstDraftValues.length == 0) {
                lstDraftValues.push(exisitingRecord);

            } 
            else {
                let hasRecMatch = false;

                for (let i = 0; i < lstDraftValues.length; i++) {
                    if (lstDraftValues[i].Id == recId) {
                        lstDraftValues[i][colname] = currentValue;
                        hasRecMatch = true;
                        break;
                    }
                }
                if (!hasRecMatch) {
                    lstDraftValues.push(exisitingRecord);
                }
            }
        }
        //console.log('lstDraftValues focusout : ' + JSON.stringify(lstDraftValues));
    }

    helperFocusOutInt(event) {
        let recId = event.target.dataset.recid;
        let colname = event.target.dataset.colname;
        let rowNo = Number(event.target.dataset.rowindx);
        let currentValue = '';
        if(event.target.dataset.type == 'checkbox'){
            currentValue = event.target.checked;
            // console.log('current value : ' + currentValue);
        }
        else{
            currentValue = event.target.value;
        }

        let oldRecord = JSON.parse(JSON.stringify(oldDataInt[rowNo]));
        let exisitingRecord = JSON.parse(JSON.stringify(exisitingDataInt[rowNo]));

        if (oldRecord[colname] !== currentValue) {
            oldDataInt[rowNo][colname] = currentValue
            if (exisitingRecord.Id === recId) {
                exisitingRecord[colname] = currentValue;
            }

            if (lstDraftValuesInt.length === 0) {
                lstDraftValuesInt.push(exisitingRecord);

            } 
            else {
                let hasRecMatch = false;

                for (let i = 0; i < lstDraftValuesInt.length; i++) {
                    if (lstDraftValuesInt[i].Id == recId) {
                        lstDraftValuesInt[i][colname] = currentValue;
                        hasRecMatch = true;
                        break;
                    }
                }
                if (!hasRecMatch) {
                    lstDraftValuesInt.push(exisitingRecord);
                }
            }
        }
        //console.log('lstDraftValues focusout : ' + JSON.stringify(lstDraftValues));
    }
    /* ################################## */

    /* ############ When User MouseOver On Td, Pencil Icon Will Display ############ */
    handleMouseover(event) {
        //this.helperMethod(event, 'handleMouseover');
    }

    handleMouseoverInt(event) {
        this.helperMethodInt(event, 'handleMouseoverInt');
    }
    /* ############################### */

    /* ############ When User MouseOut From Td, Pencil Icon Will Hide ############ */
    handleMouseOut(event) {
        //this.helperMethod(event, 'handleMouseOut');
    }

    handleMouseOutInt(event) {
        this.helperMethodInt(event, 'handleMouseOutInt');
    }
    /* ############################### */

    /* ############ When User Click On Pencil Icon, It will Display Input Box And Will Do Focus On Input ############### */
    handleEdit(event) {
        this.helperMethod(event, 'handleEdit');
    }

    handleEditInt(event) {
        this.helperMethodInt(event, 'handleEditInt');
    }
    /* ############################### */

    /* ############ When User Click Out From Input ,It will Hide Input And Display View Mode ############### */
    handleBlur(event) {
        this.helperMethod(event, 'handleBlur');
        this.helperFocusOut(event);
    }

    handleBlurInt(event) {
        this.helperMethodInt(event, 'handleBlurInt');
        this.helperFocusOutInt(event);
    }
    /* ############################### */

    /* ############ When User Click Out From Picklist ,It will Hide Picklist And Display View Mode  ############### */
    handleFocusout(event) {
        this.helperMethod(event, 'handleFocusout');
        this.helperFocusOut(event);
    }

    handleFocusoutInt(event) {
        this.helperMethodInt(event, 'handleFocusoutInt');
        this.helperFocusOutInt(event);
    }
    /* ############################### */

    /* ################ It Will Cancle All The Changes ################# */
    handleCancel() {
        this.lstRecords = JSON.parse(JSON.stringify(oldDataForReset));
        //console.log('this.lstRecords : ' + JSON.stringify(this.lstRecords));
        lstDraftValues = [];
        this.displayFooter = false;
        hasValueChange = false;
    }

    handleCancelInt() {
        this.lstRecordsInt = JSON.parse(JSON.stringify(oldDataForResetInt));
        //console.log('this.lstRecords : ' + JSON.stringify(this.lstRecords));
        lstDraftValuesInt = [];
        this.displayFooterInt = false;
        hasValueChangeInt = false;
    }
    /* ############################### */

    /* ################ It Will Save Only Draft Values ################# */
    handleSave() {
        // console.log('lstDraftValues : ' + JSON.stringify(lstDraftValues));
        this.isLoading = true;
        let sMessage = '';
        updateExpensesList({
            expensesList: lstDraftValues
        }).then((result) => {
            if(result.isSuccess === true){
                sMessage = 'Record(s) have been updated successfuly';
                this.showToastNotification('Success!', sMessage, 'success');
                // refreshApex(this.allResponse); //getting newly updated data
                // refreshApex(this.lstRecords);
                refreshApex(this.getRecords);
                this.isLoading = false;
                location.reload();
                // this.lstRecords = JSON.parse(JSON.stringify(exisitingData));
                // console.log('this.allResponse after save : ' + JSON.stringify(this.allResponse));
                // console.log('this.lstRecords after save : ' + JSON.stringify(this.lstRecords));
                lstDraftValues = [];
                this.displayFooter = false;
                hasValueChange = false;
            }
            else if(result.isSuccess === false){
                sMessage = result.errorMsg;
                this.showToastNotification('Error!', sMessage, 'error');
                setTimeout(() => {
                    this.isLoading = false;
                    location.reload();
                }, 2000);
            }
        }).catch(error => {
            this.isLoading = false;
            console.log('@Sfdcfamily error =======> ' + JSON.stringify(error));
            sMessage = error.body.message;
            this.showToastNotification('Error!', sMessage, 'error');
        });
    }

    handleSaveInt() {
        // console.log('lstDraftValuesInt : ' + JSON.stringify(lstDraftValuesInt));
        this.isLoading = true;
        let sMessage = '';
        updateExpensesList({
            expensesList: lstDraftValuesInt
        }).then((result) => {
            if(result.isSuccess === true){
                sMessage = 'Record(s) have been updated successfuly';
                this.showToastNotification('Success!', sMessage, 'success');
                // refreshApex(this.allResponse); //getting newly updated data
                // refreshApex(this.lstRecords);
                refreshApex(this.getRecords);
                this.isLoading = false;
                location.reload();
                // this.lstRecords = JSON.parse(JSON.stringify(exisitingData));
                // console.log('this.allResponse after save : ' + JSON.stringify(this.allResponse));
                // console.log('this.lstRecords after save : ' + JSON.stringify(this.lstRecords));
                lstDraftValuesInt = [];
                this.displayFooterInt = false;
                hasValueChangeInt = false;
            }
            else if(result.isSuccess === false){
                sMessage = result.errorMsg;
                this.showToastNotification('Error!', sMessage, 'error');
                setTimeout(() => {
                    this.isLoading = false;
                    location.reload();
                }, 2000);
            }
            
        }).catch(error => {
            this.isLoading = false;
            console.log('@Sfdcfamily error =======> ' + JSON.stringify(error));
            sMessage = error.body.message;
            this.showToastNotification('Error!', sMessage, 'error');
        });
    }
    /* ############################################ */

    showFileUpload = false;
    showFileView = false;
    showIframe = false;
    isFileViewLoading = false;
    showFilesList = false;
    currentRowId = '';
    fileTitle = '';
    fileData
    @track attachments
    iFrameUrl = ''
    expenseDate = ''
    // addedFiles = []
    // showAddedFiles = false

    get acceptedFormats() { 
        return ['.png, .pdf, .jpg, .jpeg'];
    }

    openFileUpload(event){
        this.showFileUpload = true;
        this.currentRowId = event.target.dataset.recid;
        this.expenseDate = event.target.dataset.date;
    }

    hideFileUpload(){
        this.showFileUpload = false;
        this.fileData = null;
        this.fileTitle = '';
        this.currentRowId = '';
        this.expenseDate = '';
        // this.addedFiles = []
        // this.showAddedFiles = false
    }

    hideFileView(){
        this.showFileView = false;
        this.expenseDate = '';
    }

    handleNameChange(event){
        this.fileTitle = event.target.value;
    }

    handlefileUpload(event) {
        const file = event.target.files[0]
        const fileFormat = file.name.split('.').pop().toLowerCase();
        var reader = new FileReader()
        if(fileFormat === 'pdf'){
            reader.onload = () => {
                var base64 = reader.result.split(',')[1]
                this.fileData = {
                    'filename': file.name,
                    'base64': base64,
                    'expenseId': this.currentRowId
                }
            }
        }
        else if(fileFormat === 'jpeg' || fileFormat === 'jpg'){
            reader.onload = () => {
                const img = new Image();
                img.src = reader.result;
                img.onload = () => {
                    const canvas = document.createElement('canvas');
                    const ctx = canvas.getContext('2d');
                    canvas.width = img.width;
                    canvas.height = img.height;
                    ctx.drawImage(img, 0, 0, img.width, img.height);
                    canvas.toBlob((blob) => {
                        const compressedFile = new File([blob], file.name, { type: 'image/jpeg', lastModified: Date.now() });
                        const readerCompressed = new FileReader();
                        readerCompressed.onload = () => {
                            const base64Compressed = readerCompressed.result.split(',')[1];
                            this.fileData = {
                                'filename': file.name,
                                'base64': base64Compressed,
                                'expenseId': this.currentRowId
                            };
                        };
                        readerCompressed.readAsDataURL(compressedFile);
                    }, 'image/jpeg', 0.5); // Adjust quality (0.7 is 70% quality)
                };
            };
        }
        else if(fileFormat === 'png'){
            reader.onload = () => {
                const img = new Image();
                img.src = reader.result;
                img.onload = () => {
                    const canvas = document.createElement('canvas');
                    const ctx = canvas.getContext('2d');
                    canvas.width = img.width;
                    canvas.height = img.height;
                    ctx.drawImage(img, 0, 0, img.width, img.height);
                    canvas.toBlob((blob) => {
                        const compressedFile = new File([blob], file.name, { type: 'image/png', lastModified: Date.now() });
                        const readerCompressed = new FileReader();
                        readerCompressed.onload = () => {
                            const base64Compressed = readerCompressed.result.split(',')[1];
                            this.fileData = {
                                'filename': file.name,
                                'base64': base64Compressed,
                                'expenseId': this.currentRowId
                            };
                        };
                        readerCompressed.readAsDataURL(compressedFile);
                    }, 'image/png', 0.7); // Adjust quality (0.7 is 70% quality)
                };
            };
        }
        
        // reader.onload = () => {
        //     var base64 = reader.result.split(',')[1]
        //     this.fileData = {
        //         'filename': file.name,
        //         'base64': base64,
        //         'expenseId': this.currentRowId
        //     }
        // }
        reader.readAsDataURL(file)
    }

    handleFileSave(event){
        let sMessage = '';
        if(this.fileTitle == '' ){
            sMessage = 'Name value is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else if(!this.fileData){
            sMessage = 'File upload is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else{
            this.isFileLoading = true;
            let saveAction = event.target.dataset.saveaction;

            let fileTypeArray = this.fileData.filename.split('.')
            let fileType = fileTypeArray[fileTypeArray.length -1]

            this.fileData["fileTitle"] = this.fileTitle;
            this.fileData["pathOnClient"] = this.fileTitle + '.' + fileType;
        
            const {base64, fileTitle, pathOnClient, expenseId} = this.fileData
            uploadExpenseFile({base64, fileTitle, pathOnClient, expenseId}).then(result => {
                if(result.isSuccess == true){
                    // console.log('result : ' + JSON.stringify(result));
                    if(saveAction === 'save'){
                        this.showFileUpload = false;
                        this.fileData = null;
                        this.expenseDate = '';
                        // this.addedFiles = []
                        // this.showAddedFiles = false
                    }
                    if(saveAction === 'saveandnew'){
                        // this.addedFiles.push(result.result)
                        // this.showAddedFiles = true
                        this.fileData = null
                    }
        
                    // this.currentRowId = '';
        
                    this.fileTitle = '';
        
                    this.isFileLoading = false;
                    sMessage = 'Attachment have been uploaded successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                }
                else if(result.isSuccess == false){
                    sMessage = 'Attachment not uploaded';
                    this.showToastNotification('Error!', sMessage, 'error');
                }
            })
            .catch(error => {
                console.log('@Sfdcfamily error =======> ' + JSON.stringify(error));
                sMessage = error.body.message;
                this.showToastNotification('Error!', sMessage, 'error');
            })
        }
    }
    
    handleFileSaveAndNew(event){
        let sMessage = '';
        if(this.fileTitle == '' ){
            sMessage = 'Name value is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else if(!this.fileData){
            sMessage = 'File upload is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else{
            this.handleFileSave(event)
        }
    }

    openFileView(event){
        this.showFileView = true;
        this.isFileViewLoading = true;
        this.currentRowId = event.target.dataset.recid;
        this.expenseDate = event.target.dataset.date;
        // console.log('this.currentRowId : ' + this.currentRowId);

        this.fetchAttachments();
    }

    fetchAttachments(){
        getAttachments({expenseId : this.currentRowId})
        .then((data) => {
            if(data.length > 0){
                this.showFilesList = true;
                this.attachments = data
                let sNumber = 1;
                this.attachments.forEach(item => { item['no'] = sNumber; sNumber += 1;})
                // console.log(JSON.stringify(data));
                this.isFileViewLoading = false;
            }
            else{
                this.showFilesList = false;
                this.isFileViewLoading = false;
            }
        })
    }

    handleFileView(event){
        // console.log(event.target.dataset.docid)
        this[NavigationMixin.Navigate]({ 
            type:'standard__namedPage',
            attributes:{ 
                pageName:'filePreview'
            },
            state:{ 
                selectedRecordId: event.target.dataset.recid
            }
        })
    }

    handleFileDelete(event){
        let sMessage = '';
        this.isFileViewLoading = true;
        let contentDocumentId = event.target.dataset.recid;

        deleteAttachment({contentDocId : contentDocumentId})
        .then((data) => {
            if(data.isSuccess === true){
                this.fetchAttachments();
                setTimeout(() => {
                    this.isFileViewLoading = false;
                }, 1000);
                sMessage = 'Attachment deleted';
                this.showToastNotification('Success!', sMessage, 'success');
            }
            else{
                refreshApex(this.attachments)
                this.isFileViewLoading = false;
                sMessage = 'Attachment not deleted';
                this.showToastNotification('Error!', sMessage, 'error');
            }
        })
        .catch((error) => {
            this.isFileViewLoading = false;
            refreshApex(this.attachments)
            sMessage = 'Attachment not deleted';
            this.showToastNotification('Error!', sMessage, 'error');
        })
    }

    handleApprover1Checkbox(event){
        let selectAll = event.target.checked;
        if(selectAll === true){
            for (let i = 0; i < this.lstRecords.length; i++) {
                const index = lstDraftValues.findIndex(element => element.Id === this.lstRecords[i].Id)
                // console.log('Index : ' + index);
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecords[i].Id;
                    obj.Approver_1__c = true;
                    lstDraftValues.push(obj);
                    this.lstRecords[i].Approver_1__c = true
                    oldData[i].Approver_1__c = true
                }
                else{
                    this.lstRecords[i].Approver_1__c = true
                    oldData[i].Approver_1__c = true
                    lstDraftValues[index].Approver_1__c = true
                }
                
            }
        }
        else{
            for (let i = 0; i < this.lstRecords.length; i++) {
                const index = lstDraftValues.findIndex(element => element.Id === this.lstRecords[i].Id)
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecords[i].Id;
                    obj.Approver_1__c = false;
                    lstDraftValues.push(obj);
                    this.lstRecords[i].Approver_1__c = false
                    oldData[i].Approver_1__c = false
                }
                else{
                    this.lstRecords[i].Approver_1__c = false
                    oldData[i].Approver_1__c = false
                    lstDraftValues[index].Approver_1__c = false
                }
            }
        }
        this.displayFooter = true
        // console.log('lstDraftValues : ' + JSON.stringify(lstDraftValues));
    }

    handleApprover1CheckboxInt(event){
        let selectAll = event.target.checked;
        if(selectAll === true){
            for (let i = 0; i < this.lstRecordsInt.length; i++) {
                const index = lstDraftValuesInt.findIndex(element => element.Id === this.lstRecordsInt[i].Id)
                // console.log('Index : ' + index);
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecordsInt[i].Id;
                    obj.Approver_1__c = true;
                    lstDraftValuesInt.push(obj);
                    this.lstRecordsInt[i].Approver_1__c = true
                    oldDataInt[i].Approver_1__c = true
                }
                else{
                    this.lstRecordsInt[i].Approver_1__c = true
                    oldDataInt[i].Approver_1__c = true
                    lstDraftValuesInt[index].Approver_1__c = true
                }
                
            }
        }
        else{
            for (let i = 0; i < this.lstRecordsInt.length; i++) {
                const index = lstDraftValuesInt.findIndex(element => element.Id === this.lstRecordsInt[i].Id)
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecordsInt[i].Id;
                    obj.Approver_1__c = false;
                    lstDraftValuesInt.push(obj);
                    this.lstRecordsInt[i].Approver_1__c = false
                    oldDataInt[i].Approver_1__c = false
                }
                else{
                    this.lstRecordsInt[i].Approver_1__c = false
                    oldDataInt[i].Approver_1__c = false
                    lstDraftValuesInt[index].Approver_1__c = false
                }
            }
        }
        this.displayFooterInt = true
        // console.log('lstDraftValues : ' + JSON.stringify(lstDraftValues));
    }

    handleApprover2Checkbox(event){
        let selectAll = event.target.checked;
        if(selectAll === true){
            for (let i = 0; i < this.lstRecords.length; i++) {
                const index = lstDraftValues.findIndex(element => element.Id === this.lstRecords[i].Id)
                // console.log('Index : ' + index);
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecords[i].Id;
                    obj.Approver_2__c = true;
                    lstDraftValues.push(obj);
                    this.lstRecords[i].Approver_2__c = true
                    oldData[i].Approver_2__c = true
                }
                else{
                    this.lstRecords[i].Approver_2__c = true
                    oldData[i].Approver_2__c = true
                    lstDraftValues[index].Approver_2__c = true
                }
                
            }
        }
        else{
            for (let i = 0; i < this.lstRecords.length; i++) {
                const index = lstDraftValues.findIndex(element => element.Id === this.lstRecords[i].Id)
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecords[i].Id;
                    obj.Approver_2__c = false;
                    lstDraftValues.push(obj);
                    this.lstRecords[i].Approver_2__c = false
                    oldData[i].Approver_2__c = false
                }
                else{
                    this.lstRecords[i].Approver_2__c = false
                    oldData[i].Approver_2__c = false
                    lstDraftValues[index].Approver_2__c = false
                }
            }
        }
        this.displayFooter = true
        // console.log('lstDraftValues : ' + JSON.stringify(lstDraftValues));
    }

    handleApprover2CheckboxInt(event){
        let selectAll = event.target.checked;
        if(selectAll === true){
            for (let i = 0; i < this.lstRecordsInt.length; i++) {
                const index = lstDraftValuesInt.findIndex(element => element.Id === this.lstRecordsInt[i].Id)
                // console.log('Index : ' + index);
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecordsInt[i].Id;
                    obj.Approver_2__c = true;
                    lstDraftValuesInt.push(obj);
                    this.lstRecordsInt[i].Approver_2__c = true
                    oldDataInt[i].Approver_2__c = true
                }
                else{
                    this.lstRecordsInt[i].Approver_2__c = true
                    oldDataInt[i].Approver_2__c = true
                    lstDraftValuesInt[index].Approver_2__c = true
                }
                
            }
        }
        else{
            for (let i = 0; i < this.lstRecordsInt.length; i++) {
                const index = lstDraftValuesInt.findIndex(element => element.Id === this.lstRecordsInt[i].Id)
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecordsInt[i].Id;
                    obj.Approver_2__c = false;
                    lstDraftValuesInt.push(obj);
                    this.lstRecordsInt[i].Approver_2__c = false
                    oldDataInt[i].Approver_2__c = false
                }
                else{
                    this.lstRecordsInt[i].Approver_2__c = false
                    oldDataInt[i].Approver_2__c = false
                    lstDraftValuesInt[index].Approver_2__c = false
                }
            }
        }
        this.displayFooterInt = true
        // console.log('lstDraftValues : ' + JSON.stringify(lstDraftValues));
    }

    handleApprover3Checkbox(event){
        let selectAll = event.target.checked;
        if(selectAll === true){
            for (let i = 0; i < this.lstRecords.length; i++) {
                const index = lstDraftValues.findIndex(element => element.Id === this.lstRecords[i].Id)
                // console.log('Index : ' + index);
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecords[i].Id;
                    obj.Approver_3__c = true;
                    lstDraftValues.push(obj);
                    this.lstRecords[i].Approver_3__c = true
                    oldData[i].Approver_3__c = true
                }
                else{
                    this.lstRecords[i].Approver_3__c = true
                    oldData[i].Approver_3__c = true
                    lstDraftValues[index].Approver_3__c = true
                }
            }
        }
        else{
            for (let i = 0; i < this.lstRecords.length; i++) {
                const index = lstDraftValues.findIndex(element => element.Id === this.lstRecords[i].Id)
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecords[i].Id;
                    obj.Approver_3__c = false;
                    lstDraftValues.push(obj);
                    this.lstRecords[i].Approver_3__c = false
                    oldData[i].Approver_3__c = false
                }
                else{
                    this.lstRecords[i].Approver_3__c = false
                    oldData[i].Approver_3__c = false
                    lstDraftValues[index].Approver_3__c = false
                }
            }
        }
        this.displayFooter = true
        // console.log('lstDraftValues : ' + JSON.stringify(lstDraftValues));
    }

    handleApprover3CheckboxInt(event){
        let selectAll = event.target.checked;
        if(selectAll === true){
            for (let i = 0; i < this.lstRecordsInt.length; i++) {
                const index = lstDraftValuesInt.findIndex(element => element.Id === this.lstRecordsInt[i].Id)
                // console.log('Index : ' + index);
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecordsInt[i].Id;
                    obj.Approver_3__c = true;
                    lstDraftValuesInt.push(obj);
                    this.lstRecordsInt[i].Approver_3__c = true
                    oldDataInt[i].Approver_3__c = true
                }
                else{
                    this.lstRecordsInt[i].Approver_3__c = true
                    oldDataInt[i].Approver_3__c = true
                    lstDraftValuesInt[index].Approver_3__c = true
                }
            }
        }
        else{
            for (let i = 0; i < this.lstRecordsInt.length; i++) {
                const index = lstDraftValuesInt.findIndex(element => element.Id === this.lstRecordsInt[i].Id)
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecordsInt[i].Id;
                    obj.Approver_3__c = false;
                    lstDraftValuesInt.push(obj);
                    this.lstRecordsInt[i].Approver_3__c = false
                    oldDataInt[i].Approver_3__c = false
                }
                else{
                    this.lstRecordsInt[i].Approver_3__c = false
                    oldDataInt[i].Approver_3__c = false
                    lstDraftValuesInt[index].Approver_3__c = false
                }
            }
        }
        this.displayFooterInt = true
        // console.log('lstDraftValues : ' + JSON.stringify(lstDraftValues));
    }

    handleApprover4Checkbox(event){
        let selectAll = event.target.checked;
        if(selectAll === true){
            for (let i = 0; i < this.lstRecords.length; i++) {
                const index = lstDraftValues.findIndex(element => element.Id === this.lstRecords[i].Id)
                // console.log('Index : ' + index);
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecords[i].Id;
                    obj.Approver_4__c = true;
                    lstDraftValues.push(obj);
                    this.lstRecords[i].Approver_4__c = true
                    oldData[i].Approver_4__c = true
                }
                else{
                    this.lstRecords[i].Approver_4__c = true
                    oldData[i].Approver_4__c = true
                    lstDraftValues[index].Approver_4__c = true
                }
                
            }
        }
        else{
            for (let i = 0; i < this.lstRecords.length; i++) {
                const index = lstDraftValues.findIndex(element => element.Id === this.lstRecords[i].Id)
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecords[i].Id;
                    obj.Approver_4__c = false;
                    lstDraftValues.push(obj);
                    this.lstRecords[i].Approver_4__c = false
                    oldData[i].Approver_4__c = false
                }
                else{
                    this.lstRecords[i].Approver_4__c = false
                    oldData[i].Approver_4__c = false
                    lstDraftValues[index].Approver_4__c = false
                }
            }
        }
        this.displayFooter = true
        // console.log('lstDraftValues : ' + JSON.stringify(lstDraftValues));
    }

    handleApprover4CheckboxInt(event){
        let selectAll = event.target.checked;
        if(selectAll === true){
            for (let i = 0; i < this.lstRecordsInt.length; i++) {
                const index = lstDraftValuesInt.findIndex(element => element.Id === this.lstRecordsInt[i].Id)
                // console.log('Index : ' + index);
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecordsInt[i].Id;
                    obj.Approver_4__c = true;
                    lstDraftValuesInt.push(obj);
                    this.lstRecordsInt[i].Approver_4__c = true
                    oldDataInt[i].Approver_4__c = true
                }
                else{
                    this.lstRecordsInt[i].Approver_4__c = true
                    oldDataInt[i].Approver_4__c = true
                    lstDraftValuesInt[index].Approver_4__c = true
                }
                
            }
        }
        else{
            for (let i = 0; i < this.lstRecordsInt.length; i++) {
                const index = lstDraftValuesInt.findIndex(element => element.Id === this.lstRecordsInt[i].Id)
                if(index === -1){
                    let obj = {}
                    obj.Id = this.lstRecordsInt[i].Id;
                    obj.Approver_4__c = false;
                    lstDraftValuesInt.push(obj);
                    this.lstRecordsInt[i].Approver_4__c = false
                    oldDataInt[i].Approver_4__c = false
                }
                else{
                    this.lstRecordsInt[i].Approver_4__c = false
                    oldDataInt[i].Approver_4__c = false
                    lstDraftValuesInt[index].Approver_4__c = false
                }
            }
        }
        this.displayFooterInt = true
        // console.log('lstDraftValues : ' + JSON.stringify(lstDraftValues));
    }

    /* Fire Toast Notification */
    showToastNotification(sTitle, sMessage, sVariant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: sTitle,
                message: sMessage,
                variant: sVariant
            })
        );
    }
}
/* ################################# */