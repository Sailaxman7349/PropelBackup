import { api, LightningElement, wire } from 'lwc';
import getTonnageRecords from '@salesforce/apex/TonnageDetailsController.getTonnageRecords';
import updateCumulativeValues from '@salesforce/apex/TonnageDetailsController.updateCumulativeValues';
import createTonnageReading from '@salesforce/apex/TonnageDetailsController.createTonnageReading';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class TonnageReadings extends LightningElement {
    @api recordId;
    repeatHeaders = new Array(4).fill(0);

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
    disableSaveAction =false;

    stageTotalsMap = {};
    wiredResult;

    @wire(getTonnageRecords, { amcOmcId: '$recordId', month: '$currentMonth', year: '$currentYear' })
    wiredData(result) {
        this.wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.isLoading = false;

            if (data.isSuccess) {
                try {

                this.recordsAvailables = true;
                this.headerNames = data.headerValue;
                this.readingValue = [];

                    for (let date in data.readingValue) {
                        if(Object.hasOwn(data.readingValue, date)){
                            const dateObj = {
                                date: date,
                                readings: [],
                                grandTotal :{totalQtyForTheDay: 0, totalCumMonthValue: 0, totalCumTillDateValue: 0},
                                totalStage1: { qtyForTheDay: 0, cumMonthValue: 0, cumTillDateValue: 0 }, 
                                totalStage2: { qtyForTheDay: 0, cumMonthValue: 0, cumTillDateValue: 0 }, 
                                totalStage3: { qtyForTheDay: 0, cumMonthValue: 0, cumTillDateValue: 0 } 

                            };
    
                            this.headerNames.forEach(parent => {
                                const reading = data.readingValue[date][parent.headerName];

                                    if (reading) {
                                        dateObj.readings.push(reading);

                                        if (parent.headerName.includes("1 stage")) {
                                            dateObj.totalStage1.qtyForTheDay += reading.qtyForTheDay || 0;
                                            dateObj.totalStage1.cumMonthValue += reading.cumMonthValue || 0;
                                            dateObj.totalStage1.cumTillDateValue += reading.cumTillDateValue || 0;
                                        } else if (parent.headerName.includes("2 stage")) {
                                            dateObj.totalStage2.qtyForTheDay += reading.qtyForTheDay || 0;
                                            dateObj.totalStage2.cumMonthValue += reading.cumMonthValue || 0;
                                            dateObj.totalStage2.cumTillDateValue += reading.cumTillDateValue || 0;
                                        } else if (parent.headerName.includes("3 stage")) {
                                            dateObj.totalStage3.qtyForTheDay += reading.qtyForTheDay || 0;
                                            dateObj.totalStage3.cumMonthValue += reading.cumMonthValue || 0;
                                            dateObj.totalStage3.cumTillDateValue += reading.cumTillDateValue || 0;
                                        }

                                        dateObj.grandTotal.totalQtyForTheDay += reading.qtyForTheDay || 0;
                                        dateObj.grandTotal.totalCumMonthValue += reading.cumMonthValue || 0;
                                        dateObj.grandTotal.totalCumTillDateValue += reading.cumTillDateValue || 0;
                                } else {
                                    const emptyReading = {
                                        readingId: null,
                                        cumMonthValue: 0,
                                        cumTillDateValue: 0,
                                        qtyForTheDay: 0,
                                    };
                                    dateObj.readings.push(emptyReading);
                                }
                            });
                            this.readingValue.push(dateObj);
                        }
                    }

                    this.isPreviousDisabled = !data.hasRecordInPrevious;
                    this.isNextDisabled = !data.hasRecordInNext;
                    this.isLoading = false;

            } catch (error) {
                console.log('try catch error '+ JSON.stringify(error))
                this.isLoading = false;
            }
                
            }
            else {
                this.isPreviousDisabled = !data.hasRecordInPrevious;
                this.isNextDisabled = !data.hasRecordInNext;
                this.recordsAvailables = false;
                this.noRecords = 'No Records Found';
                this.isLoading = false;
                console.log('error')
            }
        }
    }

    handleQtyChange(event) {
        this.displayFooter = true;
        let colName = event.target.dataset.colname;

        let obj = {};
        obj.Id = event.target.dataset.recid;
        obj.Tonnage_Details_Record__c = event.target.dataset.parentid;
        obj.Date__c = this.convertToISODate(event.target.dataset.date);


        const rowNo = this.draftValues.findIndex(element => element.Id === event.target.dataset.recid);

        if (colName === 'QtyForTheDay') {
            this.addColumnValues(rowNo, 'Qty_for_the_day__c', event.target.value, obj)
        }
  
    }

    convertToISODate(dateString) {
        const [day, month, year] = dateString.split('/');
        return `${year}-${month.padStart(2, '0')}-${day.padStart(2, '0')}`;
    }

    addColumnValues(rowNumber, fieldName, value, obj) {
        if (rowNumber !== -1) {
            this.draftValues[rowNumber][fieldName] = value;
        }
        else {
            obj[fieldName] = value;
            this.draftValues.push(obj);
        }
    }

    handleSave() {
        this.isLoading = true;
        let sMessage = '';

        this.draftValues.forEach(element => {
            element.Qty_for_the_day__c = element.Qty_for_the_day__c === '' ? 0 : element.Qty_for_the_day__c;
        });

        updateCumulativeValues({ tonnageReadingToUpdate: this.draftValues })
            .then((data) => {
                if (data.isSuccess) {
                    sMessage = 'Tonnage Reading Updated successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                }
                else {
                    sMessage = 'Failed to create record(s). Try again';
                    this.showToastNotification('Error!', sMessage, 'error');
                    console.log(JSON.stringify(data.errorMsg) + ' data.error');
                }
                this.draftValues = []
                this.updatePagedData();
                this.displayFooter = false;
                this.isLoading = false;
            })
            .catch((error) => {
                console.log('Error updating record: ', JSON.stringify(error));
                sMessage = 'Failed to create record(s). Try again';
                this.showToastNotification('Error!', sMessage, 'error');
                this.draftValues = []
                this.updatePagedData();
                this.displayFooter = false;
                this.isLoading = false;
            })
    }

    addTonnageRecord() {
        this.isLoading = true;
        let sMessage = '';
        createTonnageReading({ amcOmcId: this.recordId })
            .then((data) => {
                if (data.isSuccess) {
                    sMessage = 'Tonnage Readings Created successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');

                }
                else {
                    sMessage = data.errorMsg;
                    this.showToastNotification('Error!', sMessage, 'error');
                }
                this.draftValues = []
                this.updatePagedData();
                this.displayFooter = false;
                this.isLoading = false;
            })
            .catch(error => {
                console.log('Error creating record: ', error);
                sMessage = 'Failed to create recor. Try again';
                this.showToastNotification('Error!', sMessage, 'error');
                this.draftValues = []
                this.updatePagedData();
                this.displayFooter = false;
                this.isLoading = false;
            });
    }

    handleCancel() {
        window.location.reload();
    }

    navigateToPreviousPage() {
        if (this.currentMonth === 1) {
            this.currentMonth = 12;
            this.currentYear--;
        } else {
            this.currentMonth--;
        }
    }

    navigateToNextPage() {
        if (this.currentMonth === 12) {
            this.currentMonth = 1;
            this.currentYear++;
        } else {
            this.currentMonth++;
        }
    }

    updatePagedData() {
        refreshApex(this.wiredResult);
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