import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import updateUserCurrentLocation from '@salesforce/apex/AM_UserLocationController.updateUserCurrentLocation';
import USER_ID from '@salesforce/user/Id';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class UpdateUserCurrentLocationLWC extends LightningElement {
    @track markerVar = [];
    userId = USER_ID;

    @wire(CurrentPageReference)
    currentPageReference;

    connectedCallback() {
        this.getCurrentLocation();
    }

    getCurrentLocation() {
        if (navigator.geolocation) {
            console.log('Fetching Current Location...');
            navigator.geolocation.getCurrentPosition(
                position => {
                    const latVal = position.coords.latitude;
                    const longVal = position.coords.longitude;
                    this.markerVar = [
                        {
                            location: {
                                Latitude: latVal,
                                Longitude: longVal
                            },
                            title: 'Your Current Location'
                        }
                    ];
                },
                error => {
                    console.error('Error fetching location:', error);
                }
            );
        } else {
            console.error('Geolocation is not supported by this browser.');
        }
    }

    handleUpdateLocation() {
        if (navigator.geolocation) {
            navigator.geolocation.getCurrentPosition(
                position => {
                    const latVal = position.coords.latitude;
                    const longVal = position.coords.longitude;

                    const currentDateTime = new Date();

                    const istDateTime = new Date(currentDateTime.getTime() + 5.5 * 60 * 60 * 1000);

                    const formattedDate = istDateTime.toISOString().slice(0, 19).replace('T', ' ');

                    updateUserCurrentLocation({
                        userId: this.userId,
                        latitude: latVal.toString(),
                        longitude: longVal.toString(),
                        timestamp: formattedDate
                    })
                    .then(result => {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Success',
                                message: 'Your location has been updated successfully!',
                                variant: 'success',
                                mode: 'dismissable'
                            })
                        );
                    })
                    .catch(error => {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error',
                                message: 'There was an error updating your location.',
                                variant: 'error',
                                mode: 'dismissable'
                            })
                        );
                        console.error('Error updating location:', error);
                    });
                },
                error => {
                    console.error('Error getting current location:', error);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: 'Unable to retrieve your location.',
                            variant: 'error',
                            mode: 'dismissable'
                        })
                    );
                }
            );
        } else {
            console.error('Geolocation is not supported by this browser.');
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Geolocation is not supported by this browser.',
                    variant: 'error',
                    mode: 'dismissable'
                })
            );
        }
    }

    showSuccessToast() {
        const event = new ShowToastEvent({
            title: 'Success',
            message: 'Your location has been updated successfully!',
            variant: 'success',
            mode: 'dismissable'
        });
        this.dispatchEvent(event);
    }
}