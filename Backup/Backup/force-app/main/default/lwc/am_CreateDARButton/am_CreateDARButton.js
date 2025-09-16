import { LightningElement, wire, track, api } from 'lwc';
import getDefaultRecordType from '@salesforce/apex/UtilDAR.getDefaultRecordType';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';



export default class am_CreateDARButton extends NavigationMixin(LightningElement) {
    @track isModal = true;
    @track selectedOption = '';
    @track recordTypes = [];
    @track selectedRecordType = '';
    @api recordId;
    @api objectApiName;
    accountRecordId;
    leadRecordId;
    caseRecordId;
    @track options = [];

    @wire(getDefaultRecordType, { objectApiName: 'AM_Travel__c' })
    wiredRecordTypes({ data, error }) {
        if (data) {
            this.recordTypes = data;
            console.log('RecordTypes from DAR:', JSON.stringify(data));
            this.options = this.recordTypes.map(rt => ({
                label: rt.Name,
                value: rt.Name,
            }));
        } else if (error) {
            console.error('Error fetching record types:', error);
        }
    }

    handleOptionChange(event) {
        console.log('Event:', event);
        console.log('Event Detail:', event.detail);
        this.selectedOption = event.detail.value;
        console.log('Selected Option:', this.selectedOption);
        this.setSelectedRecordType();
        console.log('Selected Value:', this.selectedRecordType);
    }
    // setSelectedRecordType() {
    //     const selectedRecordType = this.recordTypes.find(rt => rt.Name === this.selectedOption);
    //     if (selectedRecordType) {
    //         this.selectedRecordType = selectedRecordType.Id;
    //         console.log('Selected Record Type ID:', this.selectedRecordType);
    //     } else {
    //         this.selectedRecordType = '';
    //         console.error('No matching record type found for option:', this.selectedOption);
    //     }
    // }

    setSelectedRecordType() {

        if (this.selectedOption === 'Sales') {
            const salesRecordType = this.recordTypes.find(rt => rt.Name === 'Sales');
            console.log('SalesRecordId:', JSON.stringify(salesRecordType));
            this.selectedRecordType = salesRecordType.Id;
            console.log('Selected Sales:',this.selectedRecordType);
        } else if (this.selectedOption === 'Service') {
            const serviceRecordType = this.recordTypes.find(rt => rt.Name === 'Service');
            this.selectedRecordType = serviceRecordType.Id;
            console.log('Selected Service:',this.selectedRecordType);
        } else {
            this.selectedRecordType = ''; 
            console.log(this.selectedRecordType);
        }
    }

    handleCancel() {
        
        console.log('Cancel initiated');
        console.log('objectApiName:', this.objectApiName);
        console.log('recordId:', this.recordId);
        this.selectedOption = '';
        this.selectedRecordType = '';
        this.isModal = false;
        this.closeAction();
        if (this.recordId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.recordId,
                    objectApiName: this.objectApiName,
                    actionName: 'view'
                }
            });
            console.log('Navigation executed for recordId:', this.recordId);
        } else {
            this[NavigationMixin.Navigate]({
                type: 'standard__objectPage',
                attributes: {
                    objectApiName: this.objectApiName,
                    actionName: 'list'
                }
            });
            console.log('Navigation executed for recordId:', this.recordId);
        }
    }

    handleNext() {
        if (this.selectedOption) {
            if (this.objectApiName === 'Account') {
                this.accountRecordId = this.recordId;
            }
            if (this.objectApiName === 'Lead') {
                this.leadRecordId = this.recordId;
            }
            if (this.objectApiName === 'Opportunity') {
                this.opportunityRecordId = this.recordId;
            }
            if (this.objectApiName === 'Contact') {
                this.contactId = this.recordId;
            }
            if (this.objectApiName === 'Case') {
                this.caseRecordId = this.recordId;
            }
            this.isModal = false;
            console.log('OBJ:', this.objectApiName);
            console.log('Account', this.accountRecordId);
            console.log('Lead', this.leadRecordId);
            console.log('Opportunity', this.opportunityRecordId);
            console.log('Contact', this.contactId);
            console.log('Case', this.caseRecordId);
        } else {
            alert('Please select an option');
        }
    }

    closeAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
     }

}