import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getChecklistRecords from '@salesforce/apex/PgTestChecklistCompController.getChecklistRecords';
import upsertChecklistRecords from '@salesforce/apex/PgTestChecklistCompController.upsertChecklistRecords';

export default class PgTestChecklistComp extends LightningElement {
    @api recordId;
    isLoading = true;
    @track checklistRecords;
    displayFooter = false;
    draftValues = []

    @wire(getChecklistRecords, {pprId : '$recordId'})
    wiredData({ error, data }) {
        if(data){
            if(data.isSuccess === true) {
                this.isLoading = true;
                this.checklistRecords = data.resultList.map(obj => ({ ...obj }));
                let rowNoInData = 1;
                this.checklistRecords.forEach((item)=>{item.slNo = rowNoInData; rowNoInData++;});
                let rowNumber = this.checklistRecords.length + 1;
                for (let i = 0; i < 11 - data.resultList.length; i++) {
                    let obj = {};
                    obj.slNo = rowNumber;
                    obj.BC_Number__c = '';
                    obj.Conveyor_Identification__c = ''
                    obj.Sample_Product_Name__c = ''
                    obj.Speed__c = null
                    obj.Material_Weight_Sample_1__c = null
                    obj.Material_Weight_Sample_2__c = null
                    obj.Material_Weight_Sample_3__c = null
                    obj.Material_Weight_Sample_4__c = null
                    obj.Capacity_Gradation__c = null
                    obj.Capacity_TPH__c = null
                    obj.Capacity_Percentage__c = null
                    obj.Sample_1_tph__c = null
                    obj.Sample_1_Percentage__c = null
                    obj.Sample_2_tph__c = null
                    obj.Sample_2_Percentage__c = null
                    obj.Plant_Performance_Report__c = this.recordId;

                    rowNumber++;
                    this.checklistRecords.push(obj);
                }
                // console.log(JSON.stringify(this.checklistRecords));
            } else if (error) {
                console.log(JSON.stringify(error));
                this.recordTypeName = '';
                this.error = error;
            }
            this.isLoading = false;
        }
    }

    handleInputChange(event){
        this.displayFooter = true;
        let colName = event.target.dataset.colname;
        // console.log('colName : ' + colName);

        let obj = {};
        obj.Id = event.target.dataset.recid;
        obj.slNo = event.target.dataset.slno;
        obj.Plant_Performance_Report__c = this.recordId;

        const rowNo = this.draftValues.findIndex(element => element.slNo === event.target.dataset.slno);
        // console.log('rowNo : ' + rowNo);

        if(colName === 'bcNumber'){
            this.addColumnValues(rowNo, 'BC_Number__c', event.target.value, obj)
        }
        else if(colName === 'conveyorIdentification'){
            this.addColumnValues(rowNo, 'Conveyor_Identification__c', event.target.value, obj)
        }
        else if(colName === 'sampleProductName'){
            this.addColumnValues(rowNo, 'Sample_Product_Name__c', event.target.value, obj)
        }
        else if(colName === 'speed'){
            this.addColumnValues(rowNo, 'Speed__c', Number(event.target.value), obj)
        }
        else if(colName === 'sample1'){
            this.addColumnValues(rowNo, 'Material_Weight_Sample_1__c', Number(event.target.value), obj)
        }
        else if(colName === 'sample2'){
            this.addColumnValues(rowNo, 'Material_Weight_Sample_2__c', Number(event.target.value), obj)
        }
        else if(colName === 'sample3'){
            this.addColumnValues(rowNo, 'Material_Weight_Sample_3__c', Number(event.target.value), obj)
        }
        else if(colName === 'sample4'){
            this.addColumnValues(rowNo, 'Material_Weight_Sample_4__c', Number(event.target.value), obj)
        }
        else if(colName === 'gradation'){
            this.addColumnValues(rowNo, 'Capacity_Gradation__c', event.target.value, obj)
        }
        else if(colName === 'capacityTPH'){
            this.addColumnValues(rowNo, 'Capacity_TPH__c', Number(event.target.value), obj)
        }
        else if(colName === 'capacityPercentage'){
            this.addColumnValues(rowNo, 'Capacity_Percentage__c', Number(event.target.value), obj)
        }
        else if(colName === 'sample2tph'){
            this.addColumnValues(rowNo, 'Sample_2_tph__c', Number(event.target.value), obj)
        }
        else if(colName === 'sample2Percentage'){
            this.addColumnValues(rowNo, 'Sample_2_Percentage__c', Number(event.target.value), obj)
        }
        else if(colName === 'sample1tph'){
            this.addColumnValues(rowNo, 'Sample_1_tph__c', Number(event.target.value), obj)
        }
        else if(colName === 'sample1Percentage'){
            this.addColumnValues(rowNo, 'Sample_1_Percentage__c', Number(event.target.value), obj)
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

    handleSave(){
        this.isLoading = true;
        let sMessage = '';
        let toBeUpdate = [];
        this.draftValues.forEach((element) => {
            if((element.BC_Number__c !== undefined && element.BC_Number__c.length > 0) || (element.Conveyor_Identification__c !== undefined && element.Conveyor_Identification__c.length > 0) || (element.Sample_Product_Name__c !== undefined && element.Sample_Product_Name__c.length > 0) || (element.Speed__c !== undefined && element.Speed__c > 0)
            || (element.Material_Weight_Sample_1__c !== undefined && element.Material_Weight_Sample_1__c > 0) || (element.Material_Weight_Sample_2__c !== undefined && element.Material_Weight_Sample_2__c > 0) || (element.Material_Weight_Sample_3__c !== undefined && element.Material_Weight_Sample_3__c > 0) || (element.Material_Weight_Sample_4__c !== undefined && element.Material_Weight_Sample_4__c > 0)
            || (element.Capacity_Gradation__c !== undefined && element.Capacity_Gradation__c.length > 0) || (element.Capacity_TPH__c !== undefined && element.Capacity_TPH__c > 0) || (element.Capacity_Percentage__c !== undefined && element.Capacity_Percentage__c > 0) || (element.Sample_1_Percentage__c !== undefined && element.Sample_1_Percentage__c > 0) || (element.Sample_1_tph__c !== undefined && element.Sample_1_tph__c > 0)
            || (element.Sample_2_Percentage__c !== undefined && element.Sample_2_Percentage__c > 0) || (element.Sample_2_tph__c !== undefined && element.Sample_2_tph__c > 0)
            ){
                toBeUpdate.push(element);
            }
        })  
        if(toBeUpdate.length > 0){
            upsertChecklistRecords({recordList : toBeUpdate})
            .then((data) => {
                // console.log('result : ' + JSON.stringify(data));
                if(data.isSuccess === true){
                    this.draftValues = [];
                    sMessage = 'Record have been updated successfuly';
                    this.showToastNotification('Success!', sMessage, 'success');
                    this.isLoading = false;
                    this.displayFooter = false;
                }
                else{
                    sMessage = 'Failed to save record(s). Try again';
                    this.showToastNotification('Error!', sMessage, 'error');
                }
                window.location.reload();
            })
        }
        else{
            this.draftValues = [];
            sMessage = 'No record was updated';
            this.showToastNotification('Info!', sMessage, 'info');
            this.isLoading = false;
            this.displayFooter = false;
        }        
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