import { api,LightningElement,wire } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import TCS_FIELD from "@salesforce/schema/Order.TCS__c";
import GST_FIELD from "@salesforce/schema/Order.Tax__c";
import TotalPrice from "@salesforce/schema/Order.LineItems_Total__c";
import CurrencyIsoCode from "@salesforce/schema/Order.CurrencyIsoCode";
import Asking_Price__c from "@salesforce/schema/Order.Asking_Price__c";
import Approval_Status__c from "@salesforce/schema/Order.Approval_Status__c";

import { CloseActionScreenEvent } from 'lightning/actions';

const fields = [TCS_FIELD, GST_FIELD,TotalPrice,CurrencyIsoCode,Asking_Price__c,Approval_Status__c];
import getOrderItems from '@salesforce/apex/AM_ProformaDiscountCalculationController.getOrderItems';
import getTaxValuesForOrder from '@salesforce/apex/AM_ProformaDiscountCalculationController.getTaxValuesForOrder';
import changeDiscountValues from '@salesforce/apex/AM_ProformaDiscountCalculationController.changeDiscountValues';
import applyDiscountToOrder from '@salesforce/apex/AM_ProformaDiscountCalculationController.applyDiscountToOrder';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import Proforma_Discount_Calculation from '@salesforce/label/c.Proforma_Discount_Calculation';
import Customer_Asking_Price from '@salesforce/label/c.Customer_Asking_Price';
import Line_Item_Total from '@salesforce/label/c.Line_Item_Total';
import Expected_Line_Item_Total from '@salesforce/label/c.Expected_Line_Item_Total';
import GST_Value from '@salesforce/label/c.GST_Value';
import TCS_Value from '@salesforce/label/c.TCS_Value';
import GrandTotal from '@salesforce/label/c.GrandTotal';
import Error_Sys_Admin_Contact from '@salesforce/label/c.Error_Sys_Admin_Contact';
import Discount_Applied from '@salesforce/label/c.Discount_Applied';
import Success_Msg from '@salesforce/label/c.Success_Msg';
import Error_Message from '@salesforce/label/c.Error_Message';





const columns = [
    { label: 'Product Name', fieldName: 'productName', type: 'text' },
    { label: 'Item Category', fieldName: 'itemCategory', type: 'text' },
    { label: 'List Price', fieldName: 'listPrice', type: 'currency'},
    { label: 'Min %', fieldName: 'minDiscount', type: 'percentage' },
    { label: 'Max %', fieldName: 'maxDiscount', type: 'percentage' },
    { label: 'Applied %', fieldName: 'appliedDiscount', type: 'percentage',editable: true ,cellAttributes:{
        class:{fieldName:'discountColor'}
    }},
    { label: 'Total', fieldName: 'totalAmount', type: 'currency' },
];

export default class Am_ProformaInvoiceDiscountCalculation extends LightningElement {

    label = {
        Proforma_Discount_Calculation,
        Customer_Asking_Price,
        Line_Item_Total,
        Expected_Line_Item_Total,
        GST_Value,
        TCS_Value,
        GrandTotal,
        Error_Sys_Admin_Contact,
        Discount_Applied,
        Success_Msg,
        Error_Message
    };


    @api recordId;
    askingPrice = 0; 
    data = [];
    columns = columns;
    showCalculationTable = false;
    gst;
    tcs;
    tcsValue;
    gstValue;
    lineItemTotal;
    grandTotal;
    expectedLineItemTotal;
    saveDraftValues = [];
    orderStatus;

    @wire(getRecord, {
        recordId: "$recordId",
        fields
      })
      order({ error, data }) {
        if (data) {
            this.askingPrice = getFieldValue(data,Asking_Price__c);
            this.tcsVal = getFieldValue(data,TCS_FIELD)
            this.gstVal = getFieldValue(data,GST_FIELD)
            this.TotalPrice = getFieldValue(data,TotalPrice)
            this.CurrencyIsoCode = getFieldValue(data,CurrencyIsoCode)
            this.orderStatus = getFieldValue(data,Approval_Status__c)

            if(this.CurrencyIsoCode){
                const listPriceColumnIndex =   this.columns.findIndex(col => col.fieldName === 'listPrice');
                if (listPriceColumnIndex !== -1) {
                    this.columns[listPriceColumnIndex].typeAttributes = { currencyCode: this.CurrencyIsoCode };
                }
                const totalPriceColumnIndex =   this.columns.findIndex(col => col.fieldName === 'totalAmount');
                if (listPriceColumnIndex !== -1) {
                    this.columns[totalPriceColumnIndex].typeAttributes = { currencyCode: this.CurrencyIsoCode };
                }
            }
        } else if (error) {
            this.dispatchEvent(new CloseActionScreenEvent());
                const event = new ShowToastEvent({
                    title: this.label.Error_Message,
                    message: this.label.Error_Sys_Admin_Contact,
                    variant: this.label.Error_Message
                });
                this.dispatchEvent(event);
            // Handle error if needed
            console.error('Error fetching record', error);
        }
    }

    get shouldShowButton() {
        const orderStatus = this.orderStatus;
        const hideStatuses = ['Verification Pending', 'Pending Approval'];
        return !hideStatuses.includes(orderStatus);
    }



    handlePriceChange(event) {
        this.askingPrice = event.target.value;
    }
    handleClick(){
        this.showCalculationTable = true;
        this.data = [];
        console.log('this.askingPrice'+this.askingPrice);
        getOrderItems({recordId:this.recordId,customerAskingPrice:this.askingPrice,gst:this.gstVal,tcs:this.tcsVal,TotalPrice:this.TotalPrice})
            .then((data) => {
                this.getQuoteValues(data);

            })
            .catch((error) => {
                this.dispatchEvent(new CloseActionScreenEvent());
                const event = new ShowToastEvent({
                    title: this.label.Error_Message,
                    message: this.label.Error_Sys_Admin_Contact,
                    variant: this.label.Error_Message
                });
                this.dispatchEvent(event);
            })
        
    }

    
    

    getQuoteValues(dataValue){
        console.log('dataValue'+JSON.stringify(dataValue));
        getTaxValuesForOrder({customerAskingPrice:this.askingPrice,gst:this.gstVal,tcs:this.tcsVal,orderItemWrapper:dataValue})
            .then((data) => {
                console.log('data'+data)
                console.log('CurrencyIsoCode'+this.CurrencyIsoCode)
                this.tcsValue = data.tcsAmount;
                this.gstValue = data.gstAmount;
                this.grandTotal = data.grandTotal;
                this.expectedLineItemTotal = data.expectedLineItemTotal;
                this.lineItemTotal = data.actuallineItemTotal;

                dataValue.forEach(wrapper => {
                    let numericMinDiscount = parseFloat(wrapper.minDiscount);
                    let numericMaxDiscount = parseFloat(wrapper.maxDiscount);
                    let numericAppliedDiscount = parseFloat(wrapper.appliedDiscount);
                    wrapper.appliedDiscount = numericAppliedDiscount.toFixed(2);
                    wrapper.minDiscount = numericMinDiscount.toFixed(2);
                    wrapper.maxDiscount = numericMaxDiscount.toFixed(2);

                    if (numericAppliedDiscount === 0) {
                        wrapper.discountColor = '';
                    } else if (numericAppliedDiscount >= numericMinDiscount && numericAppliedDiscount <= numericMaxDiscount) {
                        wrapper.discountColor = '';
                    } else {
                        wrapper.discountColor = 'slds-text-color_error'; 
                    }
        

                });
                this.data = dataValue;

                


            })
            .catch((error) => {
                this.dispatchEvent(new CloseActionScreenEvent());
                const event = new ShowToastEvent({
                    title: this.label.Error_Message,
                    message: this.label.Error_Sys_Admin_Contact,
                    variant: this.label.Error_Message
                });
                this.dispatchEvent(event);
                console.log('error'+JSON.stringify(error))
            })
    }


    handleSave(event) {
        const records = event.detail.draftValues.slice();
        var fields;

    records.forEach((draftValue, index) => {
        fields = Object.assign({}, draftValue);
    });
    changeDiscountValues({records:records,orderItemWrapper:this.data})
            .then((data) => {
                this.getQuoteValues(data)
                this.saveDraftValues = []


            })
            .catch((error) => {
                this.dispatchEvent(new CloseActionScreenEvent());
                const event = new ShowToastEvent({
                    title: this.label.Error_Message,
                    message: this.label.Error_Sys_Admin_Contact,
                    variant: this.label.Error_Message
                });
                this.dispatchEvent(event);
                console.log('error'+JSON.stringify(error))
            })


    console.log('records'+JSON.stringify(records));
    }

    handleDiscountApply(){
        applyDiscountToOrder({orderItemWrapper:this.data,recordId:this.recordId,askingPrice:this.askingPrice})
            .then((data) => {
                this.dispatchEvent(new CloseActionScreenEvent());
                const event = new ShowToastEvent({
                    title: this.label.Success_Msg,
                    message: this.label.Discount_Applied,
                    variant: this.label.Success_Msg
                });
                this.dispatchEvent(event);

                setTimeout(() => {
                    location.reload(); 
                }, 2000);

            })
            .catch((error) => {
                this.dispatchEvent(new CloseActionScreenEvent());
                const event = new ShowToastEvent({
                    title: this.label.Error_Message,
                    message: this.label.Error_Sys_Admin_Contact,
                    variant: this.label.Error_Message
                });
                this.dispatchEvent(event);
                console.log('error'+JSON.stringify(error))
            })
    }
}