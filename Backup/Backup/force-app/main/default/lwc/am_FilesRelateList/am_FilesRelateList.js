import { LightningElement, api } from 'lwc';
import getRelatedFiles from '@salesforce/apex/AM_FilesRelatedListController.getRelatedFiles';
import updateFile from '@salesforce/apex/AM_FilesRelatedListController.updateFile';

const actions = [
    { label: 'Make Primary', name: 'make_primary' },
    { label: 'Remove Primary', name: 'remove_primary' },
];
const columns = [
    { label: 'File Name',
                fieldName: 'DocumentId',
                type: 'url',
                typeAttributes: { label: { fieldName: 'Title' }, target: '_blank' }
    },
    { label: 'Primary', fieldName: 'IsPrimary_Boolean', type: 'boolean' },
    { label: 'File Link',
            fieldName: 'Url',
            type: 'url',
             typeAttributes: { label: 'Download', target: '_blank' }
            //..typeAttributes: { label: { fieldName: 'Title' }, target: '_blank' }
    },


    {
            type: 'action',
            typeAttributes: { rowActions: actions },
     },
 ];

export default class RelatedFilesComponent extends LightningElement {
    @api recordId;
    relatedFiles;
    isLoading;
    connectedCallback() {
        console.log('@@@ Record Id @@@@'+this.recordId);
        this.isLoading = true;
        getRelatedFiles({ recordId: this.recordId})
           .then(result => {
               this.isLoading = false;
               console.log('@@@@ result @@@ '+JSON.stringify(result));
               this.relatedFiles = result;
               this.transform();
           })
           .catch(error => {
              this.isLoading = false;
               console.error('Error calling Apex method:', error);
           });
    }
    transform() {
        this.relatedFiles.forEach(function(row) {
            if(row.IsPrimary === 'false') {
                row.IsPrimary_Boolean = false;
            }
            if(row.IsPrimary === 'true') {
                row.IsPrimary_Boolean = true;
            }
        });
    }
    columns = columns;
    update(row, isPrimary) {
        this.isLoading = true;
        updateFile({ recordId : this.recordId, file: row,  makePrimary :isPrimary})
           .then(result => {
               this.isLoading = false;
               this.relatedFiles = result;
               this.transform();
           })
           .catch(error => {
               this.isLoading = false;
               // Handle errors
               console.error('Error calling Apex method:', error);
           });
    }
    handleRowAction(event) {
        const row = event.detail.row;
        const actionName = event.detail.action.name;
        switch (actionName) {
            case 'make_primary':
                if(row.IsPrimary === 'false') {
                    this.update(row, true);
                }
                break;
            case 'remove_primary':
                if(row.IsPrimary === 'true') {
                    this.update(row, false);
                }
                break;
            default:
        }
    }
}