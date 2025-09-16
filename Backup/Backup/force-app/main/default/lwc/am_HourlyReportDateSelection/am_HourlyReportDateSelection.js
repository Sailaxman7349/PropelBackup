import { LightningElement,track,api } from 'lwc';
import getParentRecordIds from '@salesforce/apex/AM_HourlyReportController.getParentRecordIds';
import formFactorPropertyName from '@salesforce/client/formFactor';

export default class Am_HourlyReportDateSelection extends LightningElement {
    @track startDate;
    @track endDate;
    @api recordId;
    isDesktop = false;
    isMobile = false;

    handleStartDateChange(event) {
        this.startDate = event.target.value;
    }

    connectedCallback() {
        if(formFactorPropertyName == 'Large'){
            this.isDesktop = true;
        }else if(formFactorPropertyName == 'Small'){
            this.isMobile = true;
        }
        
    }
    handleEndDateChange(event) {
        this.endDate = event.target.value;
    }

    handleSubmit() {
        // Process the entered dates here
        console.log('Start Date:', this.startDate);
        console.log('End Date:', this.endDate);
        getParentRecordIds({ 
            plantId: this.recordId, 
            startDate: this.startDate, 
            endDate: this.endDate,
        })
        .then(result => {
            console.log('Parent Record IDs:', result);
            const recordDetails = {
                ids: result,
                startDate: this.startDate, 
                endDate: this.endDate,
                isDesktop : this.isDesktop,
                isMobile :  this.isMobile
            };
            const parentRecords = new CustomEvent('parentRecords', {
                detail: recordDetails
            });
            this.dispatchEvent(parentRecords);
        })
        .catch(error => {
            console.error('Error fetching parent record IDs:', error);
        });
    }
}