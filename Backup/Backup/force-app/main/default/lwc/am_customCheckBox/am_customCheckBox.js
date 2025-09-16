import { LightningElement,api,track } from 'lwc';

export default class Am_customCheckBox extends LightningElement {
    @api columnName;
    @api recordId;
    @api value;
    @api isDisabled;
    handleChange(event) {
       this.value = event.target.checked;
       this.dispatchEvent(new CustomEvent('booleanchanged', {
        composed: true,
        bubbles: true,
        cancelable: true,
        detail: {
            value: {value: event.target.checked,id :this.recordId,column : this.columnName},
        }
    }));
    }
}