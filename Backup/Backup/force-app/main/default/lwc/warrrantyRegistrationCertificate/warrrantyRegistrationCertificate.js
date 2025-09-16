import { LightningElement, wire, api } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import fetchDescriptionFromCustomSettings from '@salesforce/apex/wrcController.fetchDescriptionFromCustomSettings';
import getWarrantyRegistrationData from '@salesforce/apex/wrcController.getWarrantyRegistrationData';
import Warranty_Registration_Certificate__c_RECORDTYPEId from '@salesforce/schema/Warranty_Registration_Certificate__c.RecordType.Id'
import Warranty_Registration_Certificate__c_RECORDTYPENAME from '@salesforce/schema/Warranty_Registration_Certificate__c.RecordType.Name'
import updateWrc from '@salesforce/apex/wrcController.updateWrc';
import formFactorPropertyName from '@salesforce/client/formFactor';


const _FIELDS = [Warranty_Registration_Certificate__c_RECORDTYPEId,Warranty_Registration_Certificate__c_RECORDTYPENAME];



export default class WarrrantyRegistrationCertificate extends LightningElement {

    wrc ={}
    recordTypeName;
    @api recordId;
    equipmentColumn = [];
    equipmentData =[]
    showActions = false 
    data = [];
    initialWidthTableOne;
    initialWidthTableTwo;
    initialWidthTableThree;

    columns = []; 

 
    @wire(getRecord, { recordId: '$recordId', fields: _FIELDS })
    wiredRecord ({data, error} ) {
        if(data){
            
            this.recordTypeName = data.fields.RecordType.value.fields.Name.value.replace(/"/g, '');
             console.log(this.recordTypeName);
             this.equipmentColumn = [
                { label: 'SL.No', fieldName: 'SL_No__c', type: 'text',initialWidth : this.initialWidthTableOne ,wrapText:true },
                { label: `EQUIPMENT: ${this.recordTypeName}`, fieldName: 'Description__c', type: 'text' ,initialWidth : this.initialWidthTableTwo , wrapText:true},
                {
                    label: 'Status', fieldName: 'value', type: 'boolean', type: 'CHECKBOX',wrapText:true, initialWidth : this.initialWidthTableThree ,
                    typeAttributes: {
                        value: { fieldName: 'value' },
                        recordId: null,
                        column: { fieldName: 'Field_Api_Name__c' },
                        isDisabled: false
                    }
                },
            ];
            fetchDescriptionFromCustomSettings({recordTypeName : this.recordTypeName})
                .then(customdata => {
                    getWarrantyRegistrationData({recordId : this.recordId})
                .then(data => {
                    console.log('data'+JSON.stringify(data));
                    
                    this.data = [
                        { label: 'Warranty Certificate Received', apiName: 'WRC_Status_1__c', SL_No__c : 1 },
                        { label: 'Operation & Maintenance Manual Received', apiName: 'WRC_Status_2__c', SL_No__c : 2 },
                        { label: 'Delivery Date as Promised', apiName: 'WRC_Status_3__c', SL_No__c : 3 },
                        { label: 'Installation & Commissioning Performance', apiName: 'WRC_Status_4__c', SL_No__c : 4 },
                        { label: 'Response to Meet Requirement', apiName: 'WRC_Status_5__c', SL_No__c : 5 },
                        { label: 'Critical Operation and Maintenance Points Explained', apiName: 'WRC_Status_6__c', SL_No__c : 6 },
                        { label: 'Safety Precautions Explained', apiName: 'WRC_Status_7__c', SL_No__c : 7 },
                        { label: 'Generally Satisfied with All Management Contacts', apiName: 'WRC_Status_8__c', SL_No__c : 8 }
                    ].map(item => ({
                        ...item,
                        value: data[item.apiName]
                    }));
                    
                    this.equipmentData = customdata.map(item => ({
                        ...item,
                        value: data[item.Field_Api_Name__c]
                    }));
                    
                })
                .catch(error => {
                    console.log(error);
                    
                });
                    
                })
                .catch(error => {
                    console.log(error);
                    
                });

    
        }
        if(error){
            console.log('error occured');
        }
    }

    booleanChanged(event) {
        let columnName = event.detail.value.column;
        
        let value = Boolean(event.detail.value.value);
        this.wrc ={
            "Id" : this.recordId,
            ... this.wrc,
            [columnName]: value
        }

        console.log('WRC values'+JSON.stringify(this.wrc));
        this.showActions = true;
    }


    handleCancel(){
        window.location.reload();
    }

    handleOnsave(){
        updateWrc({wrc : this.wrc})
                .then(data => {
                    console.log('HI');
                    
                    var sMessage = 'Record have been updated successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                    window.location.reload();
                })
                .catch(error => {
                    console.log('Error'+JSON.stringify(error));
                    
                    var sMessage = error.body.message;
                    this.showToastNotification('Error!', sMessage, 'error');   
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
    connectedCallback(){
        if(formFactorPropertyName == 'Large'){
            this.initialWidthTableOne = 44;
            this.initialWidthTableTwo = 480;
            this.initialWidthTableThree = 300;

        }else if(formFactorPropertyName == 'Small'){
            this.initialWidthTableOne = 40;
            this.initialWidthTableTwo = 330;
            this.initialWidthTableThree = 40;
        }
        this.columns=[
            { label: 'SL.No', fieldName: 'SL_No__c', type: 'text',initialWidth : this.initialWidthTableOne,wrapText:true},
            { label: 'Main Information ', fieldName: 'label', type: 'text',initialWidth : this.initialWidthTableTwo,wrapText:true},
            {
                label: 'Status', fieldName: 'value', type: 'boolean', type: 'CHECKBOX',initialWidth : this.initialWidthTableThree , wrapText:true,
                typeAttributes: {
                    value:{ fieldName: 'value' },
                    recordId: null,
                    column: { fieldName: 'apiName' },
                    isDisabled: false
                }
            },
        ];    
    }

}