({
    emailQuote : function(cmp,quoteId) {
        console.log('Email Quote')
        var action = cmp.get("c.sendingAnEmail");
        var errorMessage = $A.get("$Label.c.Error_Sys_Admin_Contact");
        var successMessage = "Email Sent Successfully"
        action.setParams({
            quoteId: quoteId
                });
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state'+state)
            if (state === "SUCCESS") {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                        "message": successMessage,
                            "type": "success"
                                });
                toastEvent.fire();
                var navService = cmp.find("navService");
                var pageReference = {
                    type: 'standard__recordPage',
                        attributes: {
                            recordId: quoteId,
                                actionName: 'view'
                                    }
                };
                    navService.navigate(pageReference);
            }else{
                var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error",
                "message": errorMessage,
                "type": "error"
            });
            toastEvent.fire();
            }
            
        })
            
            
            $A.enqueueAction(action);
        
    },
    getQuoteStatus : function(cmp,quoteId) {
        return new Promise($A.getCallback(function(resolve, reject) {
            // Call the Apex class method
            var action = cmp.get("c.getQuoteStatus");
            action.setParams({
                quoteId: quoteId
            });

            // Add any parameters to the action if needed
            // action.setParams({/* parameterObject */});

            action.setCallback(this, function(response) {
                var state = response.getState();
                console.log(state);
                if (state === "SUCCESS") {
                    console.log('response'+JSON.stringify(response.getReturnValue()))
                    resolve(response.getReturnValue());
                } else {
                    // Reject the Promise with an error message
                    reject("Error calling Apex method: " + state);
                }
            });

            // Enqueue the action to be executed
            $A.enqueueAction(action);
        }));
    },
    showErrorToast: function(cmp) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title: 'Error',
            message: 'Quote Approval Required',
            type: 'error'
        });
        toastEvent.fire();
    }
})