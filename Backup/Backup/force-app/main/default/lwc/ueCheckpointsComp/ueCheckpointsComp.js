import { LightningElement, api, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getRecTypeAndCustomRecords from '@salesforce/apex/UeCheckpointsController.getRecTypeAndCustomRecords';
import updateUeMpRecord from '@salesforce/apex/UeCheckpointsController.updateUeMpRecord';


export default class UeCheckpointsComp extends LightningElement {
    // @api recordId; // Public property to receive the record ID

    // connectedCallback() {
    //     console.log('Record ID in Parent Component:', this.recordId);
    // }
    recordId;
    recordTypeName
    error
    customSettingsRecords
    ueMeRecords
    @track fieldsToUpdate = {}
    @track isLoading = true;
    @track displayFooter = false

    isJawCruher = false;
    isConeAvc = false;
    isAvcSandmaster = false;
    isConeQmPm = false;
    isQmPmInterlocking = false;
    isVsi = false;
    isFeeder = false;
    isScreen1 = false;
    isSandWasher = false;
    isEcoWash = false;
    isProWash = false;


    @wire(CurrentPageReference) pageRef;

    connectedCallback() {
        this.recordId = this.pageRef.attributes.recordId;
        this.fieldsToUpdate.Id = this.recordId;
    }

    @wire(getRecTypeAndCustomRecords, {recordId: '$recordId'})
    wiredData({ error, data }) {
        if(data){
            if(data.isSuccess === true) {
                this.recordTypeName = data.messageList[0];
                this.customSettingsRecords = data.resultList.map(obj => ({ ...obj }));
                this.ueMeRecords = data.result;
                // console.log('this.ueMeRecords from parent : ' + JSON.stringify(this.ueMeRecords));
                this.error = undefined;
                // })
                if(this.recordTypeName === 'Jaw_Crusher'){
                    this.isJawCruher = true
                }
                else if(this.recordTypeName === 'Cone_AVC_Sand_Master'){
                    this.isConeAvc = true
                }
                else if(this.recordTypeName === 'AVC_Sand_Master_Interlocking'){
                    this.isAvcSandmaster = true
                }
                else if(this.recordTypeName === 'CONE_QM_PM'){
                    this.isConeQmPm = true;
                }
                else if(this.recordTypeName === 'QM_PM_Interlocking'){
                    this.isQmPmInterlocking = true;
                }
                else if(this.recordTypeName === 'VSI'){
                    this.isVsi = true;
                }
                else if(this.recordTypeName === 'Feeder'){
                    this.isFeeder = true;
                }
                else if(this.recordTypeName === 'Screen_1'){
                    this.isScreen1 = true;
                }
                else if(this.recordTypeName === 'Sand_Washer'){
                    this.isSandWasher = true;
                }
                else if(this.recordTypeName === 'Ecowash'){
                    this.isEcoWash = true;
                }
                else if(this.recordTypeName === 'Prowash'){
                    this.isProWash = true;
                }
                
            } else if (error) {
                console.log(JSON.stringify(error));
                this.recordTypeName = '';
                this.error = error;
            }
        }
        this.isLoading = false
    }

    handleOnchange(event){
        this.displayFooter = true
        // console.log('Onchange : ' + JSON.stringify(event.detail));
        if(event.detail.colName === 'Status'){
            this.fieldsToUpdate[event.detail.statusLabel] = event.detail.statusValue;
        }
        else if(event.detail.colName === 'StatusRlc'){
            this.fieldsToUpdate[event.detail.statusRlcLabel] = event.detail.statusRlcValue;
        }
        else if(event.detail.colName === 'Remarks'){
            this.fieldsToUpdate[event.detail.remarksLabel] = event.detail.remarksValue;
        }
        // console.log('this.fieldsToUpdate : ' + JSON.stringify(this.fieldsToUpdate));
    }

    handleOnsave(){
        this.isLoading = true;
        let sMessage = '';
        updateUeMpRecord({updatedDetails : this.fieldsToUpdate})
        .then(() => {
            this.fieldsToUpdate = {};
            this.fieldsToUpdate.Id = this.recordId;
            sMessage = 'Record have been updated successfuly';
            this.showToastNotification('Success!', sMessage, 'success');
            // refreshApex(this.checkpointRecords);
            this.isLoading = false;
            this.displayFooter = false;
            // console.log('fieldsToUpdate : ' + JSON.stringify(this.fieldsToUpdate));
        })
        .catch(error => {
            this.fieldsToUpdate = {};
            this.fieldsToUpdate.Id = this.recordId;
            this.isLoading = false;
            console.log('@Sfdcfamily error =======> ' + JSON.stringify(error));
            sMessage = error.body.message;
            this.showToastNotification('Error!', sMessage, 'error');
        });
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