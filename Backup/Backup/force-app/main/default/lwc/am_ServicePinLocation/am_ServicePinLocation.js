import { LightningElement,wire,api } from 'lwc';
import getLocationDetailsForService from '@salesforce/apex/AM_PinLocationController.getLocationDetailsForService';
import updateExitLocation from '@salesforce/apex/AM_PinLocationController.updateExitLocation';
import updateEntryLocation from '@salesforce/apex/AM_PinLocationController.updateEntryLocation';
import MarkerTitle from '@salesforce/label/c.PinLocationMarkerTitle';
import MarkerExecutiveDescription from '@salesforce/label/c.PinLocationMarkerDescription1';
import MarkerOfficeDescription from '@salesforce/label/c.PinLocationMarkerDescription2';
import SuccessMessage from '@salesforce/label/c.PinLocationSuccessMessage';
import ErrorMessage from '@salesforce/label/c.PinLocationErrorMessage';
import Error from '@salesforce/label/c.Error';
import Success from '@salesforce/label/c.Success';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Am_ServicePinLocation extends LightningElement {
    mapMarkers;
    zoomLevel = 15;
    userLatitude;
    userLongitude;
    error;
    type;
    label = {
        MarkerTitle,
        MarkerExecutiveDescription,
        MarkerOfficeDescription,
        SuccessMessage,
        ErrorMessage,
        Error,
        Success
    }
    @api recordId
    @wire(getLocationDetailsForService, {recordId: '$recordId'})
    getLocation({data, error}){
        if(data){
            //console.log('Data : ' + JSON.stringify(data));
            if(data.isSuccess == true){
                if(data.result.Entry_Location__Latitude__s != undefined){
                    this.mapMarkers = [
                        {
                            location: {
                                Latitude: data.result.Entry_Location__Latitude__s,
                                Longitude: data.result.Entry_Location__Longitude__s,
                            },
                            title: 'Engineer Entry Pinned Location',
                            description: this.label.MarkerExecutiveDescription, //escape the apostrophe in the string using &#39;
                        },{
                            location: {
                                Latitude: data.result.Exit_Location__Latitude__s,
                                Longitude: data.result.Exit_Location__Longitude__s,
                            },
                            title: 'Engineer Exit Pinned Location',
                            description: this.label.MarkerExecutiveDescription, //escape the apostrophe in the string using &#39;
                        }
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
    handleCreateEntryClick(){
        if ("geolocation" in navigator) {
            navigator.geolocation.getCurrentPosition(
                (position) => {
                    this.userLatitude = position.coords.latitude;
                    this.userLongitude = position.coords.longitude;
                    this.type = 'entry';
                    this.updateLocationField();
                },
                (error) => {
                    this.showToast(this.label.Error, data.errorMsg, this.label.Error);
                }
            );
        }
    }
    handleCreateExitClick(){
        if ("geolocation" in navigator) {
            navigator.geolocation.getCurrentPosition(
                (position) => {
                    this.userLatitude = position.coords.latitude;
                    this.userLongitude = position.coords.longitude;
                    this.type = 'exit';
                    this.updateLocationField();
                },
                (error) => {
                    this.showToast(this.label.Error, data.errorMsg, this.label.Error);
                }
            );
        }
    }

    updateLocationField() {
        if(this.type == 'entry'){
            updateEntryLocation({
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
        }else if(this.type == 'exit'){
            updateExitLocation({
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