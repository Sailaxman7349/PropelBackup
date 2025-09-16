import { LightningElement, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation'
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import uploadUeMpFile from '@salesforce/apex/FileUploadViewController.uploadUeMpFile';
import getAttachments from '@salesforce/apex/FileUploadViewController.getAttachments';
import deleteAttachment from '@salesforce/apex/FileUploadViewController.deleteAttachment';
import ROW_NAME_FIELD from "@salesforce/schema/ContentVersion.CP_Row_Name_fileupload__c";

export default class FileUploadViewComponent extends NavigationMixin(LightningElement) {
    @api recordId
    @api item
    // @api indx

    @track showFileUpload = false
    @track currentRowName = ''
    @track checkpoint = ''
    @track showFileView = false
    @track isFileViewLoading = false
    @track showFilesList = false
    @track attachments
    @track isFileLoading = false
    fileData
    fileFieldName = ROW_NAME_FIELD.fieldApiName;

    get acceptedFormatsVideo() {
        return ['.mp4, .MOV'];
    }

    get acceptedFormatsImage() { 
        return ['.png, .jpg, .jpeg'];
    }

    openFileUpload(event){
        this.showFileUpload = true;
        this.currentRowName = event.target.dataset.name;
        this.checkpoint = event.target.dataset.checkpoint;
    }

    hideFileUpload(){
        this.showFileUpload = false;
        this.currentRowName = ''
        this.checkpoint = ''
        this.fileData = null;
        this.isFileLoading = false;
    }

    
    handlefileUpload(event) {
        this.isFileLoading = true
        const file = event.target.files[0]
        const fileFormat = file.name.split('.').pop().toLowerCase();
        var reader = new FileReader()
        if(fileFormat === 'pdf'){
            reader.onload = () => {
                var base64 = reader.result.split(',')[1]
                this.fileData = {
                    'filename': file.name,
                    'base64': base64,
                    'ueMpId' : this.recordId,
                    'currentRowName': this.currentRowName
                }
            }
        }
        else if(fileFormat === 'jpeg' || fileFormat === 'jpg'){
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
                                'ueMpId' : this.recordId,
                                'currentRowName': this.currentRowName
                            };
                        };
                        readerCompressed.readAsDataURL(compressedFile);
                    }, 'image/jpeg', 0.5); // Adjust quality (0.7 is 70% quality)
                };
            };
        }
        else if(fileFormat === 'png'){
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
                                'ueMpId' : this.recordId,
                                'currentRowName': this.currentRowName
                            };
                        };
                        readerCompressed.readAsDataURL(compressedFile);
                    }, 'image/png', 0.7); // Adjust quality (0.7 is 70% quality)
                };
            };
        }
        else if(fileFormat === 'mp4'){
            reader.onload = () => {
                var base64 = reader.result.split(',')[1]
                this.fileData = {
                    'filename': file.name,
                    'base64': base64,
                    'ueMpId' : this.recordId,
                    'currentRowName': this.currentRowName
                }
            }
        }
        this.isFileLoading = false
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

    handleFileSave(event){
        let sMessage = '';
        if(!this.fileData){
            sMessage = 'File upload is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else{
            this.isFileLoading = true;
            let saveAction = event.target.dataset.saveaction;

            let fileTypeArray = this.fileData.filename.split('.')
            // let fileType = fileTypeArray[fileTypeArray.length -1]

            this.fileData["fileTitle"] = fileTypeArray[0]
            this.fileData["pathOnClient"] = this.fileData.filename;
        
            const {base64, fileTitle, pathOnClient, ueMpId, currentRowName} = this.fileData
            
            uploadUeMpFile({base64, fileTitle, pathOnClient, ueMpId, currentRowName}).then(result => {
                if(result.isSuccess === true){
                    // console.log('result : ' + JSON.stringify(result));
                    if(saveAction === 'save'){
                        this.showFileUpload = false;
                        this.fileData = null;
                        this.currentRowName = '';
                        // this.addedFiles = []
                        // this.showAddedFiles = false
                    }
                    if(saveAction === 'saveandnew'){
                        // this.addedFiles.push(result.result)
                        // this.showAddedFiles = true
                        this.fileData = null
                    }
        
                    // this.currentRowId = '';
                
                    this.isFileLoading = false;
                    sMessage = 'Attachment have been uploaded successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                }
                else if(result.isSuccess === false){
                    sMessage = 'Attachment not uploaded';
                    this.showToastNotification('Error!', sMessage, 'error');
                }
            })
            .catch(error => {
                console.log('@Sfdcfamily error =======> ' + JSON.stringify(error.message));
                sMessage = error.body.message;
                this.showToastNotification('Error!', sMessage, 'error');
            })
            
        }
    }

    handleFileSaveAndNew(event){
        let sMessage = '';
        if(!this.fileData){
            sMessage = 'File upload is required';
            this.showToastNotification('Error!', sMessage, 'error');
        }
        else{
            this.handleFileSave(event)
        }
    }

    openFileView(event){
        this.showFileView = true;
        this.isFileViewLoading = true;
        this.currentRowName = event.target.dataset.name;
        this.checkpoint = event.target.dataset.checkpoint;
        // console.log('this.currentRowId : ' + this.currentRowId);

        this.fetchAttachments();
    }

    fetchAttachments(){
        getAttachments({ueMpId : this.recordId, currentRowName : this.currentRowName})
        .then((data) => {
            if(data.length > 0){
                this.showFilesList = true;
                this.attachments = data
                let sNumber = 1;
                this.attachments.forEach(item => { item['no'] = sNumber; item['fileName'] = item.Title + '.' + item.FileExtension; sNumber += 1;})
                // console.log(JSON.stringify(data));
                this.isFileViewLoading = false;
            }
            else{
                this.showFilesList = false;
                this.isFileViewLoading = false;
            }
        })
    }

    handleFileView(event){
        // console.log(event.target.dataset.recid)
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

    hideFileView(){
        this.showFileView = false;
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

    handleUploadFinished(event){
        const uploadedFiles = event.detail.files;
        console.log('No. of files uploaded : ' + uploadedFiles.length);
        this.showFileUpload = false;
        this.currentRowName = ''
        this.checkpoint = ''
        this.fileData = null;
        this.isFileLoading = false;
    }

    get fieldValue(){
        return this.currentRowName;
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