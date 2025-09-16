import { LightningElement, track } from 'lwc';
import getBillingBlockDetails from '@salesforce/apex/AM_GetCustomerSAPBillingBlock.getBillingBlockDetails';

export default class GetCustomerBillingBlockDetails extends LightningElement {
    @track showData = false;
    @track errorMessage = '';
    @track newCustomerCode = '';
    @track selectedDate = '';
    @track selectedcategoryOptions = [];
    @track data;
    @track columns = [
        { label: 'Mandt', fieldName: 'MANDT',initialWidth: 100 },
        { label: 'Customer', fieldName: 'CUSTOMER',initialWidth: 100 },
        { label: 'Name', fieldName: 'NAME1',initialWidth: 150 },
        { label: 'City', fieldName: 'CITY',initialWidth: 100 },
        { label: 'Region', fieldName: 'REGION',initialWidth: 100 },
        { label: 'LC Amount', fieldName: 'LC_AMOUNT',initialWidth: 150},
        { label: 'Amount Doc. Curr.', fieldName: 'AMT_DOCCUR',initialWidth: 200 },
        { label: 'Division', fieldName: 'DIVISION',initialWidth: 100 },
        { label: '30 Days', fieldName: 'DAT30',initialWidth: 100 },
        { label: '60 Days', fieldName: 'DAT60',initialWidth: 100 },
        { label: '90 Days', fieldName: 'DAT90',initialWidth: 100 },
        { label: '120 Days', fieldName: 'DAT120',initialWidth: 100 },
        { label: '120 Days A', fieldName: 'DAT120A',initialWidth: 120 },
        { label: 'Days', fieldName: 'DAYS' ,initialWidth: 100}
    ];

    @track categoryOptions = [
        { label: 'EQ', value: 'EQ' },
        { label: 'SP', value: 'SP' },
        { label: 'SE', value: 'SE' },
        { label: 'OT', value: 'OT' }
    ];

    handleCustomerCodeChange(event) {
        this.newCustomerCode = event.target.value;
    }

    handleDateChange(event) {
        this.selectedDate = event.target.value;
        console.log('Selected Date:', this.selectedDate);
    }

    handlecategoryOptionsChange(event) {
        this.selectedcategoryOptions = event.detail.value;
        console.log('Selected Category:', this.selectedcategoryOptions);
    }
    
    fetchDetails() {
        const selectParam = this.selectedcategoryOptions.join(',');

        getBillingBlockDetails({
            dateParam: this.selectedDate,
            selectParam: selectParam,
            kunnrParam: this.newCustomerCode
        })
        .then(result => {
            if (result && result.result && result.result.length > 0) {
                this.data = result.result;
                this.showData = true;
                this.errorMessage = '';
            } else {
                this.showData = false;
                this.errorMessage = 'No Details Found';
            }
            console.log('Data:', JSON.stringify(this.data));
        })
        .catch(error => {
            console.error('Error:', error);
            this.errorMessage = 'Error retrieving data';
        });
    }

    clearAll() {
        this.newCustomerCode = '';
        this.selectedDate = '';
        this.selectedcategoryOptions = [];
        this.data = [];
        this.errorMessage = '';
        this.showData = false;
    }
}