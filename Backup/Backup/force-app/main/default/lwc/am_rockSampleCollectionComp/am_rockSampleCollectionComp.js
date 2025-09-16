import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getRockSampleRecord from '@salesforce/apex/AM_RockSampleCollectionCompController.getRockSampleRecord';
import updateRockSampleRecord from '@salesforce/apex/AM_RockSampleCollectionCompController.updateRockSampleRecord';

export default class Am_rockSampleCollectionComp extends LightningElement {
    recordId;
    @track isLoading = true;
    @track displayFooter = false;
    @track sampleList = [];
    @track fieldsToUpdate = {};

    @wire(CurrentPageReference) pageRef;

    connectedCallback(){
        this.recordId = this.pageRef.attributes.recordId;
        this.fieldsToUpdate.Id = this.recordId;
    }

    @wire(getRockSampleRecord, {recId: '$recordId'})
    wiredData({error, data}){
        if(data){
            if(data.isSuccess === true){
                // console.log('data : ' + JSON.stringify(data.result));
                let rscrRecord = data.result;
                for (let i = 0; i < 10; i++) {
                    let obj = {};

                    let rowNo = i + 1;
                    let outputMachineLabel = 'Output_machine_' + rowNo + '__c';
                    let rockSampleTypeLabel = 'Rock_sample_type_' + rowNo + '__c';
                    let noOfSampleLabel = 'No_of_sample_' + rowNo + '__c';
                    let weightOfSampleLabel = 'Weight_of_the_sample_' + rowNo + '__c';

                    obj.rowNo = rowNo;
                    obj.Output_machine = rscrRecord[outputMachineLabel];
                    obj.Rock_sample_type = rscrRecord[rockSampleTypeLabel];
                    obj.No_of_sample = rscrRecord[noOfSampleLabel];
                    obj.Weight_of_the_sample = rscrRecord[weightOfSampleLabel];
                    this.sampleList.push(obj);
                }
            }
            this.isLoading = false;
            // console.log('sampleList : ' + JSON.stringify(this.sampleList));
        }
    }

    handleInputChange(event){
        this.displayFooter = true;
        let rowNo = Number(event.target.dataset.rownumber)
        if(event.target.dataset.colname === 'Output machine'){
            let colNameLabel = 'Output_machine_' + rowNo + '__c';
            this.fieldsToUpdate[colNameLabel] = event.target.value;
        }
        else if(event.target.dataset.colname === 'Rock sample type'){
            let colNameLabel = 'Rock_sample_type_' + rowNo + '__c';
            this.fieldsToUpdate[colNameLabel] = event.target.value;
        }
        else if(event.target.dataset.colname === 'No of sample'){
            let colNameLabel = 'No_of_sample_' + rowNo + '__c';
            this.fieldsToUpdate[colNameLabel] = event.target.value;
        }
        else if(event.target.dataset.colname === 'Weight of the sample'){
            let colNameLabel = 'Weight_of_the_sample_' + rowNo + '__c';
            this.fieldsToUpdate[colNameLabel] = event.target.value;
        }
        // console.log('fieldsToUpdate : ' + JSON.stringify(this.fieldsToUpdate));
    }

    handleSave(){
        this.isLoading = true;
        let sMessage = '';
        updateRockSampleRecord({updatedDetails : this.fieldsToUpdate})
        .then((data) => {
            if(data.isSuccess === true){
                this.fieldsToUpdate = {};
                this.fieldsToUpdate.Id = this.recordId;
                sMessage = 'Record have been updated successfuly';
                this.showToastNotification('Success!', sMessage, 'success');
                this.isLoading = false;
                this.displayFooter = false;
            }
            else{
                this.fieldsToUpdate = {};
                this.fieldsToUpdate.Id = this.recordId;
                sMessage = data.errorMsg;
                this.showToastNotification('Error!', sMessage, 'error');
                this.isLoading = false;
                this.displayFooter = false;
            }
            setTimeout(() => {
                window.location.reload();
            }, 2000);
        })
        .catch(error => {
            this.fieldsToUpdate = {};
            this.fieldsToUpdate.Id = this.recordId;
            this.isLoading = false;
            console.log('error =======> ' + JSON.stringify(error));
            sMessage = error.body.message;
            this.showToastNotification('Error!', sMessage, 'error');
        });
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