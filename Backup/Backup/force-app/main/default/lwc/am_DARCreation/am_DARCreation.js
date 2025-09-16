import { LightningElement, api, track, wire } from 'lwc';
import getLoggedInUserState from '@salesforce/apex/DARCreationController.getLoggedInUserState';
import getRelatedData from '@salesforce/apex/DARCreationController.getRelatedData';
import darRecordDML from '@salesforce/apex/DARCreationController.darRecordDML';
import getAllUsers from '@salesforce/apex/DARCreationController.getAllUsers';
import getDARRecordTypeName from '@salesforce/apex/UtilDAR.getDARRecordTypeName';
import getOpportunityRecord from '@salesforce/apex/DARCreationController.getOpportunityRecord';
import getContactRecord from '@salesforce/apex/DARCreationController.getContactRecord';
import getCaseRelatedData from '@salesforce/apex/DARCreationController.getCaseRelatedData';
import { getObjectInfo } from "lightning/uiObjectInfoApi";
import DAR_OBJECT from "@salesforce/schema/AM_Travel__c";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class Am_DARCreation extends NavigationMixin(LightningElement) {

    @api objectApiName;
    @api recordTypeId;
    @track recordTypeName;
    darRecord = {};
    stateValue;
    countryValue;
    @track isSales = false;
    @track isService = false;
    @track JointVisitMembers;
    @track isJointVisit = false;
    @track isFutureDARPlanned = false;
    selectedUsers = [];
    isError = false;
    accountId;
    leadId;
    caseId;
    AccountValue;
    @api selectedRecordType;
    @api accountRecordId;
    @api leadRecordId;
    @api opportunityRecordId;
    @api contactId;
    @api caseRecordId;
    @track contacts = [];
    @track opportunities = [];
    @track error;
    selectedContactId;
    selectedOpportunityId;
    activityType;
    jointVisit = false;
    callType;
    callNamePurpose;
    serviceType;
    activityDescription;
    address1;
    plantCountry;
    plantState;
    plantDistrict;
    area;
    serviceRegion;
    postalCode;
    caseContactId;

    @wire(getObjectInfo, { objectApiName: DAR_OBJECT })
    objectInfo;

    connectedCallback() {
        if (this.selectedRecordType) {
            this.recordTypeId = this.selectedRecordType;
            if (this.accountRecordId) {
                this.accountId = this.accountRecordId;
                console.log('Account Id:', this.accountId);
                this.darRecord = {
                    ...this.darRecord,
                    Company_Name__c: this.accountId
                };
                this.fetchRelatedData();
            }
            if (this.leadRecordId) {
                this.leadId = this.leadRecordId;
                console.log('Lead Id:', this.leadId);
                this.darRecord = {
                    ...this.darRecord,
                    Lead__c: this.leadId
                };
            }
            if (this.caseRecordId) {
                this.caseId = this.caseRecordId;
                console.log('case Id:', this.caseId);
                this.darRecord = {
                    ...this.darRecord,
                    Case__c: this.caseId
                };
                this.fetchCaseRecord();
            }
            if (this.opportunityRecordId) {
                console.log('Opportunity Id:', this.opportunityRecordId);
                getOpportunityRecord({ OpportunityId: this.opportunityRecordId })
                    .then(result => {
                        this.opportunities = [{ value: result.Id, label: result.Name }];
                        console.log('Opportunities:', this.opportunities);
                        this.accountId = result.AccountId;
                        console.log('Opportunities AccountId:', this.accountId);
                        this.selectedOpportunityId = this.opportunityRecordId;
                        console.log('Opportunity Id:', this.selectedOpportunityId);
                        this.darRecord = {
                            ...this.darRecord,
                            Opportunity__c: this.selectedOpportunityId,
                            Company_Name__c: result.AccountId
                        }
                        this.fetchRelatedData();
                    })
            }
            if (this.contactId) {
                console.log('Contact Id:', this.contactId);
                getContactRecord({ contactId: this.contactId })
                    .then(result => {
                        this.contacts = [{ value: result.Id, label: result.Name }];
                        console.log('contacts:', this.contacts);
                        this.accountId = result.AccountId;
                        console.log('contacts AccountId:', this.accountId);
                        this.selectedContactId = this.contactId;
                        console.log('Contact Id:', this.selectedContactId);
                        this.darRecord = {
                            ...this.darRecord,
                            Contact_Name__c: this.selectedContactId,
                            Company_Name__c: result.AccountId
                        }
                        this.fetchRelatedData();
                    })
            }
            //console.log('Selected Record Type from Parent:', this.recordTypeId);
        } else {
            this.recordTypeId;
        }
        this.darRecord = {
            ...this.darRecord,
            RecordTypeId: this.recordTypeId
        };
        this.fetchRecordTypeName();
        console.log('Connected Call Back Record Type Id:', this.recordTypeId);
        this.fetchStateForUser();
        this.fetchAllUsers();
        this.fetchRelatedData();
    }

    callhandleFetch() {
        console.log('Calling handleFetch ' + this.accountId);
        this.fetchRelatedData();
    }

    handleAccountSelection(event) {
        var accId = event.detail.value;
        this.accountId = accId[0];
        console.log('Account Selected:', JSON.stringify(this.accountId));
        this.fetchRelatedData();
    }

    // handleLeadSelection(event) {
    //     this.leadId = event.detail.value;
    // }

    fetchRelatedData() {
        console.log('Fetching Related Data... ' + this.accountId);
        if (this.accountId) {
            console.log('Account Id from Related Data Method:', JSON.stringify(this.accountId));
            const accountId = this.accountId;
            console.log('Account Id from Related Data Method:', accountId);
            this.darRecord = {
                ...this.darRecord,
                Company_Name__c: accountId
            };
            getRelatedData({ accountId: accountId })
                .then((result) => {
                    console.log('Get Related Data Result:', result);
                    this.contacts = result.contacts.map(contact => ({
                        label: contact.Name,
                        value: contact.Id
                    }));
                    console.log('Contact Options:', this.contacts);

                    this.opportunities = result.opportunities.map(opportunity => ({
                        label: opportunity.Name,
                        value: opportunity.Id
                    }));
                    console.log('Opportunity Options:', this.opportunities);

                    this.error = undefined;
                })
                .catch((error) => {
                    this.error = error;
                    this.contacts = [];
                    this.opportunities = [];
                });
        }
    }
    handleContactSelection(event) {
        this.selectedContactId = event.detail.value;
        this.darRecord = {
            ...this.darRecord,
            Contact_Name__c: this.selectedContactId
        };

    }
    handleOpportunitySelection(event) {
        this.selectedOpportunityId = event.detail.value;
        this.darRecord = {
            ...this.darRecord,
            Opportunity__c: this.selectedOpportunityId
        };

    }
    fetchRecordTypeName() {
        getDARRecordTypeName({ recordTypeId: this.recordTypeId, sObjectName: this.objectApiName })
            .then((result) => {
                this.recordTypeName = result;
                console.log('Record Type Name From LWC:', this.recordTypeName);
                if (this.recordTypeName === 'Sales') {
                    this.isSales = true;
                    this.isService = false;
                    console.log('isSales:', this.isSales);
                    console.log('isService:', this.isService);
                }
                else if (this.recordTypeName === 'Service') {
                    this.isSales = false;
                    this.isService = true;
                    console.log('isService:', this.isService);
                    console.log('isSales:', this.isSales);
                }
                else {

                }
            })
            .catch((error) => {
                console.error('Error fetching Record Type Name:', error);
            });
    }


    fetchStateForUser() {
        getLoggedInUserState()
            .then(result => {
                console.log('SCResult:', JSON.stringify(result));
                this.stateValue = result.userState;
                console.log('State:', this.stateValue);
                this.countryValue = result.userCountry;
                console.log('Country:', this.countryValue);
                this.darRecord = {
                    ...this.darRecord,
                    State__c: this.stateValue,
                    Country__c: this.countryValue
                };
            })
            .catch(error => {
                console.error('Error fetching State:', error);
            });
    }

    fetchAllUsers() {
        getAllUsers()
            .then(result => {
                this.JointVisitMembers = result.map(user => ({
                    label: user.Name,
                    value: user.Id
                }));
                console.log('Joint Visit Members:', this.JointVisitMembers);
            })
            .catch(error => {
                console.error('Error fetching Users:', error);
            })
    }

    handleSelectedOption() {
        if (this.selectedOption === 'Sales') {
            this.isSales = true;
            this.isService = false;
        } else if (this.selectedOption === 'Service') {
            this.isSales = false;
            this.isService = true;
        } else {
            this.isSales = false;
            this.isService = false;
        }
        console.log(`Selected Option: ${this.selectedOption}, isSales: ${this.isSales}, isService: ${this.isService}`);
    }

    handleSelectionChange(event) {
        this.selectedUsers = event.detail.value;
        console.log('Selected Users 201:', this.selectedUsers);

        const uniqueSelectedUsers = [...new Set(this.selectedUsers)];

        const selectedUserNames = uniqueSelectedUsers.map(userId => {
            const user = this.JointVisitMembers.find(member => member.value === userId);
            return user ? user.label : null;
        }).filter(name => name !== null);

        this.jointVisitMembersValue = selectedUserNames.join(', ');
        console.log('Comma-Separated Values:', this.jointVisitMembersValue);

    }

    handleActivityTypeChange(event) {
        this.isJointVisit = false;
        this.selectedUsers = [];
        this.jointVisitMembersValue = '';
        this.activityType = event.target.value;
        this.darRecord = {
            ...this.darRecord,
            Activity_Type__c: this.activityType
        }
        console.log('Activity Type:', JSON.stringify(this.activityType));

        if (this.activityType === 'Visit - Company' || this.activityType === 'Visit' || this.activityType === 'Visit - Other') {
            this.jointVisit = true;
        }
        else {
            this.jointVisit = false;
            this.darRecord = {
                ...this.darRecord,
                Joint_Visit__c: ' '
            }
        }
        console.log('JointVisit True or False:', this.jointVisit);
    }


    handleInputChange(event) {

        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;

        if (fieldName === 'Activity_Type__c' && (fieldValue != 'Visit' || fieldValue != 'Visit - Company' || fieldValue != 'Visit - Other')) {
            this.darRecord = {
                ...this.darRecord,
                Joint_Visit__c: ' '
            }
            this.isJointVisit = false;
            this.jointVisitMembersValue = '';
            this.selectedUsers = [];
        }

        if (fieldName === 'Main_Category__c') {
            this.darRecord = {
                ...this.darRecord,
                Joint_Visit__c: ' '
            }
            this.isJointVisit = false;
            this.jointVisitMembersValue = '';
            this.selectedUsers = [];
        }

        if (fieldName === 'Joint_Visit__c') {
            this.isJointVisit = fieldValue === 'Yes' || fieldValue === true;
        }
        if (fieldName === 'Joint_Visit__c' && fieldValue === 'No') {
            this.isJointVisit = false;
            this.jointVisitMembersValue = '';
            this.selectedUsers = [];
        }
        if (fieldName === 'Status__c') {
            this.isFutureDARPlanned = fieldValue === 'Future DAR Planned' || fieldValue === true;
        }

        this.darRecord = {
            ...this.darRecord,
            [fieldName]: fieldValue
        };
    }

    fetchCaseRecord() {
        console.log('Case Id from Fetch:', this.caseId);
        console.log('Account Id from Fetch:', this.accountId);
        console.log('Contact Id from Fetch:', this.contactId);
        getCaseRelatedData({ caseId: this.caseId })
            .then(result => {
                if (result) {
                    console.log('CaseResult:', JSON.stringify(result));
                    this.callType = result.Call_Type_Text__c || '';
                    this.callNamePurpose = result.Activity_Description__c || '';
                    this.address1 = result.Plant_Address1__c || '';
                    this.plantCountry = result.Plant_Country_Formula__c || '';
                    this.plantState = result.Plant_State_Formula__c || '';
                    this.plantDistrict = result.Plant_District_Formula__c || '';
                    this.serviceType = result.Service_type__c || 'Service';
                    this.area = result.Plant_City_Formula__c || '';
                    this.serviceRegion = result.Service_Region__c || '';
                    this.postalCode = result.Plant_Pincode__c || '';
                    this.caseContactId = result.ContactId || '';
                    this.accountId = result.AccountId;
                }
                this.darRecord = {
                    ...this.darRecord,
                    Company_Name__c:  this.accountId,
                    Contact_Name__c: this.caseContactId,
                    Call_Type__c: this.callType,
                    Call_Name_Purpose_of_Visit__c: this.callNamePurpose,
                    Service_Type__c: this.serviceType,
                    Address_1__c: this.address1,
                    Country__c: this.plantCountry,
                    State__c: this.plantState,
                    District__c: this.plantDistrict,
                    Area__c: this.area,
                    Service_Region__c: this.serviceRegion,
                    Postal_Code__c: this.postalCode 
                };
                console.log('Populated DAR Record From Case:', JSON.stringify(this.darRecord));

            }).catch((err) => {
                console.error('Error fetching Case data:', err);
            });
    }

    validateForm() {
        console.log('From Validate:', this.isSales);
        if (this.isSales) {
            if (this.isJointVisit && !this.jointVisitMembersValue) {
                const errorMessage = 'Please select at least one user for Joint Visit.';
                console.error(errorMessage);
                this.showToastNotification('Validation Error', errorMessage, 'error');
                return false;
            }
            return true;
        }
        else if (this.isService) {
            return true;
        }
    }


    handleSave() {
        const isInsert = true;
        const isUpdate = false;
        console.log('handle save Joint Visit Members:', this.jointVisitMembersValue);
        if (this.validateForm()) {
            console.log('Inside save Validate');
            if (this.isSales) {
                if (this.isJointVisit) {
                    this.darRecord.Joint_Visit_Users__c = this.jointVisitMembersValue;
                }
            }
            console.log('Dar Record:', JSON.stringify(this.darRecord));
            darRecordDML({ darRecord: this.darRecord, isInsert, isUpdate })
                .then(result => {
                    console.log('Result:', JSON.stringify(result));
                    if (result.isSuccess) {
                        var sMessage = 'DAR has been Created successfuly';
                        this.showToastNotification('Success!', sMessage, 'success');
                        console.log('DAR record ID:', result.result.Id);
                        const recordDetails = {
                            id: result.result.Id,
                        };
                        const recordSave = new CustomEvent('save', {
                            detail: recordDetails
                        });
                        this[NavigationMixin.Navigate]({
                            type: 'standard__recordPage',
                            attributes: {
                                recordId: result.result.Id,
                                actionName: 'view',
                                objectApiName: 'AM_Travel__c'
                            },
                        });
                        //this.dispatchEvent(recordSave);
                        this.selectedUsers = [];
                        this.contacts = [];
                        this.opportunities = [];
                        this.selectedContactId = '';
                        this.selectedOpportunityId = '';
                        this.accountId = '';
                        this.leadId = '';
                        this.caseId = '';
                        this.jointVisitMembersValue = '';
                        this.darRecord = {};
                        this.recordTypeName = '';
                        this.callType = '';
                        this.callNamePurpose = '';
                        this.address1 = '';
                        this.plantCountry = '';
                        this.plantState = '';
                        this.plantDistrict = '';
                        this.area = '';
                        this.serviceRegion = '';
                        this.postalCode = '';
                        this.contactId = '';
                        this.refreshValues();
                        console.log('328:', this.accountId);

                    } else {
                        this.isError = true;
                        this.errorMessage = result.errorMsg;
                        this.showToastNotification('Error!', this.errorMessage, 'error');

                    }

                })
                .catch(error => {
                    this.showToastNotification('Error!', error.body.message, 'error');
                    console.error('Error:', error);
                });
        }
    }
    handleCancelClick() {
        console.log('Cancel button clicked');
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'AM_Travel__c',
                actionName: 'list',
            },
            state: {
                filterName: "My_Travels"
            }
        });
        const cancelEvent = new CustomEvent('cancel', {
        });
        this.dispatchEvent(cancelEvent);
        this.selectedUsers = [];
        this.contacts = [];
        this.opportunities = [];
        this.selectedContactId = '';
        this.selectedOpportunityId = '';
        this.accountId = '';
        this.leadId = '';
        this.caseId = '';
        this.jointVisitMembersValue = '';
        this.recordTypeName = '';
        this.callType = '';
        this.callNamePurpose = '';
        this.address1 = '';
        this.plantCountry = '';
        this.plantState = '';
        this.plantDistrict = '';
        this.area = '';
        this.serviceRegion = '';
        this.postalCode = '';
        this.contactId = '';
        this.darRecord = {};
        this.refreshValues();
    }
    refreshValues() {
        const inputFields = this.template.querySelectorAll('lightning-input-field');
        if (inputFields) {
            inputFields.forEach((field) => {
                field.reset();
            });
        }
    }
    handleClose() {
        this.isError = false;
    }


    showToastNotification(sTitle, sMessage, sVariant) {
        console.log(sMessage);
        console.log(sTitle);
        console.log(sVariant);
        this.dispatchEvent(
            new ShowToastEvent({
                title: sTitle,
                message: sMessage,
                variant: sVariant
            })
        );
    }
}