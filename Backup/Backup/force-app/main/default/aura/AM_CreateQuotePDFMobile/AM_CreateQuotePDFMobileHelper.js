({
    createPdf : function(component,quoteId) {
        console.log('Hello')
        var action = component.get("c.savePDF");
        var errorMessage = $A.get("$Label.c.Error_Sys_Admin_Contact");
        var successMessage = $A.get("$Label.c.Quote_PDF_Saved");
        
        action.setParams({
            quoteId: quoteId
                });
        
        var action = component.get("c.savePDF");
        action.setParams({
            quoteId: quoteId
                });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" && response.getReturnValue() != null) {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                        "message": successMessage,
                            "type": "success"
                                });
                toastEvent.fire();
                console.log('quoteId'+quoteId);
                var navService = component.find("navService");
                var pageReference = {
                    type: 'standard__recordPage',
                        attributes: {
                            recordId: quoteId,
                                actionName: 'view'
                                    }
                };
                    navService.navigate(pageReference);
            }
            else {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error",
                    "message": errorMessage,
                    "type": "error"
                });
                toastEvent.fire();
                console.log("Error creating attachment: " + response.getError());
            }
        });
        $A.enqueueAction(action);
        return true;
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