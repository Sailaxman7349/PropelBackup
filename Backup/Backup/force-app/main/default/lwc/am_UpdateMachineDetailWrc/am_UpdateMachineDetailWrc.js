import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from "lightning/uiRecordApi";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getMachineTypesByAccountIdAndPlantId from '@salesforce/apex/AM_UpdateMachineDetailWrcController.getMachineTypesByAccountIdAndPlantId';
import getMachineModels from '@salesforce/apex/AM_UpdateMachineDetailWrcController.getMachineModels';
import getMachineSerials from '@salesforce/apex/AM_UpdateMachineDetailWrcController.getMachineSerials';
import updateWrc from '@salesforce/apex/AM_UpdateMachineDetailWrcController.updateWrc';
import TYPE_VALUE from '@salesforce/schema/Warranty_Registration_Certificate__c.Machine_Type_Name__c';
import MODEL_VALUE from '@salesforce/schema/Warranty_Registration_Certificate__c.Machine_Model_Name__c';
import SERIAL_NUMBER_VALUE from '@salesforce/schema/Warranty_Registration_Certificate__c.Machine_Serial_Number__c';

const FIELDS = [ MODEL_VALUE, TYPE_VALUE, SERIAL_NUMBER_VALUE, 'Warranty_Registration_Certificate__c.Activity__r.AccountId', 'Warranty_Registration_Certificate__c.Activity__r.Plant__c'];

export default class Am_UpdateMachineDetailWrc extends LightningElement {
    @api recordId;
    accountId
    plantId
    @track machineTypeOptions = [];
    @track machineModelOptions = [];
    @track machineSerialOptions = [];
    @track machineType;
    @track machineModel;
    @track machineSerialNo;
    wiredResult

    wrcRecord = {}

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS})
    wiredData(result) {
        this.wiredResult = result;
        const { data, error } = result;
        if(data){
            // console.log('data : ', JSON.stringify(data));
            this.machineType = data.fields.Machine_Type_Name__c.value
            this.machineModel = data.fields.Machine_Model_Name__c.value
            this.machineSerialNo = data.fields.Machine_Serial_Number__c.value
            this.accountId = data.fields.Activity__r.value.fields.AccountId.value
            this.plantId = data.fields.Activity__r.value.fields.Plant__c.value
            this.wrcRecord = {
                ...this.wrcRecord,
                'Machine_Type_Name__c' : '',
                'Machine_Model_Name__c' : '',
                'Machine_Serial_Number__c' : ''
            };
            this.fetchMachineTypes()
        }
        else if (error) {
            console.log('Error : ', error);
        }
    }

    fetchMachineTypes() {
        getMachineTypesByAccountIdAndPlantId({ accountId: this.accountId, plantId: this.plantId })
        .then(result => {
            // console.log('result' + JSON.stringify(result));
            this.machineTypeOptions = result.map(machineType => ({
                label: machineType.label,
                value: machineType.value
            }));
        })
        .catch(error => {
            console.error('Error fetching machine types', error);
        });
        this.fetchMachineModels()
        this.fetchMachineSerials()
    }

    handleMachineTypeChange(event) {
        this.machineType = event.target.value;
    
        // Update the wrcRecord with the new value
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;
    
        this.wrcRecord = {
            ...this.wrcRecord,
            [fieldName]: fieldValue
        };

        this.fetchMachineModels();
    }

    fetchMachineModels() {
        getMachineModels({ accountId: this.accountId, plantId: this.plantId, machineType: this.machineType })
        .then(result => {
            this.machineModelOptions = result.map(machineModel => ({
                label: machineModel.label,
                value: machineModel.value
            }));
        })
        .catch(error => {
            console.error('Error fetching machine models', error);
        });
        this.fetchMachineSerials()
    }

    handleMachineModelChange(event) {
        this.machineModel = event.target.value;
        
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;
    
        this.wrcRecord = {
            ...this.wrcRecord,
            [fieldName]: fieldValue
        };

        this.fetchMachineSerials()
    }

    fetchMachineSerials() {
        getMachineSerials({ accountId: this.accountId, plantId: this.plantId, machineType: this.machineType, machineModel: this.machineModel })
        .then(result => {
            this.machineSerialOptions = result.map(machineSerial => ({
                label: machineSerial.label,
                value: machineSerial.value
            }));
        })
        .catch(error => {
            console.error('Error fetching machine serials', error);
        });
    }

    handleMachineSerialChange(event) {
        this.machineSerialNo = event.detail.value;
        
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;
    
        // Update the fieldValues object with the new value
        this.wrcRecord = {
            ...this.wrcRecord,
            [fieldName]: fieldValue
        };
    }

    handleSave(){
        // console.log('WRC : '+JSON.stringify(this.wrcRecord));
        let sMessage = '';
        
        if (this.wrcRecord.Machine_Type_Name__c !== '' && this.wrcRecord.Machine_Model_Name__c !== '' && this.wrcRecord.Machine_Serial_Number__c !== '') {
            this.wrcRecord = {
                ... this.wrcRecord,
                Id : this.recordId
            };

            updateWrc({wrcRecord : this.wrcRecord, accountId : this.accountId, plantId : this.plantId})
            .then(result => {
                if(result.isSuccess){
                    sMessage = 'Record has been Updated successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                    window.location.reload();
                }else{
                    sMessage = 'Some Error Occured, Please Contact your Administratror';
                    this.showToastNotification('Error!', sMessage, 'error');
                    window.location.reload();
                }
           })
           .catch(error => {
                console.log('error'+JSON.stringify(error));
                window.location.reload();
           })
        }
        else{
            sMessage = 'Can\'t save the record';
            this.showToastNotification('Error!', sMessage, 'error');
            // window.location.reload();
        }
        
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
}