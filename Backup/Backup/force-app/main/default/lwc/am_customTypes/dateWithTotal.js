import { LightningElement, api } from 'lwc';
export default class DateWithTotal extends LightningElement {
    @api value;
    @api typeAttributes;
}