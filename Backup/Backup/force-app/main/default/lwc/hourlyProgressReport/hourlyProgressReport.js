import { LightningElement, api, wire } from 'lwc';
import getHourlyDetails from '@salesforce/apex/HourlyPlantStatusController.getHourlyDetails';
import updateHours from '@salesforce/apex/HourlyPlantStatusController.updateHours';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const columns = [
    { label: 'Time', fieldName: 'Time_Slots__c', wrapText:true },
    {
        label: 'Plant Status', fieldName: 'Plant_Status__c', type: 'PICKLIST', editable: true,
        typeAttributes: {
            options: { fieldName: 'statusOptions' },
            value: { fieldName: 'Plant_Status__c' },
            placeholder: "Select Options",
        } , wrapText:true
    },
    { label: 'Active Minutes', fieldName: 'Active_Minutes__c', editable: true , wrapText:true },
    { label: 'Inactive Minutes', fieldName: 'Inactive_Minutes__c', editable: true ,wrapText:true },
    { label: 'Remarks', fieldName: 'Remarks__c', editable: true ,wrapText:true }
];

export default class HourlyProgressReport extends LightningElement {

    hrs = {}
    @api recordId;
    columns = columns;
    data = []
    draft

    @wire(getHourlyDetails, { recordId: '$recordId' })
    wiredRecord({ data, error }) {

        if (data) {

            console.log('hi data');
            this.data = data;
            this.data = this.data.map(item => {
                return {
                    ...item,
                    statusOptions: [
                        { label: 'Active', value: 'Active' },
                        { label: 'Not Active', value: 'Not-Active' }
                    ]
                };
            });
        } else if (error) {
            console.log(JSON.stringify(error));
        }
    }


    handleSave(event) {
        console.log(JSON.stringify(event.detail.draftValues));

        updateHours({ hrs: event.detail.draftValues })
            .then(data => {
                if (data == 'ok') {
                    var sMessage = 'Record have been updated successfully';
                    this.showToastNotification('Success!', sMessage, 'success');
                    window.location.reload();
                } else {
                    var sMessage =data;
                    this.showToastNotification('Error!', sMessage, 'error');
                }

            })
            .catch(error => {
                console.log('Error' + JSON.stringify(error));
            });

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