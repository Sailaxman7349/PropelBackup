import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';
import SuccessMessage from '@salesforce/label/c.LocationUpdateSuccessMessage';
import SuccessTitle from '@salesforce/label/c.LocationUpdateSuccessTitle';
import ErrorTitle from '@salesforce/label/c.LocationUpdateErrorTitle';
import ProgressMessage from '@salesforce/label/c.LocationUpdateProgressMessage';
import updateGeoLocation from '@salesforce/apex/UpdateCompanyLocationController.updateGeoLocation';

export default class UpdateCompanyLocation extends LightningElement {
    @api recordId
    latitude
    longitude

    _title
    message
    variant

    label = {
        SuccessMessage,
        ErrorTitle,
        SuccessTitle,
        ProgressMessage
    }

    connectedCallback(){
        navigator.geolocation.getCurrentPosition(position => {
            this.latitude = position.coords.latitude;
            this.longitude = position.coords.longitude;
            this.updateLocationField();
        })
    }

    updateLocationField(){
        updateGeoLocation({recordId: this.recordId, latitude: this.latitude, longitude: this.longitude})
        .then((data) => {
            if(data.isSuccess == true){
                this._title = this.label.SuccessTitle
                this.message = this.label.SuccessMessage
                this.variant = 'success'

                this.closeQuickAction();
                this.showNotification();
                getRecordNotifyChange([{ recordId: this.recordId }]);
            }
            else if(data.isSuccess == false){
                this._title = this.label.ErrorTitle
                this.message = data.errorMsg
                this.variant = 'error'

                this.closeQuickAction();
                this.showNotification();
                getRecordNotifyChange([{ recordId: this.recordId }]);
            }
        })
        .catch((error) => {
            this._title = this.label.ErrorTitle
            this.message = error.body.message
            this.variant = 'error'

            this.closeQuickAction();
            this.showNotification();
            getRecordNotifyChange([{ recordId: this.recordId }]);
        })
    }

    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    showNotification() {
        const evt = new ShowToastEvent({
            title: this._title,
            message: this.message,
            variant: this.variant,
        });
        this.dispatchEvent(evt);
    }
}