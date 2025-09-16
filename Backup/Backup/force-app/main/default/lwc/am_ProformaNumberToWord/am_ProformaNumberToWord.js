import { api,wire,LightningElement } from 'lwc';
import getValuesInWordsForMultipleCurrencies from '@salesforce/apex/NumberToWordConvertion.getValuesInWordsForMultipleCurrencies';
import { getRecord } from 'lightning/uiRecordApi';
const FIELDS = ['Order.Grand_Total__c','Order.CurrencyIsoCode'];

export default class Am_ProformaNumberToWord extends LightningElement {
    @api recordId;
    order;
    error;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredorder({ data, error }) {
        if (data) {
            this.order = data;
            console.log('order'+JSON.stringify(this.order))
            if (this.order &&  this.order.fields) {
                        const totalField = this.order.fields.Grand_Total__c;
                        const currency = this.order.fields.CurrencyIsoCode;
                        if (totalField) {
                            const numericValue = totalField.value;
                            const currencyValue = currency.value;
            
                            getValuesInWordsForMultipleCurrencies({ numberValue: numericValue,currencyIsoCode : currencyValue  })
                                .then(result => {
                                    console.log('result: ', result);
                                    this.wordsValue = result;
                                })
                                .catch(error => {
                                    console.log('Error calling Apex method: ', error);
                                });
                        }
                    }
        } else if (error) {
            console.error('Error loading record: ', error);
            this.error = error;
        }
    }

    wordsValue;

    
}