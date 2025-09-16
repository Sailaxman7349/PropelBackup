import { api, LightningElement, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getHoursRecords from '@salesforce/apex/AssetHoursReadingController.getHoursRecords';
import createHoursReading from '@salesforce/apex/AssetHoursReadingController.createHoursReading';
import updateHoursReading from '@salesforce/apex/AssetHoursReadingController.updateHoursReading';

export default class AssetHoursReading extends LightningElement {
    @api recordId;
    isLoading = true;
    displayFooter = false;
    headerNames = [];
    readingValue = [];
    recordsAvailables;
    noRecords
    draftValues = []
    currentMonth = new Date().getMonth() + 1;
    currentYear = new Date().getFullYear();
    isPreviousDisabled = true;
    isNextDisabled = true;
    wiredResult

    @wire(getHoursRecords, {plantAmcOmcId : '$recordId', month: '$currentMonth', year: '$currentYear'})
    wiredData(result) {
        this.wiredResult = result;
        const { data, error } = result;
        if(data){
            this.isLoading = true;
            // console.log('data : ' + JSON.stringify(data));
            
            if(data.isSuccess){
                this.recordsAvailables = true;
                this.headerNames = data.headerValue;
                this.readingValue = [];

                // Loop through each date in the readingValue object
                for (let date in data.readingValue) {
                    if(Object.hasOwn(data.readingValue, date)){
                        // Create an object for each date
                        const dateObj = {
                            date: date,
                            readings: []
                        };

                        // Check for each predefined ID
                        this.headerNames.forEach(parent => {
                            if (data.readingValue[date][parent.assetId]) {
                                dateObj.readings.push(data.readingValue[date][parent.assetId]);
                            } else {
                                // Push an empty object if the ID doesn't exist
                                dateObj.readings.push({
                                    readingId: null,
                                    cumMonthValue: null,
                                    cumTillDateValue: null,
                                    hourValue: null,
                                    startValue: null,
                                    stopValue: null
                                });
                            }
                        });

                        // Add the dateObj to the list
                        this.readingValue.push(dateObj);
                    }
                    
                }

                // console.log('this.readingValue : ' + JSON.stringify(this.readingValue));
                this.isPreviousDisabled = !data.hasRecordInPrevious;
                this.isNextDisabled = !data.hasRecordInNext;
                this.isLoading = false;
            }
            else{
                this.isPreviousDisabled = !data.hasRecordInPrevious;
                this.isNextDisabled = !data.hasRecordInNext;
                this.recordsAvailables = false;
                this.noRecords = 'No Records Found';
                this.isLoading = false;
            }
            // console.log('headerNames : ' + JSON.stringify(this.headerNames));
        }
    }

    addHoursRecord(){
        this.isLoading = true;
        let sMessage = '';
        createHoursReading({plantAmcOmcId : this.recordId})
        .then((data) => {
            // console.log(JSON.stringify(data));
            if(data.isSuccess){
                sMessage = 'Hours Record Created successfuly';
                this.showToastNotification('Success!', sMessage, 'success');
            }
            else{
                sMessage = data.errorMsg;
                this.showToastNotification('Error!', sMessage, 'error');
            }
            this.draftValues = []
            this.updatePagedData();
            this.displayFooter = false;
            this.isLoading = false;
        })
        .catch(error => {
            console.error('Error creating record: ', error);
            sMessage = 'Failed to create record(s). Try again';
            this.showToastNotification('Error!', sMessage, 'error');
            this.draftValues = []
            this.updatePagedData();
            this.displayFooter = false;
            this.isLoading = false;
        });
    }

    handleInputChange(event){
        this.displayFooter = true;
        let colName = event.target.dataset.colname;

        let obj = {};
        obj.Id = event.target.dataset.recid;
        obj.Hours_Record__c = event.target.dataset.parentrecid;
        obj.Date__c = this.convertToISODate(event.target.dataset.date);
        
        const rowNo = this.draftValues.findIndex(element => element.Id === event.target.dataset.recid);

        if(colName === 'start'){
            this.addColumnValues(rowNo, 'Start__c', event.target.value, obj)
        }
        else if(colName === 'stop'){
            this.addColumnValues(rowNo, 'Stop__c', event.target.value, obj)
        }

        const rowNoNew = this.draftValues.findIndex(element => element.Id === event.target.dataset.recid);

        if(!this.draftValues[rowNoNew].Start__c){
            const record = this.readingValue.find(item => item.date === event.target.dataset.date);
            const reading = record.readings.find(r => r.readingId === event.target.dataset.recid);
            this.draftValues[rowNoNew].Start__c = reading.startValue;
        }

        if(!this.draftValues[rowNoNew].Stop__c){
            const record = this.readingValue.find(item => item.date === event.target.dataset.date);
            const reading = record.readings.find(r => r.readingId === event.target.dataset.recid);
            this.draftValues[rowNoNew].Stop__c = reading.stopValue;
        }

        // console.log('this.draftValues : ' + JSON.stringify(this.draftValues));
    }

    addColumnValues(rowNumber, fieldName, value, obj){
        if(rowNumber !== -1){
            this.draftValues[rowNumber][fieldName] = value;
        }
        else{
            obj[fieldName] = value;
            this.draftValues.push(obj);
        }
    }

    convertToISODate(dateString) {
        const [day, month, year] = dateString.split('/');
        return `${year}-${month.padStart(2, '0')}-${day.padStart(2, '0')}`; // Format to 'YYYY-MM-DD'
    }

    handleSave(){
        this.isLoading = true;
        let sMessage = '';
        
        this.draftValues.forEach(element => {
            element.Start__c = element.Start__c === '' ? 0 : element.Start__c;
            element.Stop__c = element.Stop__c === '' ? 0 : element.Stop__c;
        });


        updateHoursReading({hoursReadingToUpdate : this.draftValues})
        .then((data) => {
            // console.log('Data : ' + JSON.stringify(data));
            if(data.isSuccess){
                sMessage = 'Hours Reading Updated successfuly';
                this.showToastNotification('Success!', sMessage, 'success');
            }
            else{
                sMessage = 'Failed to create record(s). Try again';
                this.showToastNotification('Error!', sMessage, 'error');
            }
            this.draftValues = []
            this.updatePagedData();
            this.displayFooter = false;
            this.isLoading = false;
        })
        .catch((error) => {
            console.error('Error updating record: ', error);
            sMessage = 'Failed to create record(s). Try again';
            this.showToastNotification('Error!', sMessage, 'error');
            this.draftValues = []
            this.updatePagedData();
            this.displayFooter = false;
            this.isLoading = false;
        })
    }

    handleCancel(){
        window.location.reload();
    }

    navigateToPreviousPage() {
        if (this.currentMonth === 1) {
            this.currentMonth = 12;
            this.currentYear--;
        } else {
            this.currentMonth--;
        }
        this.updatePagedData();
    }

    navigateToNextPage() {
        if (this.currentMonth === 12) {
            this.currentMonth = 1;
            this.currentYear++;
        } else {
            this.currentMonth++;
        }
        this.updatePagedData();
    }

    updatePagedData() {
        refreshApex(this.wiredResult);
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