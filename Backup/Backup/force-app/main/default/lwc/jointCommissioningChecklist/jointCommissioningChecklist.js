import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getRecTypeAndCustomSettingsRecords from '@salesforce/apex/JcChecklistController.getRecTypeAndCustomSettingsRecords';
import updateJcRecord from '@salesforce/apex/JcChecklistController.updateJcRecord';

export default class JointCommissioningChecklist extends LightningElement {
    recordId;
    recordTypeName
    error
    customSettingsRecords
    jcRecord
    checklistRecords = []
    compHeaderName = '';
    compTitle = '';
    colSpan = 9;
    isSecondaryOrTertiary = false;
    @track fieldsToUpdate = {}
    @track isLoading = true;
    @track displayFooter = false

    @wire(CurrentPageReference) pageRef;

    connectedCallback() {
        this.recordId = this.pageRef.attributes.recordId;
        this.fieldsToUpdate.Id = this.recordId;
    }

    @wire(getRecTypeAndCustomSettingsRecords, {recordId: '$recordId'})
    wiredData({ error, data }) {
        if(data){
            if(data.isSuccess === true) {
                this.recordTypeName = data.messageList[0];
                this.customSettingsRecords = data.resultList.map(obj => ({ ...obj }));
                this.jcRecord = data.result;
                // console.log('this.ueMeRecords from parent : ' + JSON.stringify(this.ueMeRecords));
                this.error = undefined;

                this.customSettingsRecords.forEach((obj, index) => {
                    let row = index+1;
                    // console.log(row);
                    let peObservationApi = 'PE_Observation_' + row + '__c';
                    let seQeObservationApi = 'SE_and_QE_Observation_' + row + '__c';
                    let remarksApi = 'Remarks_' + row + '__c';
                    // console.log(statusLabel);
                    obj.PeObservation= this.jcRecord[peObservationApi];
                    obj.SeQeObservation = this.jcRecord[seQeObservationApi];
                    obj.Remarks = this.jcRecord[remarksApi];
                    // console.log('Obj : ' + JSON.stringify(obj));
                    this.checklistRecords.push(obj);
                });

                if(this.recordTypeName === 'Primary_Station'){
                    this.compHeaderName = 'Primary Station Checklist';
                    this.compTitle = "PRIMARY STATION ( Steel Tunnel/Sec Hopper/ Grizzly Feeder/Jaw)";
                    this.isSecondaryOrTertiary = false;
                    this.colSpan = 9;
                }
                else if(this.recordTypeName === 'Secondary_Station'){
                    this.compHeaderName = 'Secondary Station Checklist';
                    this.compTitle = 'SECONDARY STATION ( Cone + Screen )';
                    this.isSecondaryOrTertiary = true;
                    this.colSpan = 10;
                    
                }
                else if(this.recordTypeName === 'Tertiary_Station'){
                    this.compHeaderName = 'Tertiary Station Checklist';
                    this.compTitle = 'TERTIARY STATION ( VSI + Screen )';
                    this.isSecondaryOrTertiary = true;
                    this.colSpan = 10;
                }
            } else if (error) {
                console.log(JSON.stringify(error));
                this.recordTypeName = '';
                this.error = error;
            }
            this.isLoading = false
        }
    }

    handleInputChange(event){
        let rowNo = Number(event.target.dataset.rowindx) + 1
        this.displayFooter = true;
        let peObservationApi = 'PE_Observation_' + rowNo + '__c';
        let seQeObservationApi = 'SE_and_QE_Observation_' + rowNo + '__c';
        let remarksApi = 'Remarks_' + rowNo + '__c';

        if(event.target.dataset.colname === 'PE Observation'){
            this.fieldsToUpdate[peObservationApi] = event.target.value;
        }
        else if(event.target.dataset.colname === 'SE QE Observation'){
            this.fieldsToUpdate[seQeObservationApi] = event.target.value;
        }
        else if(event.target.dataset.colname === 'Remarks'){
            this.fieldsToUpdate[remarksApi] = event.target.value;
        }
        // console.log('this.fieldsToUpdate : ' + JSON.stringify(this.fieldsToUpdate));
    }

    handleSave(){
        this.isLoading = true;
        let sMessage = '';
        updateJcRecord({updatedDetails : this.fieldsToUpdate})
        .then((data) => {
            if(data){
                if(data.isSuccess === true){
                    this.fieldsToUpdate = {};
                    this.fieldsToUpdate.Id = this.recordId;
                    sMessage = 'Record have been updated successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                    // refreshApex(this.checkpointRecords);
                    this.isLoading = false;
                    this.displayFooter = false;
                    // console.log('fieldsToUpdate : ' + JSON.stringify(this.fieldsToUpdate));
                }
                else{
                    this.fieldsToUpdate = {};
                    this.fieldsToUpdate.Id = this.recordId;
                    this.isLoading = false;
                    console.log('@Sfdcfamily error =======> ' + JSON.stringify(data.errorMsg));
                    sMessage = data.errorMsg;
                    this.showToastNotification('Error!', sMessage, 'error');
                }
            }
        })
        setTimeout(() => {
            window.location.reload();
        }, 2000);
    }

    handleCancel(){
        window.location.reload();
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