import { LightningElement, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation'
import { ShowToastEvent } from 'lightning/platformShowToastEvent';


export default class ConeAVCandSandMasterCheckpoints extends NavigationMixin(LightningElement) {
    @api recordId
    @api ueMeRecords
    @api customRecords
    @track customSettingsRecords = []
    @track checkpointRecords = []
    @track isLoading = true
    @track displayFooter = false;

    fileUploadButtonRow = [1,3,4,5,6,7,9,10,12,14,16,22,23,27,30,31,32,35,36,37,38,39,40,42,43,52,53,54,56,59,61];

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
            else if(index === 25){
                obj.stopCondition = true;
            }
            else if(index === 45){
                obj.driveArrangement = true;
            }
            else if(index === 60){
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
        this.isLoading = false;
        // console.log('customSettingsRecords : ' + JSON.stringify(this.customSettingsRecords));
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