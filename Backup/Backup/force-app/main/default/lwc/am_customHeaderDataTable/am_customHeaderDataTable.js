import { LightningElement,api } from 'lwc';

export default class Am_customHeaderDataTable extends LightningElement {
    @api label;

    handleButtonClick() {
        const event = new CustomEvent('buttonclick');
        this.dispatchEvent(event);
    }
}