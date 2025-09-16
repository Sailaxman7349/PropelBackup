import { LightningElement, api, track } from 'lwc';
import getAssetsByAccountId from '@salesforce/apex/AM_CaseActionController.getAssetsByAccountId';
import getMachineTypesByAccountIdAndPlantName from '@salesforce/apex/AM_CaseActionController.getMachineTypesByAccountIdAndPlantName';
import getMachineModels from '@salesforce/apex/AM_CaseActionController.getMachineModels';
import getMachineSerials from '@salesforce/apex/AM_CaseActionController.getMachineSerials';
import getActivitySelectedMachineTypes from '@salesforce/apex/AM_CaseActivityController.getActivitySelectedMachineTypes';
import getActivityMachineModels from '@salesforce/apex/AM_CaseActivityController.getActivityMachineModels';
import getActivityMachineSerials from '@salesforce/apex/AM_CaseActivityController.getActivityMachineSerials';
import checkPlantisAmcOrOmc from '@salesforce/apex/AM_CaseActionController.checkPlantisAmcOrOmc';
import caseRecordDML from '@salesforce/apex/AM_CaseActionController.caseRecordDML';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import ComplaintTemplate from './am_ComplaintCreationPage.html';
import ActivityTemplate from './am_ActivityCreationPage.html';

export default class AM_ComplaintCreationPage extends LightningElement {
    @track assetOptions = [];
    @track machineTypeOptions = [];
    @track machineModelOptions = [];
    @track machineSerialOptions = [];
    @track selectedAsset;
    @track selectedMachineType;
    @track selectedMachineModel;
    @track selectedMachineSerial;
    @track selectedMachineTypes = [];
    @track selectedMachineModels = [];
    @track selectedMachineSerials = [];
    @track accountId;
    @track plantName;
    @track machineType;
    @track machineModel;

    @api objectApiName;
    @api recordTypeId;
    @api recordTypeName;
    isStructural = false;
    caseRecord = {};
    @track isComplaint = false;
    @track isActivity = false;
    @track recordTypeLabel;
    @track templateName= 'ComplaintTemplate';
    @track isCampaign = false;
    
    
    
    connectedCallback() {
        this.caseRecord = {
            Call_Type__c: this.recordTypeName,
            RecordTypeId: this.recordTypeId,
            Case_Stage__c: 'Case Registration'
        };
        console.log(this.objectApiName);
        console.log(this.recordTypeId);
        console.log(this.recordTypeName);
        if (this.recordTypeName === 'Complaint') {
            this.isComplaint = true;
            this.isActivity = false;
            this.recordTypeLabel = 'Complaint';
            this.templateName = 'ComplaintTemplate';
        } else if (this.recordTypeName === 'Activity') {
            this.isComplaint = false;
            this.isActivity = true;
            this.recordTypeLabel = 'Activity';
            this.templateName = 'ActivityTemplate';
        }
        console.log('isComplaint:', this.isComplaint);
        console.log('isActivity:', this.isActivity);
    }

    render() {
        return this.templateName === 'ComplaintTemplate' ? ComplaintTemplate : ActivityTemplate;
      }

    handleAccountChange(event) {
        this.accountId = event.detail.value;
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;

        // Update the fieldValues object with the new value
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };
        if (this.isComplaint) {
        if (this.accountId) {
            this.fetchAssets(this.accountId);
            this.fetchMachineTypes(this.accountId, this.plantName)
            this.fetchMachineModels(this.accountId, this.plantName, this.machineType);
            this.fetchMachineSerials(this.accountId, this.plantName, this.machineType, this.machineModel);
        }
        }else if(this.isActivity){
            if (this.accountId) {
            this.fetchAssets(this.accountId);
            this.fetchMachineTypes(this.accountId, this.plantName)
            this.fetchMachineModels(this.accountId, this.plantName, this.selectedMachineTypes);
            this.fetchMachineSerials(this.accountId, this.plantName, this.selectedMachineTypes, this.selectedMachineModels);
        }
    }
    }

    handleAssetChange(event) {
        this.plantName = event.detail.value;
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;

        // Update the fieldValues object with the new value
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };
        if(this.isComplaint) {
        if (this.accountId && this.plantName) {
            this.fetchAssets(this.accountId);
            this.fetchMachineTypes(this.accountId, this.plantName)
            this.fetchMachineModels(this.accountId, this.plantName, this.machineType);
            this.fetchMachineSerials(this.accountId, this.plantName, this.machineType, this.machineModel);
        }
        }
       else if(this.isActivity){
        if (this.accountId && this.plantName) {
            this.fetchAssets(this.accountId);
            this.fetchMachineTypes(this.accountId, this.plantName)
            this.fetchMachineModels(this.accountId, this.plantName, this.selectedMachineTypes);
            this.fetchMachineSerials(this.accountId, this.plantName, this.selectedMachineTypes, this.selectedMachineModels);
        }
    }
    }

    handleMachineTypeChange(event) {
        if (this.isComplaint) {
            this.machineType = event.detail.value;
        } else if (this.isActivity) {
            this.selectedMachineTypes = event.detail.value;
        }
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;

        // Update the fieldValues object with the new value
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };
        if (this.isComplaint) {
            if (this.accountId && this.plantName && this.machineType) {
                this.fetchAssets(this.accountId);
                this.fetchMachineTypes(this.accountId, this.plantName)
                this.fetchMachineModels(this.accountId, this.plantName, this.machineType);
                this.fetchMachineSerials(this.accountId, this.plantName, this.machineType, this.machineModel);
            }
        } else if (this.isActivity) {
            if (this.accountId && this.plantName && this.selectedMachineTypes) {
                this.fetchAssets(this.accountId);
                this.fetchMachineTypes(this.accountId, this.plantName)
                this.fetchMachineModels(this.accountId, this.plantName, this.selectedMachineTypes);
                this.fetchMachineSerials(this.accountId, this.plantName, this.selectedMachineTypes, this.selectedMachineModels);
            }
        }
    }

    handleMachineModelChange(event) {
        if (this.isComplaint) {
            this.machineModel = event.detail.value;
        } else if (this.isActivity) {
            this.selectedMachineModels = event.detail.value;
        }
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;

        // Update the fieldValues object with the new value
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };
        this.machineModel = event.detail.value;
        if (this.isComplaint) {
            if (this.accountId && this.plantName && this.machineType && this.machineModel) {
                this.fetchAssets(this.accountId);
                this.fetchMachineTypes(this.accountId, this.plantName)
                this.fetchMachineModels(this.accountId, this.plantName, this.machineType);
                this.fetchMachineSerials(this.accountId, this.plantName, this.machineType, this.machineModel);
            }
        } else if (this.isActivity) {
            if (this.accountId && this.plantName && this.selectedMachineTypes) {
                this.fetchAssets(this.accountId);
                this.fetchMachineTypes(this.accountId, this.plantName)
                this.fetchMachineModels(this.accountId, this.plantName, this.selectedMachineTypes);
                this.fetchMachineSerials(this.accountId, this.plantName, this.selectedMachineTypes, this.selectedMachineModels);
            }
        }
    }

    handleMachineSerialChange(event) {
        if (this.isComplaint) {
            this.selectedMachineSerial = event.detail.value;
        } else if (this.isActivity) {
            this.selectedMachineSerials = event.detail.value;
        }
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;

        // Update the fieldValues object with the new value
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };
        //this.selectedMachineSerial = event.detail.value;
    }

    fetchAssets(accountId) {
        getAssetsByAccountId({ accountId: String(accountId) })
            .then(result => {
                console.log(JSON.stringify(result));
                this.assetOptions = result.map(asset => ({
                    label: asset.label,
                    value: asset.value
                }));
            })
            .catch(error => {
                // Handle error
                console.error('Error fetching assets', error);
            });
    }
    fetchMachineTypes(accountId, plantName) {
        if (this.recordTypeName === 'Complaint') {
            getMachineTypesByAccountIdAndPlantName({ accountId: String(accountId), plantName: String(plantName) })
                .then(result => {
                    console.log('result' + JSON.stringify(result));
                    this.machineTypeOptions = result.map(machineType => ({
                        label: machineType.label,
                        value: machineType.value
                    }));
                })
                .catch(error => {
                    console.error('Error fetching machine types', error);
                });
        }
        else if (this.recordTypeName === 'Activity') {
            getActivitySelectedMachineTypes({ accountId: String(accountId), plantName: String(plantName)})
                .then(result => {
                    console.log('result' + JSON.stringify(result));
                    this.machineTypeOptions = result.map(machineType => ({
                        label: machineType.label,
                        value: machineType.value
                    }));
                    console.log('MachineTypeOptions', JSON.stringify(this.machineTypeOptions));
                })
                .catch(error => {
                    console.error('Error fetching machine types', error);
                });
        }
    }
    fetchMachineModels(accountId, plantName, machineType) {
        if (this.recordTypeName === 'Complaint') {
            getMachineModels({ accountId: String(accountId), plantName: String(plantName), machineType: String(machineType) })
                .then(result => {
                    this.machineModelOptions = result.map(machineModel => ({
                        label: machineModel.label,
                        value: machineModel.value
                    }));
                })
                .catch(error => {
                    console.error('Error fetching machine models', error);
                });
        } else if (this.recordTypeName === 'Activity') {
            getActivityMachineModels({
                accountId: String(accountId),
                plantName: String(plantName),
                selectedMachineTypes: this.selectedMachineTypes
            })
                .then(result => {
                    this.machineModelOptions = result.map(machineModel => ({
                        label: machineModel.label,
                        value: machineModel.value
                    }));
                })
                .catch(error => {
                    console.error('Error fetching machine models', error);
                });
        }
    }
    fetchMachineSerials(accountId, plantName, machineType, machineModel) {
        if (this.recordTypeName === 'Complaint') {
            console.log('inside fetchMachineSerials');
            console.log('accountId: '+accountId);
            console.log('plantName: '+plantName);
            console.log('machineType: '+machineType);
            console.log('machineModel: '+machineModel);
            getMachineSerials({ accountId: String(accountId), plantName: String(plantName), machineType: String(machineType), machineModel: String(machineModel) })
                .then(result => {
                    this.machineSerialOptions = result.map(machineSerial => ({
                        label: machineSerial.label,
                        value: machineSerial.value
                    }));
                })
                .catch(error => {
                    console.error('Error fetching machine serials', error);
                });
        } else if (this.recordTypeName === 'Activity') {
            getActivityMachineSerials({
                accountId: String(accountId),
                plantName: String(plantName),
                selectedMachineTypes: this.selectedMachineTypes,
                selectedMachineModels: this.selectedMachineModels 
            })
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
    }
    handleRunningHoursChange(event) {
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;
        // Update the fieldValues object with the new value
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };

    }
    handleInputChange(event) {
        console.log('Inside Handleinputchange');
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;
        if (this.recordTypeLabel = 'Complaint') {
            if (fieldName == 'Complaint_In__c' && fieldValue == 'Structural') {
                this.isStructural = true;
            } else if (fieldName == 'Complaint_In__c' && fieldValue == 'Equipment') {
                this.isStructural = false;
            }
        }
        if (this.recordTypeLabel = 'Activity') {
            if (fieldName == 'Activity_Description__c' && fieldValue == 'Campaign') {
                this.isCampaign = true;
            }
        }
        // Update the fieldValues object with the new value
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };
    }
    handleSave() {
        var check = true;
        if(this.recordTypeName === 'Activity'){
            if (!this.caseRecord.Plant__c || !this.caseRecord.AccountId || !this.caseRecord.Activity_Description__c) {
                let missingFields = [];
                
                if (!this.caseRecord.Plant__c) {
                    missingFields.push('Plant');
                }
                if (!this.caseRecord.AccountId) {
                    missingFields.push('Account');
                }
                if (!this.caseRecord.Activity_Description__c) {
                    missingFields.push('Activity Description');
                }
            
                this.showToastNotification('Error!', `Please select the following fields: ${missingFields.join(', ')}.`, 'error');
                return;
            }
            if(this.recordTypeName === 'Activity'){
            if(this.caseRecord.Activity_Description__c == 'Daily Plant Performance Monitoring'
                       				|| this.caseRecord.Activity_Description__c == 'Spare Material Request' || this.caseRecord.Activity_Description__c == 'Spare Consumption Request'){
                                        console.log('this.caseRecord.Activity_Description__c'+this.caseRecord.Activity_Description__c);
                    checkPlantisAmcOrOmc({plantId : this.plantName})
                .then(result => {
                    if(result == false){
                        this.showToastNotification('Error!', 'Plant is Not AMC/OMC', 'error');
                        check = false;
                        return;
                    }
                })
            }
            }
             

            if (this.isCampaign) {
                const startDate = new Date(this.caseRecord.Campaign_Start_Date__c);
                const endDate = new Date(this.caseRecord.Campaign_End_Date__c);
    
                const differenceInTime = endDate - startDate;
                const differenceInDays = differenceInTime / (1000 * 3600 * 24);
    
                if (differenceInDays > 13) {
                    this.showToastNotification('Error!', 'The campaign duration cannot exceed 14 days.', 'error');
                    return;
                }
            }
        }
        if(this.recordTypeName === 'Complaint'){
            if (!this.caseRecord.Plant__c || !this.caseRecord.AccountId) {
                let missingFields = [];
                
                if (!this.caseRecord.Plant__c) {
                    missingFields.push('Plant');
                }
                if (!this.caseRecord.AccountId) {
                    missingFields.push('Account');
                }            
                this.showToastNotification('Error!', `Please select the following fields: ${missingFields.join(', ')}.`, 'error');
                return;
            }
        }
            if(this.recordTypeName === 'Activity'){
        this.caseRecord.Machine_Type_Name__c = this.selectedMachineTypes.join(',');
        this.caseRecord.Machine_Model_Name__c = this.selectedMachineModels.join(',');
        this.caseRecord.Machine_Serial_Number__c = this.selectedMachineSerials.join(',');
        }
        console.log('Case' + JSON.stringify(this.caseRecord));
        setTimeout(() => {
            if(check == true){
                caseRecordDML({ cs: this.caseRecord, isInsert: true, isUpdate: false }).then(result => {
            console.log('result' + JSON.stringify(result));

            if (result.isSuccess) {
                var sMessage = 'Case has been Created successfully';
                this.showToastNotification('Success!', sMessage, 'success');
                console.log('result.result.Id' + result.result.Id);
                const recordDetails = {
                    id: result.result.Id,
                };
                const recordSave = new CustomEvent('save', {
                    detail: recordDetails
                });
                this.dispatchEvent(recordSave);
            } else {
                var sMessage = 'Some Error Occured, Please Contact your Administratror';
               // this.showToastNotification('Error!', sMessage, 'error');
                const cancelEvent = new CustomEvent('cancel', {
                });
                this.dispatchEvent(cancelEvent);
            }
        })
            .catch(error => {
                this.showToastNotification('Error!', error.body.message, 'error');
                console.log('error' + JSON.stringify(error));

            })
            }
            
        }, 2000);
        
    }
    handleCancelClick() {
        const cancelEvent = new CustomEvent('cancel', {
        });
        this.dispatchEvent(cancelEvent);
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