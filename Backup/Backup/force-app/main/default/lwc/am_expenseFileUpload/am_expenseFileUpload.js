import { LightningElement,api,track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import uploadExpenseFile from '@salesforce/apex/AM_ServiceClaimController.uploadExpenseFile';
import ExpenseAttachmentTitles from '@salesforce/label/c.Expense_Attachment_Titles';
import getAttachments from '@salesforce/apex/ExpenseClaimCompController.getAttachments';
import deleteAttachment from '@salesforce/apex/ExpenseClaimCompController.deleteAttachment';
import {NavigationMixin} from 'lightning/navigation'
export default class Am_expenseFileUpload extends NavigationMixin(LightningElement) {
    showFileUpload = false;
    @api expenseDate;
    @api uploadAccess;
    isFileLoading = false;
    fileTitle = ''
    @api recordId
    showFileView = false;
    isFileViewLoading = false;
    showFilesList = false;
    attachments = []
    get titleOptions(){
        let labelValues = ExpenseAttachmentTitles.split(";");
        let pickListOptions = []
        for(let i = 0; i < labelValues.length; i++){
            let optonObj = {}
            optonObj.label = labelValues[i]
            optonObj.value = labelValues[i]
            pickListOptions.push(optonObj)
        }
        return pickListOptions
    }
    get acceptedFormats() { 
        return ['.png, .pdf, .jpg, .jpeg'];
    }
    fileData;
    openFileUpload(){
        this.showFileUpload = true;
    }
    hideFileUpload(){
        this.showFileUpload = false;
        this.fileData = null;
        this.fileTitle = '';
    }
    handleNameChange(event){
        this.fileTitle = event.target.value;
    }
    handlefileUpload(event) {
        const file = event.target.files[0]
        const fileFormat = file.name.split('.').pop();
        var reader = new FileReader()
        
        console.log('fileFormat'+fileFormat);
        if(fileFormat === 'pdf'){
            reader.onload = () => {
                var base64 = reader.result.split(',')[1]
                this.fileData = {
                    'filename': file.name,
                    'base64': base64,
                    'expenseId': this.recordId
                }
            }
        }
        else if(fileFormat === 'jpeg' || fileFormat === 'jpg'){
            console.log('Good so far1');
            reader.onload = () => {
                const img = new Image();
                img.src = reader.result;
                img.onload = () => {
                    const canvas = document.createElement('canvas');
                    const ctx = canvas.getContext('2d');
                    canvas.width = img.width;
                    canvas.height = img.height;
                    ctx.drawImage(img, 0, 0, img.width, img.height);
                    canvas.toBlob((blob) => {
                        const compressedFile = new File([blob], file.name, { type: 'image/jpeg', lastModified: Date.now() });
                        const readerCompressed = new FileReader();
                        readerCompressed.onload = () => {
                            const base64Compressed = readerCompressed.result.split(',')[1];
                            this.fileData = {
                                'filename': file.name,
                                'base64': base64Compressed,
                                'expenseId': this.recordId
                            };
                        };
                        readerCompressed.readAsDataURL(compressedFile);
                    }, 'image/jpeg', 0.5); // Adjust quality (0.7 is 70% quality)
                };
            };
        }else if(fileFormat === 'png'){
            reader.onload = () => {
                const img = new Image();
                img.src = reader.result;
                img.onload = () => {
                    const canvas = document.createElement('canvas');
                    const ctx = canvas.getContext('2d');
                    canvas.width = img.width;
                    canvas.height = img.height;
                    ctx.drawImage(img, 0, 0, img.width, img.height);
                    canvas.toBlob((blob) => {
                        const compressedFile = new File([blob], file.name, { type: 'image/png', lastModified: Date.now() });
                        const readerCompressed = new FileReader();
                        readerCompressed.onload = () => {
                            const base64Compressed = readerCompressed.result.split(',')[1];
                            this.fileData = {
                                'filename': file.name,
                                'base64': base64Compressed,
                                'expenseId': this.recordId
                            };
                        };
                        readerCompressed.readAsDataURL(compressedFile);
                    }, 'image/png');
                };
            };
        }
        // reader.onload = () => {
        //     var base64 = reader.result.split(',')[1]
        //     this.fileData = {
        //         'filename': file.name,
        //         'base64': base64,
        //         'expenseId': this.currentRowId
        //     }
        // }
        reader.readAsDataURL(file)
    }
    handleFileSaveAndNew(event){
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
            this.handleFileSave(event)
        }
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
        
            const {base64, fileTitle, pathOnClient, expenseId} = this.fileData;
            
            uploadExpenseFile({base64, fileTitle, pathOnClient, expenseId}).then(result => {
                if(result.isSuccess == true){
                    // console.log('result : ' + JSON.stringify(result));
                    if(saveAction === 'save'){
                        this.showFileUpload = false;
                        this.fileData = null;
                        //this.expenseDate = '';
                        // this.addedFiles = []
                        // this.showAddedFiles = false
                    }
                    if(saveAction === 'saveandnew'){
                        // this.addedFiles.push(result.result)
                        // this.showAddedFiles = true
                        this.fileData = null
                    }
        
                    // this.currentRowId = '';
        
                    this.fileTitle = '';
        
                    this.isFileLoading = false;
                    sMessage = 'Attachment have been uploaded successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                }
                else if(result.isSuccess == false){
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
        
            const {base64, fileTitle, pathOnClient, expenseId} = this.fileData
            uploadExpenseFile({base64, fileTitle, pathOnClient, expenseId}).then(result => {
                if(result.isSuccess == true){
                    // console.log('result : ' + JSON.stringify(result));
                    if(saveAction === 'save'){
                        this.showFileUpload = false;
                        this.fileData = null;
                        //this.expenseDate = '';
                    }
                    if(saveAction === 'saveandnew'){
                        // this.addedFiles.push(result.result)
                        // this.showAddedFiles = true
                        this.fileData = null
                    }
        
                    // this.currentRowId = '';
        
                    this.fileTitle = '';
        
                    this.isFileLoading = false;
                    sMessage = 'Attachment have been uploaded successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                }
                else if(result.isSuccess == false){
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
    openFileView(){
        this.showFileView = true;

        this.fetchAttachments();
    }

    fetchAttachments(){
        getAttachments({expenseId : this.recordId})
        .then((data) => {
            if(data.length > 0){
                this.showFilesList = true;
                this.attachments = data
                let sNumber = 1;
                this.attachments.forEach(item => { item['no'] = sNumber; sNumber += 1;})
                // console.log(JSON.stringify(data));
                this.isFileViewLoading = false;
            }
            else{
                this.showFilesList = false;
                this.isFileViewLoading = false;
            }
        })
    }
    hideFileView(){
        this.showFileView = false;
    }
    handleFileView(event){
        // console.log(event.target.dataset.docid)
        this[NavigationMixin.Navigate]({ 
            type:'standard__namedPage',
            attributes:{ 
                pageName:'filePreview'
            },
            state:{ 
                selectedRecordId: event.target.dataset.recid
            }
        })
    }
    handleFileDelete(event){
        let sMessage = '';
        this.isFileViewLoading = true;
        let contentDocumentId = event.target.dataset.recid;

        deleteAttachment({contentDocId : contentDocumentId})
        .then((data) => {
            if(data.isSuccess === true){
                this.fetchAttachments();
                setTimeout(() => {
                    this.isFileViewLoading = false;
                }, 1000);
                sMessage = 'Attachment deleted';
                this.showToastNotification('Success!', sMessage, 'success');
            }
            else{
                refreshApex(this.attachments)
                this.isFileViewLoading = false;
                sMessage = 'Attachment not deleted';
                this.showToastNotification('Error!', sMessage, 'error');
            }
        })
        .catch((error) => {
            this.isFileViewLoading = false;
            refreshApex(this.attachments)
            sMessage = 'Attachment not deleted';
            this.showToastNotification('Error!', sMessage, 'error');
        })
    }
}