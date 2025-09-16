import { LightningElement,track,api,wire } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import LWCStyles from "@salesforce/resourceUrl/LWCStyles";
import { loadStyle } from "lightning/platformResourceLoader"; 
import getAssetsByAccountId from '@salesforce/apex/AM_CaseActionController.getAssetsByAccountId';
import getMachineTypesByAccountIdAndPlantName from '@salesforce/apex/AM_CaseActionController.getMachineTypesByAccountIdAndPlantName';
import getMachineModels from '@salesforce/apex/AM_CaseActionController.getMachineModels';
import getMachineSerials from '@salesforce/apex/AM_CaseActionController.getMachineSerials';
import caseRecordDML from '@salesforce/apex/AM_CaseActionController.caseRecordDML';
import getActivitySelectedMachineTypes from '@salesforce/apex/AM_CaseActivityController.getActivitySelectedMachineTypes';
import getActivityMachineModels from '@salesforce/apex/AM_CaseActivityController.getActivityMachineModels';
import getActivityMachineSerials from '@salesforce/apex/AM_CaseActivityController.getActivityMachineSerials';
import getContactsByAccount from '@salesforce/apex/AM_CaseActivityController.getContactsByAccount';
import CASE_RECORD_TYPE_ID from '@salesforce/schema/Case.RecordTypeId';
import CASE_RECORD_TYPE_NAME from '@salesforce/schema/Case.RecordType.Name';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import ComplaintTemplate from './am_updatePlantDetailsCase.html';
import ActivityTemplate from './am_updateActivityPlantDetails.html';
const FIELDS = ['Case.AccountId','Case.ContactId','Case.Plant__r.Name','Case.Machine_Type_Name__c', 'Case.Machine_Model_Name__c','Case.Machine_Serial_Number__c', CASE_RECORD_TYPE_ID,CASE_RECORD_TYPE_NAME];

export default class Am_updatePlantDetailsCase extends NavigationMixin(LightningElement) {
    @api recordId;
    objectAPIName = 'Case';
    accountId;
    contactId;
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
    plantName;
    @track machineType;
    @track machineModel;
    @track machineSerialNo;
    @track recordTypeId;
    @track isActivity = false;
    @track isComplaint = false;
    @track templateName= 'ComplaintTemplate';
    @track contactOptions = [];
    @track noContacts = false;
    recordTypeName;
    recordTypeName1;
    caseRecord = {}

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS})
    wiredRecord({ error, data }) {
        if (data) {
            let plantName = null;
            this.recordTypeId = data.fields.RecordTypeId.value;
            console.log('RecordTypeId:',this.recordTypeId);
            this.recordTypeName = data.fields.RecordType.value.fields.Name.value.replace(/"/g, '');
            console.log('recordTypeName:',this.recordTypeName);
           
            if(this.recordTypeName === 'Complaint'){
                this.templateName= 'ComplaintTemplate';
                this.isComplaint = true;
                this.isActivity = false;
            }
            else if(this.recordTypeName === 'Activity'){
                this.templateName= 'ActivityTemplate';
                this.isComplaint = false;
                this.isActivity = true;
            }
            console.log('isComplaint:', this.isComplaint);
            console.log('isActivity:', this.isActivity);
            if (data && data.fields && data.fields.Plant__r && data.fields.Plant__r.value && data.fields.Plant__r.value.fields) {
                plantName = data.fields.Plant__r.value.fields.Name.value;
            }
            this.plantName =data.fields.Plant__r.value.id;
            console.log('Data:', JSON.stringify(data));
            
            console.log('PlantName:',JSON.stringify(this.plantName));
            this.accountId = data.fields.AccountId.value;
            console.log('AccountID:', JSON.stringify(this.accountId));
            if (this.isComplaint) {
            this.machineType = data.fields.Machine_Type_Name__c.value
            this.machineModel = data.fields.Machine_Model_Name__c.value
            this.machineSerialNo = data.fields.Machine_Serial_Number__c.value
            }
            else if(this.isActivity){
                
                this.machineType = data.fields.Machine_Type_Name__c.value;
                console.log('Activity Machine Type', JSON.stringify(this.machineType));
                this.machineModel = data.fields.Machine_Model_Name__c.value;
                console.log('Activity Machine Model', JSON.stringify(this.machineModel));
                this.machineSerialNo = data.fields.Machine_Serial_Number__c.value;
                console.log('Activity Machine Serial', JSON.stringify(this.machineSerialNo));

                if (this.machineType && this.machineType.includes(',')) {
                    this.selectedMachineTypes = this.machineType.split(',').map(item => item.trim());
                    console.log('Activity Previous Machine Types', JSON.stringify(this.selectedMachineTypes));
                } else {
                    this.selectedMachineTypes = [this.machineType];
                    console.log('Activity Previous Machine Types', JSON.stringify(this.selectedMachineTypes));
                }
    
                if (this.machineModel && this.machineModel.includes(',')) {
                    this.selectedMachineModels = this.machineModel.split(',').map(item => item.trim());
                    console.log('Activity Previous Machine Models', JSON.stringify(this.selectedMachineModels));
                } else {
                    this.selectedMachineModels = [this.machineModel];
                    console.log('Activity Previous Machine Models', JSON.stringify(this.selectedMachineModels));
                }
    
                if (this.machineSerialNo && this.machineSerialNo.includes(',')) {
                    this.selectedMachineSerials = this.machineSerialNo.split(',').map(item => item.trim());
                    console.log('Activity Previous Machine Serials', JSON.stringify(this.selectedMachineSerials));
                } else {
                    this.selectedMachineSerials = [this.machineSerialNo];
                    console.log('Activity Previous Machine Serials', JSON.stringify(this.selectedMachineSerials));
                }
            } 
        } else if (error) {
            this.error = error;
        }
    }

    render() {
        return this.templateName === 'ComplaintTemplate' ? ComplaintTemplate : ActivityTemplate;
      }
    
    connectedCallback(){
        this.waitForRecord()
        loadStyle(this, LWCStyles);
    }
    waitForRecord() {
        console.log('executing waitForRecord');
        if (!this.recordId || this.accountId == undefined  || this.plantName == undefined) {
            setTimeout(() => {
                this.waitForRecord();
            }, 300);
        } else {
            this.fetchAssets(this.accountId);
            this.fetchMachineTypes(this.accountId,this.plantName)
            this.fetchMachineModels(this.accountId, this.plantName, this.machineType);
            if (this.isComplaint) {
            if (this.accountId) {
                this.fetchAssets(this.accountId);
                this.fetchMachineTypes(this.accountId,this.plantName)
                this.fetchMachineModels(this.accountId, this.plantName, this.machineType);
                this.fetchMachineSerials(this.accountId, this.plantName, this.machineType, this.machineModel);
            }
        }else if(this.isActivity){
            if (this.accountId) {
            this.fetchAssets(this.accountId);
            this.fetchMachineTypes(this.accountId, this.plantName)
            this.fetchMachineModels(this.accountId, this.plantName, this.selectedMachineTypes);
            this.fetchMachineSerials(this.accountId, this.plantName, this.selectedMachineTypes, this.selectedMachineModels);
            this.loadContactsByAccount(this.accountId);
        }
    }
        }
    }
    handleAccountChange(event){
        console.log('InsidehandleAccountChange');
        console.log('InsidehandleAccountChange Event:', event.detail);
        console.log('InsidehandleAccountChange Event:', event.detail.value);
        this.accountId = event.detail.recordId;
        const fieldName = event.target.fieldName;
        const fieldValue = event.detail.recordId;
        this.loadContactsByAccount(this.accountId);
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
            console.log('AccountID inside handleAccountChange',this.accountId)
            if (this.accountId) {
            this.fetchAssets(this.accountId);
            this.fetchMachineTypes(this.accountId, this.plantName)
            this.fetchMachineModels(this.accountId, this.plantName, this.selectedMachineTypes);
            this.fetchMachineSerials(this.accountId, this.plantName, this.selectedMachineTypes, this.selectedMachineModels);
        }
    }
    }
    loadContactsByAccount(accountId) {
        console.log('Inside loadContactByAccount');
        getContactsByAccount({accountId : String(accountId) })
            .then(result => {
                console.log('Result:',JSON.stringify(result));
                this.contactOptions = result.map(contact => {
                    return { label: contact.Name, value: contact.Id };
                });
                if (this.contactOptions.length === 0) {
                    this.noContacts = true;
                } else {
                    this.noContacts = false;
                }
            })
            .catch(error => {
                console.error('Error fetching contacts:', error);
                
            });
    }
    handleContactChange(event) {
        this.contactId = event.detail.recordId;
        console.log('Inside handle Contact Change:', this.contactId);
        console.log('Field Name:', event.target.fieldName);
        console.log('Field value:', event.target.value);
        console.log('Field value:', event.detail.recordId);
        const fieldName = event.target.fieldName;

        const fieldValue =event.target.value;
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };
        console.log('CaseRecord:', this.caseRecord);
    }
       
    handleAssetChange(event) {
        console.log('executing handleAssetChange');
        console.log('AccountID inside handleAssetChange',this.accountId);
        this.plantName = event.detail.value;
        console.log('Plant name Inside handle Asset Change:', this.plantName);
        const fieldName = event.target.fieldName;
            const fieldValue = event.target.value;
    
            //Update the fieldValues object with the new value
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
        console.log('executing handleMachineTypeChange');
        console.log('this.accountId',this.accountId );
        const updatedMachineTypes = event.detail.value;
    
        if (this.isComplaint) {
            this.machineType = event.detail.value;
        } else if (this.isActivity) {
            if (JSON.stringify(this.selectedMachineTypes) !== JSON.stringify(updatedMachineTypes)) {
                this.selectedMachineTypes = [...updatedMachineTypes];
                console.log('SelectedMachineTypes:', JSON.stringify(this.selectedMachineTypes));
                this.selectedMachineModels = []; 
                this.selectedMachineSerials = []; 
            }
        }
        // Update the caseRecord with the new value
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;
    
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };
       
        if (this.isComplaint) {
            console.log('this.accountId #210 --> ',this.accountId);
            if (this.accountId && this.plantName && this.machineType) {
                this.fetchAssets(this.accountId);
                this.fetchMachineTypes(this.accountId, this.plantName);
                this.fetchMachineModels(this.accountId, this.plantName, this.machineType);
                this.fetchMachineSerials(this.accountId, this.plantName, this.machineType, this.machineModel);
            }
        } else if (this.isActivity) {
            if (this.accountId && this.plantName && this.selectedMachineTypes) {
                this.fetchAssets(this.accountId);
                this.fetchMachineTypes(this.accountId, this.plantName);
                this.fetchMachineModels(this.accountId, this.plantName, this.selectedMachineTypes);
                this.fetchMachineSerials(this.accountId, this.plantName, this.selectedMachineTypes, this.selectedMachineModels);
            }
        }
    
    }
    
    handleMachineModelChange(event) {
        const updatedMachineModels = event.detail.value;
        
    
        if (this.isComplaint) {
            this.machineModel = event.detail.value;
        } else if (this.isActivity) {
            if (JSON.stringify(this.selectedMachineModels) !== JSON.stringify(updatedMachineModels)) {
                
                this.selectedMachineModels = [...updatedMachineModels];
                this.selectedMachineSerials = []; 
            }
        }
        const fieldName = event.target.fieldName;
        const fieldValue = event.target.value;
    
        this.caseRecord = {
            ...this.caseRecord,
            [fieldName]: fieldValue
        };
       
        if (this.isComplaint) {
            if (this.accountId && this.plantName && this.machineType && this.machineModel) {
                this.fetchAssets(this.accountId);
                this.fetchMachineTypes(this.accountId, this.plantName);
                this.fetchMachineModels(this.accountId, this.plantName, this.machineType);
                this.fetchMachineSerials(this.accountId, this.plantName, this.machineType, this.machineModel);
            }
        } else if (this.isActivity) {
            if (this.accountId && this.plantName && this.selectedMachineTypes && this.selectedMachineModels) {
                this.fetchAssets(this.accountId);
                this.fetchMachineTypes(this.accountId, this.plantName);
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
    }

    fetchAssets(accountId) {
        
        getAssetsByAccountId({accountId : String(accountId) })
            .then(result => {
                this.assetOptions = result.map(asset => ({
                    label: asset.label,
                    value: asset.value
                }));
            })
            .catch(error => {
                // Handle error
                console.error('Error fetching assets', JSON.stringify(error));
            });
    }
    fetchMachineTypes(accountId, plantName) {
        console.log('accountId'+accountId);
        console.log('plantName'+plantName);
        if (this.isComplaint) {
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
        else if (this.isActivity) {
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
        
        if (this.isComplaint) {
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
        } else if (this.isActivity) {          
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
       
        if (this.isComplaint) {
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
        } else if (this.isActivity) {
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
    handleCancelClick(){
        console.log('executing handleCancelClick');
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    handleSave(){
        console.log('executing handleSave');
        console.log('case'+JSON.stringify(this.caseRecord));
        if(this.isActivity) {
        this.caseRecord.Machine_Type_Name__c = this.selectedMachineTypes.join(',');
        this.caseRecord.Machine_Model_Name__c = this.selectedMachineModels.join(',');
        this.caseRecord.Machine_Serial_Number__c = this.selectedMachineSerials.join(',');
        }
        if (this.caseRecord && Object.keys(this.caseRecord).length != 0) {
            
            this.caseRecord = {
                ... this.caseRecord,
                Id : this.recordId,
                RecordTypeId : this.recordTypeId
            };
            caseRecordDML({cs : this.caseRecord,isInsert : false,isUpdate : true}).then(result => {
            
                if(result.isSuccess){
                    var sMessage = 'Case has been Updated successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                    this[NavigationMixin.Navigate]({
                                type: 'standard__recordPage',
                                attributes: {
                                recordId: this.recordId,
                                objectApiName: 'Case',
                                actionName: 'view'
                        },
                        
                    });
                    window.location.reload();
                }else{
                    var sMessage = 'Some Error Occured, Please Contact your Administratror';
                    this.showToastNotification('Error!', sMessage, 'error');
                    this[NavigationMixin.Navigate]({
                        type: 'standard__recordPage',
                        attributes: {
                        recordId: this.recordId,
                        objectApiName: 'Case',
                        actionName: 'view'
                },
            });
                }
           })
           .catch(error => {
            console.log('error'+JSON.stringify(error));
            
           })
        }else{
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                recordId: this.recordId,
                objectApiName: 'Case',
                actionName: 'view'
        },
    });
        }
        
    }
    showToastNotification(sTitle, sMessage, sVariant) {
        console.log('executing showToastNotification');
        this.dispatchEvent(
            new ShowToastEvent({
                title: sTitle,
                message: sMessage,
                variant: sVariant
            })
        );
    }
}