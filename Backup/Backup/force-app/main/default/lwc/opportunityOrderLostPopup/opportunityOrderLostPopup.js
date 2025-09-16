import { LightningElement, track, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { updateRecord } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';

// Field API Names
const OPPORTUNITY_STAGE = 'StageName';
const OPPORTUNITY_LOST_REASON_FIELD = 'Order_Lost_Reason__c';
const CUSTOMER_DIS_SATISFIED_REASON_FIELD = 'Customer_Dissatified__c';
const CUSTOMER_DIS_SATISFIED_OTHER_REASON_FIELD = 'Customer_Dis_satified_Other_Reason__c';
const OTHER_REASON_FIELD = 'Other_Reason__c';

export default class OrderLostReasons extends NavigationMixin(LightningElement) {
    @api recordId; // Record ID of the Opportunity
    @track opportunityLostReason = '';
    @track customerDisSatisfiedReason = '';
    @track customerDisSatisfiedOtherReason = '';
    @track otherReason = '';
    opportunityStage = ''; 

    opportunityStageOptions = [
        {label: 'Opportunity Lost Request Approval', value: 'Opportunity Lost Request Approval'},
        { label: 'Closed Won', value: 'Closed Won' },
        //{ label: 'Closed Lost', value: 'Closed Lost' },
        { label: 'Closed Future', value: 'Closed Future' },
        { label: 'Closed Suspended', value: 'Closed Suspended' },
        { label: 'Closed Dropped', value: 'Closed Dropped' },
        { label: 'Closed Hold', value: 'Closed Hold' },
        { label: 'Closed Obsolete', value: 'Closed Obsolete' }
    ];

    // Options for Order Lost Reason
    opportunityLostReasonOptions = [
        { label: 'Customer Dis-satisfied', value: 'Customer Dis-satisfied' },
        { label: 'Price', value: 'Price' },
        { label: 'Brand Preference', value: 'Brand Preference' },
        { label: 'Customer Preference', value: 'Customer Preference' },
        { label: 'Propel Reach not on-time', value: 'Propel Reach not on-time' },
        { label: 'Bad Referral from Propel Customer', value: 'Bad Referral from Propel Customer' },
        { label: 'Bad Referral in the area', value: 'Bad Referral in the area' },
        { label: 'Commercial Transaction', value: 'Commercial Transaction' },
        { label: 'Commercial Terms & Conditions', value: 'Commercial Terms & Conditions' },
        { label: 'Not in Propel Scope', value: 'Not in Propel Scope' },
        { label: 'Others', value: 'Others' }
    ];

    // Options for Customer Dis-satisfied Reasons
    customerDisSatisfiedReasonOptions = [
        { label: 'Service', value: 'Service' },
        { label: 'Spares', value: 'Spares' },
        { label: 'Sales', value: 'Sales' },
        { label: 'Production', value: 'Production' },
        { label: 'Plant Performance', value: 'Plant Performance' },
        { label: 'Machine Quality', value: 'Machine Quality' },
        { label: 'Delivery Commitment', value: 'Delivery Commitment' },
        { label: 'Others', value: 'Others' }
    ];

    // Getters for Conditional Rendering
    get showClosedLost() {
        return this.opportunityStage === 'Opportunity Lost Request Approval';
    }

    get showCustomerDisSatisfiedReasons() {
        return this.opportunityLostReason === 'Customer Dis-satisfied';
    }

    get showCustomerDisSatisfiedOtherReason() {
        return this.customerDisSatisfiedReason === 'Others';
    }

    get showOtherReason() {
        return this.opportunityLostReason === 'Others';
    }

    // Handlers for Change Events
    handleopportunityStageChange(event) {
        this.opportunityStage = event.detail.value;
    }

    handleOpportunityLostReasonChange(event) {
        this.opportunityLostReason = event.detail.value;
    }

    handleCustomerDisSatisfiedChange(event) {
        this.customerDisSatisfiedReason = event.detail.value;
    }

    handleCustomerDisSatisfiedOtherReasonChange(event) {
        this.customerDisSatisfiedOtherReason = event.target.value;
    }

    handleOtherReasonChange(event) {
        this.otherReason = event.target.value;
    }

    handleSave() {
        // Prepare record for update
        const fields = {};
        fields.Id = this.recordId;
        fields[OPPORTUNITY_LOST_REASON_FIELD] = this.opportunityLostReason;
        fields[OPPORTUNITY_STAGE] = this.opportunityStage;

        let allValid = true;

        // Validation logic
        if (this.opportunityStage === 'Opportunity Lost Request Approval') {
            if (!this.opportunityLostReason) {
                allValid = false;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Validation Error',
                        message: 'Please select an Opportunity Lost Reason.',
                        variant: 'error',
                    })
                );
            }
        }

        if (this.opportunityLostReason === 'Customer Dis-satisfied') {
            if (!this.customerDisSatisfiedReason) {
                allValid = false;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Validation Error',
                        message: "Please select a Customer Dis-satisfied Reason.",
                        variant: "error",
                    })
                );
            }
            if (this.customerDisSatisfiedReason === "Others" && !this.customerDisSatisfiedOtherReason) {
                allValid = false;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "Validation Error",
                        message:
                            "Please provide a reason for \"Customer Dis-satisfied Other Reason\".",
                        variant: "error",
                    })
                );
            }
        }

        if (this.opportunityLostReason === "Others" && !this.otherReason) {
            allValid = false;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Validation Error",
                    message:
                        "Please provide a reason for \"Other Reason\".",
                    variant:
                        "error",
                })
            );
        }

        if (!allValid) {
            return; // Exit early if validation fails
        }

        // Additional logic for Customer Dis-satisfied reasons (if needed)
        if (this.opportunityLostReason === "Customer Dis-satisfied") {
            fields[CUSTOMER_DIS_SATISFIED_REASON_FIELD] =
                this.customerDisSatisfiedReason;
            if (this.customerDisSatisfiedReason === "Others") {
                fields[CUSTOMER_DIS_SATISFIED_OTHER_REASON_FIELD] =
                    this.customerDisSatisfiedOtherReason;
            }
        }

        if (this.opportunityLostReason === "Others") {
            fields[OTHER_REASON_FIELD] = this.otherReason;
        }

        // Attempt record update
        updateRecord({ fields })
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "Success",
                        message:
                            "Record updated successfully",
                        variant:
                            "success",
                    })
                );

                // Navigate to the record page instead of reloading
                this[NavigationMixin.Navigate]({
                    type:
                        "standard__recordPage",
                    attributes:
                        {
                            recordId:
                                this.recordId,
                            objectApiName:
                                "Opportunity", // Change as per your object API name
                            actionName:
                                "view",
                        },
                });
            })
            .catch((error) => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title:
                            "Error updating record",
                        message:
                            error.body.output.errors[0].message,
                        variant:
                            "error",
                    })
                );
                console.log("Error fetched" + JSON.stringify(error));
            });

        console.log("Fields to Update:", JSON.stringify(fields));
    }
}