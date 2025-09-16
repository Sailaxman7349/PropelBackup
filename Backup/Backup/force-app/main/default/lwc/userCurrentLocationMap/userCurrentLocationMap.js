import { LightningElement, track, wire, api } from 'lwc';
import getLocationById from '@salesforce/apex/AM_UserLocationController.getLocationById';

export default class UserCurrentLocationMap extends LightningElement {
    @api recordId;
    @track markerVar = [];

    connectedCallback() {
        console.log('Connected callback invoked. recordId:', this.recordId);
    }


    @wire(getLocationById, { recordId: '$recordId' })
    userLocation({ error, data }) {
        console.log('data1'+data);
        if (data) {
            console.log('data2'+data);
            this.markerVar = [{
                location: {
                    Latitude: data.Latitude__c,
                    Longitude: data.Longitude__c
                },
                title: 'Location'
            }];
            console.log('Marker variable updated:', this.markerVar);
        } else if (error) {
            console.error('Error fetching location:', error);
        }
    }
}