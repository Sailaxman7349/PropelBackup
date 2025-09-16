import { LightningElement, api, wire } from 'lwc';
import CASE_OBJECT from '@salesforce/schema/Case';
import DPPM_STAGE from '@salesforce/schema/Case.DPPM_Stage__c';
import DESCRIPTION from '@salesforce/schema/Case.Activity_Description__c';
import SPARE_STAGE from '@salesforce/schema/Case.Spare_Stage__c';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";

const FIELDS = [DPPM_STAGE, DESCRIPTION, SPARE_STAGE];
export default class CustomProgressBar extends LightningElement {
    recordFieldValue;
    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    caseInfo;
    stages = []
    wiredPicklistValuesData;
    wiredPicklistValuesForSpareData;

    @wire(getPicklistValues, { recordTypeId: '$caseInfo.data.defaultRecordTypeId', fieldApiName: DPPM_STAGE })
    wiredPicklistValues(value) {
        this.wiredPicklistValuesData = value;
        this.checkAndAssignStages();
    }

    @wire(getPicklistValues, { recordTypeId: '$caseInfo.data.defaultRecordTypeId', fieldApiName: SPARE_STAGE })
    wiredPicklistValuesForSpare(value) {
        this.wiredPicklistValuesForSpareData = value;
        this.checkAndAssignStages();
    }
    @api recordId; // Record ID dynamically passed when used in Lightning App Builder
    @api fieldApiName = 'DPPM_Stage__c'
    @api steps = [];
    description;
    spareStage;
    // Holds the fetched field value
    dppmValue = '1'; // Default to step 1
    currentStep = "1";
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            this.description = getFieldValue(data, DESCRIPTION);
            console.log('this.description:', this.description);

            // Set currentStep based on description
            if (this.description === 'Daily Plant Performance Monitoring') {
                this.currentStep = getFieldValue(data, DPPM_STAGE);
            } else if (['Spare Material Request', 'Spare Consumption Request'].includes(this.description)) {
                this.currentStep = getFieldValue(data, SPARE_STAGE);
            }

            this.checkAndAssignStages();
        } else if (error) {
            console.error('Error fetching record:', error);
        }
    }

    checkAndAssignStages() {
        // Ensure description is available before processing
        if (!this.description) return;

        if (this.description === 'Daily Plant Performance Monitoring') {
            if (this.wiredPicklistValuesData?.data?.values) {
                this.stages = this.wiredPicklistValuesData.data.values;
                this.recordFieldValue = true;
            }
        } else if (['Spare Material Request', 'Spare Consumption Request'].includes(this.description)) {
            if (this.wiredPicklistValuesForSpareData?.data?.values) {
                this.stages = this.wiredPicklistValuesForSpareData.data.values;
                this.recordFieldValue = true;
            }
        }
    }
}