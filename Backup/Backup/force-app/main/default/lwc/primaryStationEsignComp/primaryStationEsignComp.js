import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import getAllSignUrl from '@salesforce/apex/PsEsignCompController.getAllSignUrl';
import uploadSignFile from '@salesforce/apex/PsEsignCompController.uploadSignFile';
import deleteSignUrl from '@salesforce/apex/PsEsignCompController.deleteSignUrl';
import saveAsPDF from '@salesforce/apex/PsEsignCompController.saveAsPDF';

export default class PrimaryStationEsignComp extends NavigationMixin(LightningElement) {
    peSignUrl
    qeSignUrl
    seSignUrl
    isLoading = true
    @api recordId;
    @api recordTypeName;
    
    @wire(getAllSignUrl, {caseId : '$recordId', recordTypeName : '$recordTypeName'})
    wiredData({ error, data }) {
        if(data){
            if(data.peSignUrl !== null){
                this.peSignUrl = data.peSignUrl;
            }
            if(data.qeSignUrl !== null){
                this.qeSignUrl = data.qeSignUrl;
            }
            if(data.seSignUrl !== null){
                this.seSignUrl = data.seSignUrl;
            }
            this.isLoading = false;
        }
        else if(error){
            console.log('Error : ' + JSON.stringify(error));
            this.isLoading = false;
        }
    }

    saveSignature(event) {
        this.isLoading = true;
        const padId = event.target.dataset.id;
        const pad = this.template.querySelector(`c-signature-pad[data-id="${padId}"]`);
        let signFileName = '';
        if(padId === 'pad1'){
            signFileName = 'PeSignForPrimary';
        }
        else if(padId === 'pad2'){
            signFileName = 'QeSignForPrimary';
        }
        else if(padId === 'pad3'){
            signFileName = 'SeSignForPrimary';
        }
        if (pad) {
            const dataURL = pad.getSignature();

            if(dataURL !== null){
                uploadSignFile({ imageURL: dataURL, name: signFileName, caseId: this.recordId })
                .then(result =>{
                    console.log('result : ' + result);
                    this.dispatchEvent(new ShowToastEvent({
                        title: 'Success!!',
                        message: 'Saved Successfully',
                        variant: 'success'  
                    }));
                    if(padId === 'pad1'){
                        this.peSignUrl = result;
                    }
                    else if(padId === 'pad2'){
                        this.qeSignUrl = result;
                    }
                    else if(padId === 'pad3'){
                        this.seSignUrl = result;
                    }
                    this.isLoading = false;
                    window.location.reload();     
                })
                .catch(error => {
                    // Handle error response
                    console.log("error1 " + JSON.stringify(error));
                    this.dispatchEvent(new ShowToastEvent({
                        title: 'Error!!',
                        message: 'Some error occured.Please contact your administrator.',
                        variant: 'error'
                    }));
                    this.isLoading = false;
                    window.location.reload();
                })
            }
            else{
                this.isLoading = false;
                alert("Signature cannot be empty");
            }
        }
    }
    
    clearSignature(event) {
        const padId = event.target.dataset.id;
        const pad = this.template.querySelector(`c-signature-pad[data-id="${padId}"]`);
        if (pad) {
            pad.clearSignature();
        }
        if(padId === 'pad1'){
            this.peSignUrl = null;
        }
        else if(padId === 'pad2'){
            this.qeSignUrl = null;
        }
        else if(padId === 'pad3'){
            this.seSignUrl = null;
        }
        this.isLoading = false;
    }

    savePdf(){
        this.isLoading = true;
        if(this.peSignUrl !== null && this.qeSignUrl !== null && this.seSignUrl !== null && this.peSignUrl !== undefined && this.qeSignUrl !== undefined && this.seSignUrl !== undefined){
            
            saveAsPDF({caseId : this.recordId, peSign : this.peSignUrl, qeSign : this.qeSignUrl, seSign : this.seSignUrl})
            .then(data => {
                if(data !== null){
                    this.dispatchEvent(new ShowToastEvent({
                        title: 'Success!!',
                        message: 'Pdf Saved Successfully',
                        variant: 'success'
                    }));
                    this.navigateToFiles();
                    this.isLoading = false;
                }
                else{
                    this.dispatchEvent(new ShowToastEvent({
                        title: 'Error!!',
                        message: 'Some error occured.Please contact your administrator.',
                        variant: 'error'
                    }));
                }
            })
            .catch(error => {
                console.log("error1 " + JSON.stringify(error));
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error!!',
                    message: 'Some error occured.Please contact your administrator.',
                    variant: 'error'
                }));
                this.isLoading = false;
            })
        }
        else{
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error!!',
                message: 'All 3 signatures needed to save the pdf',
                variant: 'error'
            }));
            this.isLoading = false;
        }
    }

    navigateToFiles() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordRelationshipPage',
            attributes: {
                recordId: this.recordId,
                objectApiName: 'Case',
                relationshipApiName: 'CombinedAttachments',
                actionName: 'view'
            }
        });
    }

    resetSignature(event){
        this.isLoading = true
        const padId = event.target.dataset.id;
        let signFileName = '';
        if(padId === 'pad1'){
            signFileName = 'PeSignForPrimary';
        }
        else if(padId === 'pad2'){
            signFileName = 'QeSignForPrimary';
        }
        else if(padId === 'pad3'){
            signFileName = 'SeSignForPrimary';
        }
        
        deleteSignUrl({caseId : this.recordId, signTitle : signFileName})
        .then(result => {
            if(result.isSuccess === true){
                
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success!!',
                    message: 'Deleted Successfully',
                    variant: 'success'  
                }));

                if(padId === 'pad1'){
                    this.peSignUrl = null;
                }
                else if(padId === 'pad2'){
                    this.qeSignUrl = null;
                }
                else if(padId === 'pad3'){
                    this.seSignUrl = null;
                }
            }
            this.isLoading = false;
            window.location.reload();
        })
    }
}