import { LightningElement,api } from 'lwc';

export default class Am_richText extends LightningElement {
    @api value;
    handleChange(event) {
        this.value = event.target.value;
    }
}