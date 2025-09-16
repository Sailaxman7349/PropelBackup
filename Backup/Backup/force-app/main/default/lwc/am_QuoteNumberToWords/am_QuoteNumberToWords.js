import { api,wire,LightningElement } from 'lwc';
import getValuesInWordsForMultipleCurrencies from '@salesforce/apex/NumberToWordConvertion.getValuesInWordsForMultipleCurrencies';
import { getRecord } from 'lightning/uiRecordApi';
const FIELDS = ['Quote.Discounted_Total__c','Quote.CurrencyIsoCode'];


export default class am_QuoteNumberToWords extends LightningElement {
    @api recordId;
    quote;
    error;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredQuote({ data, error }) {
        if (data) {
            this.quote = data;
            console.log('quote'+JSON.stringify(this.quote))
            if (this.quote &&  this.quote.fields) {
                        const totalField = this.quote.fields.Discounted_Total__c;
                        const currency = this.quote.fields.CurrencyIsoCode;
                        if (totalField) {
                            const numericValue = totalField.value;
                            const currencyValue = currency.value;
                            
            
                            getValuesInWordsForMultipleCurrencies({ numberValue: numericValue,currencyIsoCode : currencyValue })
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