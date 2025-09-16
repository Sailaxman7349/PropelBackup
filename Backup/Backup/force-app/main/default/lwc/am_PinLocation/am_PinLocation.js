import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getLocationDetails from '@salesforce/apex/AM_PinLocationController.getLocationDetails';
import updateLocation from '@salesforce/apex/AM_PinLocationController.updateLocation';
import MarkerTitle from '@salesforce/label/c.PinLocationMarkerTitle';
import MarkerExecutiveDescription from '@salesforce/label/c.PinLocationMarkerDescription1';
import MarkerOfficeDescription from '@salesforce/label/c.PinLocationMarkerDescription2';
import SuccessMessage from '@salesforce/label/c.PinLocationSuccessMessage';
import ErrorMessage from '@salesforce/label/c.PinLocationErrorMessage';
import Error from '@salesforce/label/c.Error';
import Success from '@salesforce/label/c.Success';

export default class PinLocation extends LightningElement {
    @api recordId // This will automatically receive the current record's Id
    error;
    mapMarkers;
    showMap;
    zoomLevel = 15;
    userLatitude;
    userLongitude;

    label = {
        MarkerTitle,
        MarkerExecutiveDescription,
        MarkerOfficeDescription,
        SuccessMessage,
        ErrorMessage,
        Error,
        Success
    }

    @wire(getLocationDetails, {recordId: '$recordId'})
    getLocation({data, error}){
        if(data){
            //console.log('Data : ' + JSON.stringify(data));
            if(data.isSuccess == true){
                if(data.result.Location__Latitude__s != undefined){
                    this.mapMarkers = [
                        {
                            location: {
                                Latitude: data.result.Location__Latitude__s,
                                Longitude: data.result.Location__Longitude__s,
                            },
                            title: this.label.MarkerTitle,
                            description: this.label.MarkerExecutiveDescription, //escape the apostrophe in the string using &#39;
                        },
                    ];
                }
                else{
                    this.mapMarkers = [
                        {
                            location: {  
                                Latitude: 11.031397142194981,
                                Longitude: 77.14449184615047,
                            },
                            title: this.label.MarkerTitle,
                            description:
                                this.label.MarkerOfficeDescription, //escape the apostrophe in the string using &#39;
                        },
                    ];
                }
            }
            else if(data.isSuccess == false){
                this.error = data.errorMsg;
                console.log('Error'+ this.error)
            }
            
        }
        else if(error){
            console.log('Error'+ error)
            this.error = error;
        }
    }
    
    handleClick(){
        if ("geolocation" in navigator) {
            navigator.geolocation.getCurrentPosition(
                (position) => {
                    this.userLatitude = position.coords.latitude;
                    this.userLongitude = position.coords.longitude;
                    this.updateLocationField();
                },
                (error) => {
                    console.error('Error getting location:', error);
                    this.showToast(this.label.Error, data.errorMsg, this.label.Error);
                }
            );
        }
    }

    updateLocationField() {
        // console.log('this.userLatitude : ' + this.userLatitude);
        // console.log('this.userLongitude : ' + this.userLongitude);
        updateLocation({
            recordId: this.recordId, // Use the current record's Id
            latitude: this.userLatitude,
            longitude: this.userLongitude
        })
        .then((data) => {
            if(data.isSuccess == true){
                this.showToast(this.label.Success, this.label.SuccessMessage, this.label.Success);
                window.location.reload();
            }
            else if(data.isSuccess == false){
                this.showToast(this.label.Error, data.errorMsg, this.label.Error);
            }
            
        })
        .catch(error => {
            console.error('Error updating location:',error);
            this.showToast(this.label.Error, this.label.ErrorMessage, this.label.Error);
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
            })
        );
    }
}