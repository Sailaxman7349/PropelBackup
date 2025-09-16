import { LightningElement, wire, api } from 'lwc';
import getTonnageDetails from '@salesforce/apex/AM_RevoController.getTonnageDetails';
import updateTonnageDetails from '@salesforce/apex/AM_RevoController.updateTonnageDetails';
import getHoursReadings from '@salesforce/apex/AM_RevoController.getHoursReadings';
import getAmcOmcRemarks from '@salesforce/apex/AM_RevoController.getAmcOmcRemarks';
import getOtherRemarks from '@salesforce/apex/AM_RevoController.getOtherRemarks';
import updateRemarks from '@salesforce/apex/AM_RevoController.updateRemarks';
import updateHoursRemarks from '@salesforce/apex/AM_RevoController.updateHoursRemarks';
import getEffectiveProductionRate from '@salesforce/apex/AM_RevoController.getEffectiveProductionRate';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class AM_Format_Revo extends LightningElement {
    crushingProductionData = [];
    hoursReadingData = [];
    amcOmcRemarks = [];
    otherRemarks = [];
    tonnageRecords = [];
    updatedRemarks = {};
    otherRemarksValue
    selectedDate;
    @api recordId;
    wiredResult
    wiredHoursResult
    wiredAmcOmcResult
    wiredOtherRemarksResult
    wiredEffectiveProductionRate
    tonnageRecordsAvailable =false;
    hoursReadingsAvailable = false;
    amcOmcRemarksAvailable = false;
    displayFooter = false;
    editedRows = [];
    hoursRemarksChange ={}
    hmrForTheDay ={};

    getTodayDate() {
        const today = new Date();
        const yyyy = today.getFullYear();
        const mm = String(today.getMonth() + 1).padStart(2, '0'); // Months are zero-indexed
        const dd = String(today.getDate()).padStart(2, '0');
        return `${yyyy}-${mm}-${dd}`;
    }

    connectedCallback() {
        this.selectedDate = this.getTodayDate();
    }

    handleDateChange(event) {
        this.selectedDate = event.target.value;
        this.editedRows = [];
        this.updatedRemarks = {};
        this.hoursRemarksChange = {};
        this.displayFooter = false;
        this.updatePagedData();

    }

    @wire(getAmcOmcRemarks, { selectedDate: '$selectedDate', amcOmcId: '$recordId' })
    wiredAmcOmcRemarks(result) {
        this.wiredAmcOmcResult = result;
        const { data, error } = result;
        if (data) {
            this.amcOmcRemarks = data;
            if(data.length > 0) {
                this.amcOmcRemarksAvailable = true;
            }
            else{
                this.amcOmcRemarksAvailable = false;
            }
        } else if (error) {
            console.error('Error fetching data:', error);
        }
    }

    @wire(getOtherRemarks, { selectedDate: '$selectedDate', amcOmcId: '$recordId' })
        wiredOtherRemarks(result) {
            this.wiredOtherRemarksResult = result;
            const { data, error } = result;
            if (data) {
                this.otherRemarks = data;
            } else if (error) {
                console.error('Error fetching data:', error);
            }
        }

    @wire(getHoursReadings, { selectedDate: '$selectedDate', amcOmcId: '$recordId' })
    wiredHoursReadings(result) {
        this.wiredHoursResult = result;
        const { data, error } = result;
        if(data){
            this.hoursReadingData = data;
            if(data.length > 0) {
                this.hoursReadingsAvailable = true;
            }
            else{
                this.hoursReadingsAvailable = false;
            }
        } else if(error){
            console.log('Error fetching data:', error);
        }
    }

    @wire(getEffectiveProductionRate, { selectedDate: '$selectedDate', amcOmcId: '$recordId' })
    wiredEffectiveProductionRate(result) {
        this.wiredEffectiveProductionRate = result;
        const { data, error } = result;
        if (data) {
            this.hmrForTheDay = data;
            this.processTonnageData(this.tonnageRecords);
        } else if (error) {
            console.error('Error wiredEffectiveProductionRate data:', error);
        }
    }

    @wire(getTonnageDetails, { selectedDate: '$selectedDate', amcOmcId: '$recordId' })
    wiredTonnageDetails(result) {
        this.wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.tonnageRecords  = data;
            if(data.length > 0) {
                this.tonnageRecordsAvailable = true;
            }
            else{
                this.tonnageRecordsAvailable = false;
            }
        } else if (error) {
            console.error('Error fetching data:', error);
        }
    }

    processTonnageData(data) {

        let total1Stage = { id: 'total1Stage', description: 'Total 1 Stage', isRemarksEditable: false, unit: 'MT', qtyForTheDay: 0, cumForTheMonth: 0, cumTillDate: 0 };
        let total2Stage = { id: 'total2Stage', description: 'Total 2 Stage', isRemarksEditable: false, unit: 'MT', qtyForTheDay: 0, cumForTheMonth: 0, cumTillDate: 0 };
        let total3Stage = { id: 'total3Stage', description: 'Total 3 Stage', isRemarksEditable: false, unit: 'MT', qtyForTheDay: 0, cumForTheMonth: 0, cumTillDate: 0 };

        data.forEach(row => {
            if (row.description.includes('1 stage')) {
                total1Stage.qtyForTheDay += row.qtyForTheDay;
                total1Stage.cumForTheMonth += row.cumForTheMonth;
                total1Stage.cumTillDate += row.cumTillDate;
            } else if (row.description.includes('2 stage')) {
                total2Stage.qtyForTheDay += row.qtyForTheDay;
                total2Stage.cumForTheMonth += row.cumForTheMonth;
                total2Stage.cumTillDate += row.cumTillDate;
            } else if (row.description.includes('3 stage')) {
                total3Stage.qtyForTheDay += row.qtyForTheDay;
                total3Stage.cumForTheMonth += row.cumForTheMonth;
                total3Stage.cumTillDate += row.cumTillDate;
            } 
        });
        
        let grandTotal = {
            id: 'grandTotal',
            description: 'Grand Total',
            unit: 'MT',
            isRemarksEditable:false,
            qtyForTheDay: total1Stage.qtyForTheDay + total2Stage.qtyForTheDay + total3Stage.qtyForTheDay,
            cumForTheMonth: total1Stage.cumForTheMonth + total2Stage.cumForTheMonth + total3Stage.cumForTheMonth,
            cumTillDate: total1Stage.cumTillDate + total2Stage.cumTillDate + total3Stage.cumTillDate
        };

        let effectiveProductionRate = {}

            effectiveProductionRate = {
                id: 'effectiveProductionRate',
                description: 'Effective Production Rate',
                unit: 'MTPH',
                isRemarksEditable: false,
                qtyForTheDay: (this.hmrForTheDay && this.hmrForTheDay.Hours__c > 0) ? (grandTotal.qtyForTheDay / this.hmrForTheDay.Hours__c).toFixed(2) : 0, 
                cumForTheMonth: (this.hmrForTheDay && this.hmrForTheDay.Cumulative_for_the_month__c > 0) ? (grandTotal.cumForTheMonth / this.hmrForTheDay.Cumulative_for_the_month__c).toFixed(2) : 0,
                cumTillDate: (this.hmrForTheDay && this.hmrForTheDay.Cumulative_Till_Date__c > 0) ? (grandTotal.cumTillDate / this.hmrForTheDay.Cumulative_Till_Date__c).toFixed(2) : 0 
            };

        const processedData = [...data, total1Stage, total2Stage, total3Stage, grandTotal, effectiveProductionRate ];
        this.crushingProductionData = processedData;
    }


    handletonnageValueChange(event) {
        this.displayFooter = true
        const field = event.target.name; 
        const rowId = event.target.dataset.id; 
        const value = event.target.value;
        let updatedData = this.crushingProductionData.map(row => {
            if (row.id === rowId) {
                return { ...row, [field]: value };
            }
            return row;
        });

        this.crushingProductionData = updatedData;

        let editedRow = this.editedRows.find(row => row.id === rowId);
        if (editedRow) {
            editedRow[field] = value;
        } else {
            this.editedRows.push({ id: rowId, [field]: value });
        }
    }

    addColumnValues(rowNumber, fieldName, value, obj) {
        if (rowNumber !== -1) {
            this.editedRows[rowNumber][fieldName] = value;
        }
        else {
            obj[fieldName] = value;
            this.editedRows.push(obj);
        }
    }

    handleHoursValueChange(event){
        this.displayFooter = true;
        const remarkId = event.target.dataset.id;
        const updatedRemark = event.target.value;
        try {
            this.hoursRemarksChange[remarkId] = updatedRemark;
        } catch (error) {
            console.log('error '+ JSON.stringify(error))
        }

    }

    handleRemarksChange(event) {
        this.displayFooter = true;
        const remarkId = event.target.dataset.id;
        const updatedRemark = event.target.value;
        try {
            this.updatedRemarks[remarkId] = updatedRemark;
        } catch (error) {
            console.log('error '+ JSON.stringify(error))
        }
    }

    handleSave() {
        let sMessage = '';
        const remarksList = [];
        const hoursRemarksList = [];

        for (let remarkId in this.updatedRemarks) {
            remarksList.push({
                Id: remarkId,
                Remarks__c: this.updatedRemarks[remarkId]
            });
        }
    
        for (let remarkId in this.hoursRemarksChange) {
            hoursRemarksList.push({
                Id: remarkId,
                Remarks__c: this.hoursRemarksChange[remarkId]
            });
        }

        Promise.all([
            updateTonnageDetails({ updatedRows: this.editedRows }),
            updateRemarks({ remarksList }),
            updateHoursRemarks({ hoursRemarksList })
        ])
        .then(() => {
            sMessage = 'All records updated successfully';
            this.showToastNotification('Success', sMessage, 'success');

            this.editedRows = [];
            this.updatedRemarks = {};
            this.hoursRemarksChange = {};
            this.displayFooter = false;
            this.updatePagedData();
        })
        .catch(error => {
            console.error('Error: ' + JSON.stringify(error));
            this.showToastNotification('Error', 'Error updating records', 'error');
        });
    }

    updatePagedData() {
        refreshApex(this.wiredResult);
        refreshApex(this.wiredHoursResult);
        refreshApex(this.wiredAmcOmcResult);
        refreshApex(this.wiredOtherRemarksResult);
        refreshApex(this.wiredEffectiveProductionRate);
    }

    moveEffectiveProductionRateLast(data) {
        const lastRow = data.find(row => row.description === 'Effective production rate');
        if (lastRow) {
            data = data.filter(row => row.description !== 'Effective production rate');
            data.push(lastRow); 
        }
        return data;
    }

    handleCancel() {
        this.editedRows = {};
        this.disableSaveAction = true;
        this.updatedRemarks = {};
        this.hoursRemarksChange = {};
        window.location.reload();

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