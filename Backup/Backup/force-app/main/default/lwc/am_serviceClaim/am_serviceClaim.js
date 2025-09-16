import { LightningElement, wire, api, track } from 'lwc';
import getUserDetails from '@salesforce/apex/AM_ServiceClaimController.getUserDetails';
import Id from "@salesforce/user/Id";
import getExpenseList from '@salesforce/apex/AM_ServiceClaimController.getExpenseList';
import expenseLimitDetails from '@salesforce/apex/AM_ServiceClaimController.expenseLimitDetails';
import getHODConditionlimits from '@salesforce/apex/AM_ServiceClaimController.getHODConditionlimits';
import updateExpensesList from '@salesforce/apex/AM_ServiceClaimController.updateExpensesList';
import SALES_USER from "@salesforce/schema/AM_Claim__c.Sales_User__c";
import approvalstatus from "@salesforce/schema/AM_Claim__c.Service_Approval_Status__c";
import hodRequired from "@salesforce/schema/AM_Claim__c.HOD_Approval_Required__c";
import TOTAL_CLAIM from "@salesforce/schema/AM_Claim__c.Total_Claim_Amount__c";
import { getRecord, getFieldValue, updateRecord } from "lightning/uiRecordApi";
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import checkApprovalStatus from '@salesforce/apex/AM_ServiceClaimController.checkApprovalStatus';
import updateHODRequiredInClaim from '@salesforce/apex/AM_ServiceClaimController.updateHODRequiredInClaim';
import getPicklistValues from '@salesforce/apex/AM_ServiceClaimController.getPicklistValues';
import formFactorPropertyName from '@salesforce/client/formFactor';
import uploadExpenseFile from '@salesforce/apex/AM_ServiceClaimController.uploadExpenseFile';
import ExpenseAttachmentTitles from '@salesforce/label/c.Expense_Attachment_Titles';
import getAttachments from '@salesforce/apex/ExpenseClaimCompController.getAttachments';
import deleteAttachment from '@salesforce/apex/ExpenseClaimCompController.deleteAttachment';
import { loadStyle } from 'lightning/platformResourceLoader';
import CustomStyles from '@salesforce/resourceUrl/CustomStyles';
import { NavigationMixin } from 'lightning/navigation'

export default class Am_serviceClaim extends NavigationMixin(LightningElement) {
    userInfo = {}
    hodRequired;
    @api recordId;
    data = []
    isLoading = false;
    userId = Id;
    submiterEditAccess = false;
    columns = []
    draft;
    isApprover = false;
    status;
    autoExpense;
    sitePurchaseExpense;
    privateBusExpense;
    fuelFareExpense;
    selectedRecords = []
    lstExpenseLimit;
    expenseLimitData = []
    expenseLimitColumns = [
        { label: 'Cities', fieldName: 'city' },
        { label: 'Hotel', fieldName: 'hotelAllowance', type: 'currency' },
        { label: 'Daily Allowance', fieldName: 'dailyAllowance', type: 'currency' }
    ];
    approvalStatus = []
    approverAccess = false;
    managerApproverAccess = false;
    hodApproverAccess = false;
    backOfficeApproverAccess = false;
    hrApproverAccess = false;
    financeApproverAccess = false;
    expenseEditAccess = false;
    totalClaim;
    picklistOptions = {};
    isDesktop = false;
    isMobile = false;

    connectedCallback() {
        loadStyle(this, CustomStyles);
        this.fetchPicklistValues();
        if (formFactorPropertyName == 'Large') {
            this.isDesktop = true;
        } else if (formFactorPropertyName == 'Small') {
            this.isMobile = true;
        }

    }

    fetchPicklistValues() {
        getPicklistValues({ objectName: 'AM_Expense__c', fieldNames: ['VehicleType__c', 'Warranty_Status__c', 'Conveyance__c'] })
            .then(data => {
                let picklistOptions = {};
                data.forEach(option => {
                    if (!picklistOptions[option.fieldName]) {
                        picklistOptions[option.fieldName] = [];
                    }
                    picklistOptions[option.fieldName].push({ label: option.label, value: option.value });
                });
                this.picklistOptions = picklistOptions;
            })
            .catch(error => {
                console.error(error);
            });
    }
    @wire(getRecord, { recordId: "$recordId", fields: [SALES_USER, approvalstatus, hodRequired, TOTAL_CLAIM] })
    claimRecord({ error, data }) {
        if (data) {
            const salesUser = getFieldValue(data, SALES_USER);
            this.status = getFieldValue(data, approvalstatus)
            console.log('this.status' + this.status);
            this.hodRequired = getFieldValue(data, hodRequired)
            this.totalClaim = getFieldValue(data, TOTAL_CLAIM);
            if (this.userId == salesUser &&
                (this.status == 'Open' || this.status == 'Rejected by Manager' || this.status == 'Rejected by HOD' ||
                    this.status == 'Rejected by Backoffice' || this.status == 'Rejected by HR' || this.status == 'Rejected by Finance')) {
                this.submiterEditAccess = true;
            }

            this.fetchColumns();
        }
    }
    @wire(checkApprovalStatus, { recordId: "$recordId" })
    approval({ error, data }) {
        if (data) {
            refreshApex(this.claimRecord);
            this.approvalStatus = data;
            console.log('this.status' + this.status)
            if (data.isApprover == true || data.isQueueMember) {
                if (this.status == 'Submitted') {
                    this.managerApproverAccess = true;
                } else if (this.status == 'Manager Approval' && this.hodRequired == true) {
                    this.hodApproverAccess = true;
                } else if (this.status == 'HOD Approval' || this.status == 'Manager Approval' && this.hodRequired == false) {
                    this.backOfficeApproverAccess = true;
                } if (this.status == 'Back Office Approval') {
                    this.hrApproverAccess = true;
                } if (this.status == 'HR Approval') {
                    this.financeApproverAccess = true;
                }
                this.approverAccess = true;
                this.isApprover = true;
            }
            this.fetchColumns();
        }
    }

    handleApproveAll() {
        if (!this.draft) {
            this.draft = [];
        }
        if (this.approvalStatus.isApprover == true && this.status == 'Submitted') {
            const updatedDraftValues = this.data.map(row => {
               
                console.log('Submitted Row Id:', row.Id);  
                let draft = this.draft.find(draft => draft.Id === row.Id) || { Id: row.Id };
                draft.managerApproval = true;
                return draft;
                
            });
            this.draft = updatedDraftValues;
            console.log('draft' + JSON.stringify(this.draft));

        } if (this.approvalStatus.isApprover == true && this.status == 'HOD Approval' || this.status == 'Manager Approval' && this.hodRequired == false) {
            const updatedDraftValues = this.data.map(row => {
                console.log('Before If Row Id:', row.Id);
                              let draft = this.draft.find(draft => draft.Id === row.Id) || { Id: row.Id };
                draft.backOfficeApproval = true;
                return draft;
            });
            this.draft = updatedDraftValues;
        } else if (this.approvalStatus.isQueueMember) {
            if (this.approvalStatus.roleName == 'HEAD_OF_DEPARTMENT_SERVICE' && this.status == 'Manager Approval') {
                const updatedDraftValues = this.data.map(row => {
                    let draft = this.draft.find(draft => draft.Id === row.Id) || { Id: row.Id };
                    draft.hodApproval = true;
                    return draft;
                });
                this.draft = updatedDraftValues;
            } else if (this.approvalStatus.roleName == 'Manager_HRD' && this.status == 'Back Office Approval') {
                const updatedDraftValues = this.data.map(row => {
                    let draft = this.draft.find(draft => draft.Id === row.Id) || { Id: row.Id };
                    draft.hrApproval = true;
                    return draft;
                });
                this.draft = updatedDraftValues;
            } else if (this.approvalStatus.roleName == 'Manager_Finance' && this.status == 'HR Approval') {
                const updatedDraftValues = this.data.map(row => {
                    let draft = this.draft.find(draft => draft.Id === row.Id) || { Id: row.Id };
                    draft.financeApproval = true;
                    return draft;
                });
                this.draft = updatedDraftValues;
            }
          
        }
        this.draft= this.draft.filter(item => item.Id !== 'total-row');
        console.log('Draft:', JSON.stringify(this.draft));
    }

    fetchColumns() {
        console.log('this.managerApproverAccess' + this.managerApproverAccess);
        if (this.approvalStatus.isApprover == true && this.status == 'HOD Approval' || this.status == 'Manager Approval'
        ) {
            this.expenseEditAccess = true;
        }

        this.columns = [
        //     {
        //     label: 'Date',
        //     fieldName: 'expenseUrl',
        //     type: 'url',
        //     typeAttributes: { label: { fieldName: 'expensedate' }, target: '_blank' }
        // },
        {
    label: 'Date',
    fieldName: 'expenseUrl',
    type: 'DATE_WITH_TOTAL',
    typeAttributes: {
        url: { fieldName: 'expenseUrl' },
        label: { fieldName: 'expensedate' },
        isTotalRow: { fieldName: 'isTotalRow' }
    }
}
,

        { label: 'Number of Calls Attended', fieldName: 'noOfCallsAttended', type: 'number' },
        { label: 'Complaint/Activity ID', fieldName: 'caseNumbers', type: 'text' },
        { label: 'Spent Amount', fieldName: 'spentAmount', type: 'text' },
        {
            label: 'Warranty Status', fieldName: 'warrantyStatus', type: 'PICKLIST', editable: this.submiterEditAccess,
            typeAttributes: {
                options: { fieldName: 'warrantyStatusOptions' },
                value: { fieldName: 'warrantyStatus' },
                placeholder: "Select Options",
                context: { fieldName: "Id" }
            }
        },
        { label: 'Service Type', fieldName: 'serviceType', type: 'text' },
        { label: 'Customer Names', fieldName: 'customerNames', type: 'text' },
        { label: 'District Class', fieldName: 'districtClass', type: 'text' },
        { label: 'Travelling (Bus/Train)', fieldName: 'travellingBusTrain', type: 'currency', editable: this.submiterEditAccess
         },
        {
            label: 'Private Bus', fieldName: 'privateBus', type: 'currency', editable: this.submiterEditAccess,
            cellAttributes: {
                class: { fieldName: 'privateBusOverLimit' }
            }
        },
        {
            label: 'Hotel', fieldName: 'hotel', type: 'currency', editable: this.submiterEditAccess,
            cellAttributes: {
                class: { fieldName: 'hotelOverLimit' }
            }
        },
        { label: 'GST', fieldName: 'gst', type: 'currency', editable: this.submiterEditAccess },
        {
            label: 'Food', fieldName: 'food', type: 'currency', editable: this.submiterEditAccess,
            cellAttributes: {
                class: { fieldName: 'foodOverLimit' }
            }
        },
        {
            label: 'Vehicle Type', fieldName: 'vehicleType', type: 'PICKLIST', editable: this.submiterEditAccess,
            typeAttributes: {
                options: { fieldName: 'vehicleTypeOptions' },
                value: { fieldName: 'vehicleType' },
                placeholder: "Select Options",
                context: { fieldName: "Id" }
            }
        },
        { label: 'Start Km', fieldName: 'startKm', type: 'number', editable: this.submiterEditAccess },
        { label: 'End Km', fieldName: 'endKm', type: 'number', editable: this.submiterEditAccess },
        { label: 'Distance', fieldName: 'distance', type: 'number' },
        {
            label: 'Fuel Fare', fieldName: 'fuelFare', type: 'currency',
            cellAttributes: {
                class: { fieldName: 'fuelFareOverLimit' }
            }
        },
        { label: 'Taxi Hire/Toll Fee', fieldName: 'taxiHireTollFee', type: 'currency', editable: this.submiterEditAccess },
        {
            label: 'Auto', fieldName: 'auto', type: 'currency', editable: this.submiterEditAccess,
            cellAttributes: {
                class: { fieldName: 'autoOverLimit' }
            }
        },
        { label: 'Hardship Allowance', fieldName: 'hardshipAllowance', type: 'currency', editable: this.submiterEditAccess },
        { label: 'Courier', fieldName: 'courier', type: 'currency', editable: this.submiterEditAccess },
        { label: 'Scan/Xerox', fieldName: 'scanXerox', type: 'currency', editable: this.submiterEditAccess },
        { label: 'Return Cost for FOC RDC', fieldName: 'returnCostforFOCRDC', type: 'currency', editable: this.submiterEditAccess },
        { label: 'Others', fieldName: 'Others', type: 'currency', editable: this.submiterEditAccess },
        {
            label: 'Site Purchase', fieldName: 'sitePurchase', type: 'currency', editable: this.submiterEditAccess,
            cellAttributes: {
                class: { fieldName: 'sitePurchaseOverLimit' }
            }
        },
        {
            label: 'Conveyance', fieldName: 'conveyance', type: 'PICKLIST', editable: this.submiterEditAccess,
            typeAttributes: {
                options: { fieldName: 'conveyanceOptions' },
                value: { fieldName: 'conveyance' },
                placeholder: "Select Options",
                context: { fieldName: "Id" }
            }
        },
        { label: 'Total', fieldName: 'total', type: 'currency' },
        { label: 'Approved Amount', fieldName: 'approvedAmount', type: 'currency', editable: this.expenseEditAccess },
        {
            label: 'Submitter Remarks', fieldName: 'submitterRemarks', type: 'text', editable: this.submiterEditAccess,
            typeAttributes: {
                value: { fieldName: 'submitterRemarks' },
            }
        },
        {
            label: 'Manager Approval', fieldName: 'managerApproval', type: 'CHECKBOX',
            typeAttributes: {
                value: { fieldName: 'managerApproval' },
                recordId: { fieldName: 'Id' },
                column: 'managerApproval',
                isDisabled: this.managerApproverAccess ? false : true,
                isTotalRow: { fieldName: 'isTotalRow' }
            }
        },
        {
            label: 'HOD Approval', fieldName: 'hodApproval', type: 'CHECKBOX',
            typeAttributes: {
                value: { fieldName: 'hodApproval' },
                recordId: { fieldName: 'Id' },
                column: 'hodApproval',
                isDisabled: this.hodApproverAccess ? false : true,
                isTotalRow: { fieldName: 'isTotalRow' }
            }
        },
        {
            label: 'Back Office Approval', fieldName: 'backOfficeApproval', type: 'CHECKBOX',
            typeAttributes: {
                value: { fieldName: 'backOfficeApproval' },
                recordId: { fieldName: 'Id' },
                column: 'backOfficeApproval',
                isDisabled: this.backOfficeApproverAccess ? false : true,
                isTotalRow: { fieldName: 'isTotalRow' }
            }
        },
        {
            label: 'HR APPROVAL', fieldName: 'hrApproval', type: 'CHECKBOX',
            typeAttributes: {
                value: { fieldName: 'hrApproval' },
                recordId: { fieldName: 'Id' },
                column: 'hrApproval',
                isDisabled: this.hrApproverAccess ? false : true,
                isTotalRow: { fieldName: 'isTotalRow' }
            }
        },
        {
            label: 'Finance Approval', fieldName: 'financeApproval', type: 'CHECKBOX',
            typeAttributes: {
                value: { fieldName: 'financeApproval' },
                recordId: { fieldName: 'Id' },
                column: 'financeApproval',
                isDisabled: this.financeApproverAccess ? false : true,
                isTotalRow: { fieldName: 'isTotalRow' }
            }
        },
        {
            label: 'Approver Remarks', fieldName: 'approverRemarks', type: 'text', editable: this.approverAccess,
            typeAttributes: {
                value: { fieldName: 'submitterRemarks' },
                isTotalRow: { fieldName: 'isTotalRow' }
            }
        },
        // { label: 'Attachments', type: 'ATTACHMENTS',
        //     typeAttributes: {
        //         recordId : {fieldName:'Id'},
        //         expenseDate : {fieldName :'serviceExpenseDate'},
        //         uploadAccess : this.submiterEditAccess,
        //         isTotalRow: { fieldName: 'isTotalRow' }
        //     }
        //  },
        {
            label: 'Upload Attachments',
            type: "button",
            fixedWidth: 100,
            cellAttributes: {
                class: { fieldName: 'hideUploadBtnClass' } // 👈 Add this
            },
            typeAttributes: {
                label: 'Upload',
                title: 'Upload',
                name: 'upload',
                value: 'upload',
                variant: 'neutral'
            }
        },
        {
            label: 'View Attachments',
            type: "button",
            fixedWidth: 100,
            typeAttributes: {
                // label: 'View',
                label: { fieldName: 'buttonLabel' },
                title: 'View ',
                name: 'view',
                value: 'view',
                variant: 'neutral'
            },
            cellAttributes: {
                class: { fieldName: 'hideUploadBtnClass' }
            },
        },

        ];

        this.columns = this.columns.map(column => ({
            ...column,
            initialWidth: 150, // You can adjust the initial width
            maxWidth: 300,
            // Optional: Set a maximum width for columns
        }))
            .filter(column => !(this.submiterEditAccess === false && column.type === 'button' && column.typeAttributes.name === 'upload'));
    }

    @wire(getExpenseList, { claimId: '$recordId' })
    expenseDetails({ data, error }) {
        if (data) {
            this.data = data;
            //console.log('Data : ' + JSON.stringify(data));
            this.data = this.data.map(item => {
                return {
                    ...item,
                    expenseUrl: `/${item.Id}`,
                    customerNames: item.customerNames.join(', '),
                    caseNumbers: item.caseNumbers.join(', '),
                    serviceType: item.serviceType.join(','),
                    spentAmount: item.spentAmount.join(','),
                    warrantyStatusOptions: this.picklistOptions.Warranty_Status__c,
                    vehicleTypeOptions: this.picklistOptions.VehicleType__c,
                    conveyanceOptions: this.picklistOptions.Conveyance__c,
                    isTotalRow: false,
                    hideUploadBtnClass: '',
                    buttonLabel: 'View'
                };
            });
            //this.data = [...this.data, { id: 'total', name: 'Total', amount: this.totalClaim, class: 'total-row'  }];
            // console.log('UserInfo : ' + JSON.stringify(this.userInfo));

            // Calculate totals
            let totalBusTrain = 0;
            let totalHotel = 0;
            let totalGst = 0;
            let totalFood = 0;
            let totalPrivateBus = 0;
            let totalFuelFare = 0;
            let totalAmount = 0;
            let totalApprovedAmount = 0;
            let totalTaxiHireTollFee = 0;
            let totalAuto = 0;
            let totalHardshipAllowance = 0;
            let totalCourier = 0;
            let totalScanXerox = 0;
            let totalReturnCostforFOCRDC = 0;
            let totalOthers = 0;
             let totalSitePurchase = 0;

            this.data.forEach(item => {
                totalBusTrain += parseFloat(item.travellingBusTrain || 0);
                totalHotel += parseFloat(item.hotel || 0);
                totalGst += parseFloat(item.gst || 0);
                totalFood += parseFloat(item.food || 0);
                totalPrivateBus += parseFloat(item.privateBus || 0);
                totalFuelFare += parseFloat(item.fuelFare || 0);
                totalAmount += parseFloat(item.total || 0);
                totalApprovedAmount += parseFloat(item.approvedAmount || 0);
                totalTaxiHireTollFee += parseFloat(item.taxiHireTollFee || 0);
                totalAuto += parseFloat(item.auto || 0);
                totalHardshipAllowance += parseFloat(item.hardshipAllowance || 0);
                totalCourier += parseFloat(item.courier || 0);
                totalScanXerox += parseFloat(item.scanXerox || 0);
                totalReturnCostforFOCRDC += parseFloat(item.returnCostforFOCRDC || 0);
                totalOthers += parseFloat(item.Others || 0);
                totalSitePurchase += parseFloat(item.sitePurchase || 0);
            });

            // Add a fake "Total" row
            const totalRow = {
                Id: 'total-row',
                Name: 'Total',
                travellingBusTrain: totalBusTrain.toFixed(2),
                hotel: totalHotel.toFixed(2),
                gst: totalGst.toFixed(2),
                food: totalFood.toFixed(2),
                privateBus: totalPrivateBus.toFixed(2),
                fuelFare: totalFuelFare.toFixed(2),
                taxiHireTollFee: totalTaxiHireTollFee.toFixed(2),
                auto: totalAuto.toFixed(2),
                hardshipAllowance: totalHardshipAllowance.toFixed(2),
                courier: totalCourier.toFixed(2),
                scanXerox: totalScanXerox.toFixed(2),
                returnCostforFOCRDC: totalReturnCostforFOCRDC.toFixed(2),
                Others: totalOthers.toFixed(2),
                sitePurchase: totalSitePurchase.toFixed(2),
                total: totalAmount.toFixed(2),
                approvedAmount: totalApprovedAmount.toFixed(2),
                isTotalRow: true,
                hideUploadBtnClass: 'hide-button',
                buttonLabel: ''
            };

            this.data = [...this.data, totalRow];
        }
        else if (error) {
            console.log('userInfo error=====> ' + JSON.stringify(error));
        }
    }
    @wire(getUserDetails, { claimId: '$recordId' })
    userDetails({ data, error }) {
        if (data) {
            this.userInfo = data;
            // console.log('UserInfo : ' + JSON.stringify(this.userInfo));
        }
        else if (error) {
            console.log('userInfo error=====> ' + JSON.stringify(error));
        }
    }
    @wire(getHODConditionlimits, { claimId: '$recordId' })
    hodLimitsData({ data, error }) {
        if (data) {
            this.autoLimit = parseFloat(data.autoExpenseLimit);
            this.sitePurchaseLimit = parseFloat(data.sitePurchaseLimit);
            this.privateBusLimit = parseFloat(data.privateBusExpenseLimit);
            this.fuelFareLimit = parseFloat(data.fuelFareExpenseLimit);
        } else if (error) {
            console.error('Error fetching HOD condition limits: ', error);
        }
    }
    @wire(expenseLimitDetails, { claimId: '$recordId' })
    expenseLimit({ data, error }) {
        if (data) {
            this.lstExpenseLimit = data;
            const limitData = [
                {
                    city: 'A CLASS',
                    hotelAllowance: this.lstExpenseLimit.aClassCitiesHotel,
                    dailyAllowance: this.lstExpenseLimit.aClassCitiesDailyAllowance
                },
                {
                    city: 'B CLASS',
                    hotelAllowance: this.lstExpenseLimit.bClassCitiesHotel,
                    dailyAllowance: this.lstExpenseLimit.bClassCitiesDailyAllowance
                },
                {
                    city: 'C CLASS',
                    hotelAllowance: this.lstExpenseLimit.cClassCitiesHotel,
                    dailyAllowance: this.lstExpenseLimit.cClassCitiesDailyAllowance
                }
            ];
            this.expenseLimitData = limitData
            const exceededRecords = new Set();
            this.data.forEach(record => {
                if (record.expensedate) {
                    let cityClass = record.districtClass + ' CLASS'
                    if (cityClass) {
                        let limit = this.expenseLimitData.find(item => item.city === cityClass);
                        if (limit) {
                            // Check and mark food
                            if (record.food > limit.dailyAllowance) {
                                record.foodOverLimit = 'slds-text-color_error';
                                exceededRecords.add(record.Id);
                            } else {
                                record.foodOverLimit = '';
                            }

                            // Check and mark hotel
                            if (record.hotel > limit.hotelAllowance) {
                                record.hotelOverLimit = 'slds-text-color_error';
                                exceededRecords.add(record.Id);
                            } else {
                                record.hotelOverLimit = '';
                            }
                        }
                    }
                    if (this.autoLimit && record.auto > this.autoLimit) {
                        record.autoOverLimit = 'slds-text-color_error';
                        exceededRecords.add(record.Id);

                    } else {
                        record.autoOverLimit = '';
                    }


                    if (this.sitePurchaseLimit && record.sitePurchase > this.sitePurchaseLimit) {
                        record.sitePurchaseOverLimit = 'slds-text-color_error';
                        exceededRecords.add(record.Id);

                    } else {
                        record.sitePurchaseOverLimit = '';
                    }
                    if (this.privateBusLimit && record.privateBus > this.privateBusLimit) {
                        record.privateBusOverLimit = 'slds-text-color_error';
                        exceededRecords.add(record.Id);

                    } else {
                        record.privateBusOverLimit = '';
                    }
                    if (this.fuelFareLimit && record.fuelFare > this.fuelFareLimit) {
                        record.fuelFareOverLimit = 'slds-text-color_error';
                        exceededRecords.add(record.Id);

                    } else {
                        record.fuelFareOverLimit = '';
                    }
                }

            });
            var exceed = exceededRecords.size > 0 ? true : false
            console.log('exceed' + exceed);

            updateHODRequiredInClaim({ recordId: this.recordId, exceedLimit: exceed }).then(result => {

            })
                .catch(error => {
                })
            this.fetchColumns();
        }
        else if (error) {
            console.log('expenseLimitDetails error=====> ' + error);
        }
    }
    saveHandleAction(event) {
        const newDraftValues = event.detail.draftValues;

        // Initialize this.draft if it doesn't exist
        if (!this.draft) {
            this.draft = [];
        }

        // Iterate through newDraftValues to update this.draft
        newDraftValues.forEach(newDraft => {
            let recordId = newDraft.Id;
            let existingRecordIndex = this.draft.findIndex(record => record.Id === recordId);

            if (existingRecordIndex !== -1) {
                // If the record exists in this.draft, update its values
                Object.keys(newDraft).forEach(columnName => {
                    if (columnName !== 'Id') {
                        if (newDraft[columnName] === '' || newDraft[columnName] == null) {
                            if (columnName === 'submitterRemarks' || columnName === 'approverRemarks') {
                                this.draft[existingRecordIndex][columnName] = ''; // Set as an empty string
                            } else {
                                this.draft[existingRecordIndex][columnName] = 0; // Set as 0
                            }
                        } else {
                            this.draft[existingRecordIndex][columnName] = newDraft[columnName];
                        }
                    }
                });
            } else {
                // If the record doesn't exist in this.draft, add it
                let recordToAdd = { Id: recordId };
                Object.keys(newDraft).forEach(columnName => {
                    if (columnName !== 'Id') {
                        if (newDraft[columnName] === '' || newDraft[columnName] == null) {
                            if (columnName === 'submitterRemarks' || columnName === 'approverRemarks') {
                                recordToAdd[columnName] = ''; // Set as an empty string
                            } else {
                                recordToAdd[columnName] = 0; // Set as 0
                            }
                        } else {
                            recordToAdd[columnName] = newDraft[columnName];
                        }
                    }
                });
                // Add the record only if it has at least one non-null/non-empty value (excluding Id)
                if (Object.keys(recordToAdd).length > 1) {
                    this.draft.push(recordToAdd);
                }
            }
        });
        this.draft= this.draft.filter(item => item.Id !== 'total-row');
        this.isLoading = true;

        updateExpensesList({ expensesList: this.draft }).then(result => {
            var sMessage = 'Record(s) have been updated successfully';
            this.showToastNotification('Success!', sMessage, 'success');
            window.location.reload();
        })
            .catch(error => {
                console.error('Error updating records: ', error);
            });
    }

    showToastNotification(sTitle, sMessage, sVariant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: sTitle,
                message: sMessage,
                variant: sVariant
            })
        );
    }

    handleRowSelection(event) {
        this.selectedRecords = event.detail.selectedRows;
    }

    booleanChanged(event) {
        let columnName = event.detail.value.column;
        let recordId = event.detail.value.id;
        let value = event.detail.value.value;
        // Check if the draft array exists
        if (!this.draft) {
            this.draft = [];
        }

        // Find the index of the record with the matching recordId
        let recordIndex = this.draft.findIndex(record => record.Id === recordId);

        if (recordIndex !== -1) {
            this.draft[recordIndex][columnName] = value;
        } else {
            let newRecord = { Id: recordId };
            newRecord[columnName] = value;
            this.draft.push(newRecord);
        }

        console.log('this.draft', JSON.stringify(this.draft));
    }


    showFileUpload = false;
    expenseDate;
    isFileLoading = false;
    fileTitle = ''
    expenseId;
    showFileView = false;
    isFileViewLoading = false;
    showFilesList = false;
    attachments = []
    get titleOptions() {
        let labelValues = ExpenseAttachmentTitles.split(";");
        let pickListOptions = []
        for (let i = 0; i < labelValues.length; i++) {
            let optonObj = {}
            optonObj.label = labelValues[i]
            optonObj.value = labelValues[i]
            pickListOptions.push(optonObj)
        }
        return pickListOptions
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        this.expenseDate = row.serviceExpenseDate;
        this.expenseId = row.Id;
        switch (actionName) {
            case 'upload':
                this.openFileUpload(row.isTotalRow);
                break;
            case 'view':
                this.openFileView(row.isTotalRow);
                break;
            default:
        }
    }

    get acceptedFormats() {
        return ['.png, .pdf, .jpg, .jpeg'];
    }

    fileData;

    openFileUpload(isTotalRow) {
        if (isTotalRow) {
            this.showFileUpload = false;
        }
        else {
            this.showFileUpload = true;
        }

    }

    hideFileUpload() {
        this.showFileUpload = false;
        this.fileData = null;
        this.fileTitle = '';
    }

    handleNameChange(event) {
        this.fileTitle = event.target.value;
    }

    handlefileUpload(event) {
        const file = event.target.files[0]
        const fileFormat = file.name.split('.').pop();
        var reader = new FileReader()

        console.log('fileFormat' + fileFormat);
        if (fileFormat === 'pdf') {
            reader.onload = () => {
                var base64 = reader.result.split(',')[1]
                this.fileData = {
                    'filename': file.name,
                    'base64': base64,
                    'expenseId': this.expenseId
                }
            }
        }
        else if (fileFormat === 'jpeg' || fileFormat === 'jpg') {
            console.log('Good so far1');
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
                                'expenseId': this.expenseId
                            };
                        };
                        readerCompressed.readAsDataURL(compressedFile);
                    }, 'image/jpeg', 0.5); // Adjust quality (0.7 is 70% quality)
                };
            };
        } else if (fileFormat === 'png') {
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
                                'expenseId': this.expenseId
                            };
                        };
                        readerCompressed.readAsDataURL(compressedFile);
                    }, 'image/png');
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

    handleFileSaveAndNew(event) {
        let sMessage = '';
        if (this.fileTitle == '') {
            sMessage = 'Name value is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else if (!this.fileData) {
            sMessage = 'File upload is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else {
            this.handleFileSave(event)
        }
    }

    handleFileSave(event) {
        let sMessage = '';
        if (this.fileTitle == '') {
            sMessage = 'Name value is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else if (!this.fileData) {
            sMessage = 'File upload is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else {
            this.isFileLoading = true;
            let saveAction = event.target.dataset.saveaction;

            let fileTypeArray = this.fileData.filename.split('.')
            let fileType = fileTypeArray[fileTypeArray.length - 1]

            this.fileData["fileTitle"] = this.fileTitle;
            this.fileData["pathOnClient"] = this.fileTitle + '.' + fileType;

            const { base64, fileTitle, pathOnClient, expenseId } = this.fileData;

            uploadExpenseFile({ base64, fileTitle, pathOnClient, expenseId }).then(result => {
                if (result.isSuccess == true) {
                    // console.log('result : ' + JSON.stringify(result));
                    if (saveAction === 'save') {
                        this.showFileUpload = false;
                        this.fileData = null;
                        //this.expenseDate = '';
                        // this.addedFiles = []
                        // this.showAddedFiles = false
                    }
                    if (saveAction === 'saveandnew') {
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
                else if (result.isSuccess == false) {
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

    openFileView(isTotalRow) {
        if (isTotalRow) {
            this.showFileView = false;
        }
        else {
            this.showFileView = true;
            this.fetchAttachments();
        }

    }

    fetchAttachments() {
        getAttachments({ expenseId: this.expenseId })
            .then((data) => {
                if (data.length > 0) {
                    this.showFilesList = true;
                    this.attachments = data
                    let sNumber = 1;
                    this.attachments.forEach(item => { item['no'] = sNumber; sNumber += 1; })
                    // console.log(JSON.stringify(data));
                    this.isFileViewLoading = false;
                }
                else {
                    this.showFilesList = false;
                    this.isFileViewLoading = false;
                }
            })
    }

    hideFileView() {
        this.showFileView = false;
    }

    handleFileView(event) {
        // console.log(event.target.dataset.docid)
        this[NavigationMixin.Navigate]({
            type: 'standard__namedPage',
            attributes: {
                pageName: 'filePreview'
            },
            state: {
                selectedRecordId: event.target.dataset.recid
            }
        })
    }

    handleFileDelete(event) {
        let sMessage = '';
        this.isFileViewLoading = true;
        let contentDocumentId = event.target.dataset.recid;

        deleteAttachment({ contentDocId: contentDocumentId })
            .then((data) => {
                if (data.isSuccess === true) {
                    this.fetchAttachments();
                    setTimeout(() => {
                        this.isFileViewLoading = false;
                    }, 1000);
                    sMessage = 'Attachment deleted';
                    this.showToastNotification('Success!', sMessage, 'success');
                }
                else {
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

}