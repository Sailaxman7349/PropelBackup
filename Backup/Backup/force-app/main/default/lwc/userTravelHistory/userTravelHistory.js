import { LightningElement, track, wire } from 'lwc';
import getUsers from '@salesforce/apex/AM_UserLocationController.getUsers';
import getUserTravelHistory from '@salesforce/apex/AM_UserLocationController.getUserTravelHistory';

export default class UserTravelHistory extends LightningElement {
    @track userOptions = [];
    @track selectedUserId;
    @track selectedDate;
    @track markerVar = [];

    @wire(getUsers)
    wiredUsers({ error, data }) {
        if (data) {
            this.userOptions = data.map(user => ({
                label: user.Name,
                value: user.Id
            }));
        } else if (error) {
            console.error('Error fetching users:', error);
        }
    }

    handleUserChange(event) {
        this.selectedUserId = event.detail.value;
        this.fetchUserTravelHistory();
    }

    handleDateChange(event) {
        this.selectedDate = event.detail.value;
        this.fetchUserTravelHistory();
    }

    fetchUserTravelHistory() {
    if (this.selectedUserId && this.selectedDate) {
        getUserTravelHistory({ userId: this.selectedUserId, dateparam: this.selectedDate })
            .then(result => {
                this.markerVar = result.map(location => {
                    const timestamp = new Date(location.Timestamp__c);
                    const formattedDate = new Intl.DateTimeFormat('en-US', {
                        year: 'numeric',
                        month: '2-digit',
                        day: '2-digit',
                        hour: '2-digit',
                        minute: '2-digit',
                        hour12: true
                    }).format(timestamp);
                    
                    return {
                        location: {
                            Latitude: location.Latitude__c,
                            Longitude: location.Longitude__c
                        },
                        title: `${location.User__r.Name} Location on ${formattedDate}`
                    };
                });
            })
            .catch(error => {
                console.error('Error fetching travel history:', error);
            });
        }
    }
}