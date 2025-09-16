import { LightningElement, api, track, wire } from 'lwc';
import { getRecord } from "lightning/uiRecordApi";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getMachineTypesByAccountIdAndPlantId from '@salesforce/apex/AM_UpdateMachineDetailSvrController.getMachineTypesByAccountIdAndPlantId';
import getMachineModels from '@salesforce/apex/AM_UpdateMachineDetailSvrController.getMachineModels';
import getMachineSerials from '@salesforce/apex/AM_UpdateMachineDetailSvrController.getMachineSerials';
import updateEsr from '@salesforce/apex/AM_UpdateMachineDetailSvrController.updateEsr';
import TYPE_VALUE from '@salesforce/schema/UE_and_MP_Service_Report__c.Type__c';
import MODEL_VALUE from '@salesforce/schema/UE_and_MP_Service_Report__c.Model__c';
import SERIAL_NUMBER_VALUE from '@salesforce/schema/UE_and_MP_Service_Report__c.Serial_Number__c';

const FIELDS = [ MODEL_VALUE, TYPE_VALUE, SERIAL_NUMBER_VALUE, 'UE_and_MP_Service_Report__c.Service_Visit_Report__r.Case__r.AccountId', 'UE_and_MP_Service_Report__c.Service_Visit_Report__r.Case__r.Plant__c'];

export default class Am_UpdateMachineDetailSvr extends LightningElement {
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

    esrRecord = {}

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS})
    wiredData(result) {
        this.wiredResult = result;
        const { data, error } = result;
        if(data){
            // console.log('data : ', JSON.stringify(data));
            this.machineType = data.fields.Type__c.value
            this.machineModel = data.fields.Model__c.value
            this.machineSerialNo = data.fields.Serial_Number__c.value
            this.accountId = data.fields.Service_Visit_Report__r.value.fields.Case__r.value.fields.AccountId.value
            this.plantId = data.fields.Service_Visit_Report__r.value.fields.Case__r.value.fields.Plant__c.value
            this.esrRecord = {
                ...this.esrRecord,
                'Type__c' : '',
                'Model__c' : '',
                'Serial_Number__c' : ''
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
    
        // Update the esrRecord with the new value
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;
    
        this.esrRecord = {
            ...this.esrRecord,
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
    
        this.esrRecord = {
            ...this.esrRecord,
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
        this.esrRecord = {
            ...this.esrRecord,
            [fieldName]: fieldValue
        };
    }

    handleSave(){
        // console.log('case'+JSON.stringify(this.esrRecord));
        let sMessage = '';
        
        if (this.esrRecord.Type__c !== '' && this.esrRecord.Model__c !== '' && this.esrRecord.Serial_Number__c !== '') {
            this.esrRecord = {
                ... this.esrRecord,
                Id : this.recordId
            };

            updateEsr({esrRecord : this.esrRecord})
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