import { api,LightningElement } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import uploadFile from '@salesforce/apex/AM_FileUploadController.uploadFile';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class Am_UploadAttachments extends LightningElement {
    @api recordId;
    fileTitle;
    primary = false;
    fileData;
    isFileLoading = false;
    
    handleNameChange(event){
        this.fileTitle = event.target.value;
    }
    changeHandler(event) {
        this.primary = event.target.checked;
        console.log('this.primary'+this.primary);
    }

    handlefileUpload(event) {
        const file = event.target.files[0]
        var reader = new FileReader()
        reader.onload = () => {
            var base64 = reader.result.split(',')[1]
            this.fileData = {
                'filename': file.name,
                'base64': base64,
                'expenseId': this.currentRowId
            }
            //console.log(this.fileData)
        }
        reader.readAsDataURL(file)
    }
    get acceptedFormats() { 
        return ['.xlsx, .xls, .csv, .png, .doc, .docx, .pdf, .jpg, .jpeg'];
    }
    handleCancel() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    handleFileSave(event){
        let sMessage = '';
        if(this.fileTitle == '' ){
            sMessage = 'Name value is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else if(!this.fileData){
            sMessage = 'File upload is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else{
            this.isFileLoading = true;
            let saveAction = event.target.dataset.saveaction;

            let fileTypeArray = this.fileData.filename.split('.')
            let fileType = fileTypeArray[fileTypeArray.length -1]

            this.fileData["fileTitle"] = this.fileTitle;
            this.fileData["pathOnClient"] = this.fileTitle + '.' + fileType;
            
        
            uploadFile({base64:this.fileData["base64"], fileTitle:this.fileData["fileTitle"], pathOnClient:this.fileData["pathOnClient"], recordId:this.recordId,primary:this.primary}).then(result => {
                if(result == true){
                    console.log('result : ' + JSON.stringify(result));
                    if(saveAction === 'save'){
                        this.fileData = null;
                        this.dispatchEvent(new CloseActionScreenEvent());
                        setTimeout(() => {
                            location.reload(); 
                        }, 2000);
                    }
                    if(saveAction === 'saveandnew'){
                        this.fileData = null;
                        this.fileTitle = ''

                    }
        
                    this.fileTitle = '';
        
                    this.isFileLoading = false;
                    sMessage = 'Attachment have been uploaded successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                }
                else{
                    sMessage = 'Attachment not uploaded';
                    this.showToastNotification('Error!', sMessage, 'error');
                }
            })
            .catch(error => {
                console.log('@Sfdcfamily error =======> ' + JSON.stringify(error));
                sMessage = error.body.message;
                this.showToastNotification('Error!', sMessage, 'error');
            })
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