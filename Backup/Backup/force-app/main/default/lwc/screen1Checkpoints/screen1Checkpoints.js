import { LightningElement, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation'
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Screen1Checkpoints extends NavigationMixin(LightningElement) {
    @api recordId
    @api ueMeRecords
    @api customRecords
    @track customSettingsRecords = []
    @track checkpointRecords = []
    @track isLoading = true
    @track displayFooter = false;
    fileUploadButtonRow = [2,4,5,6,7,8,9,13,14,15,17,18,19,20,21,22,23,24,27,30,31,33,35,40,41,42,43,45,48];

    connectedCallback(){
        this.customSettingsRecords = this.customRecords.map(obj => ({ ...obj }));
        this.customSettingsRecords.forEach((obj, index) => {
            obj.idleLoad = false;
            obj.stopCondition = false;
            obj.driveArrangement = false;
            obj.others = false;
            obj.showFileUploadButton = false;
            if(index === 0){
                obj.idleLoad = true;
            }
            else if(index === 18){
                obj.stopCondition = true;
            }
            else if(index === 34){
                obj.driveArrangement = true;
            }
            else if(index === 49){
                obj.others = true;
            }

            if(this.fileUploadButtonRow.includes(index+1)){
                obj.showFileUploadButton = true
            }

            let row = index+1;
            // console.log(row);
            let statusLabel = 'CP_' + row + '_Status__c';
            let remarksLabel = 'CP_' + row + '_Remarks__c';
            // console.log(statusLabel);
            obj.Status__c = this.ueMeRecords[statusLabel];
            obj.Remarks__c = this.ueMeRecords[remarksLabel];
            // console.log('Obj : ' + JSON.stringify(obj));
            this.checkpointRecords.push(obj);
        });
        this.isLoading = false
    }

    handleInputChange(event){
        let rowNo = Number(event.target.dataset.rowindx) + 1
        this.displayFooter = true;

        const custEvent = new CustomEvent(
            'change', {
                detail: {
                    rowNo : Number(event.target.dataset.rowindx) + 1,
                    colName : event.target.dataset.colname,
                    statusLabel : 'CP_' + rowNo + '_Status__c',
                    remarksLabel : 'CP_' + rowNo + '_Remarks__c',
                    statusValue : event.target.checked,
                    remarksValue : event.target.value
                }
            }
        );
        this.dispatchEvent(custEvent);
    }

    handleSave(){
        this.isLoading = true;
        const custEvent = new CustomEvent(
            'save', {
                detail: {
                    action : 'save'
                }
            }
        );
        this.dispatchEvent(custEvent);
        setTimeout(() => {
            this.isLoading = false
            this.displayFooter = false;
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