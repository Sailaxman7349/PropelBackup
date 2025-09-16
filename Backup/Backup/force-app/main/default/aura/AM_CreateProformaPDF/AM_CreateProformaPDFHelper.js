({
    createPdf : function(component,orderId) {
        //console.log('Hello')
        var action = component.get("c.savePDF");
        var errorMessage = $A.get("$Label.c.Error_Sys_Admin_Contact");
        var successMessage = $A.get("$Label.c.order_PDF_Saved");
        var successTitle = $A.get("$Label.c.Success_Msg");
        var errorTitle = $A.get("$Label.c.Error_Message");
        
        action.setParams({
            orderId: orderId
                });
        
        var action = component.get("c.savePDF");
        action.setParams({
            orderId: orderId
                });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === 'SUCCESS' && response.getReturnValue() != null) {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": successTitle,
                        "message": successMessage,
                            "type": successTitle
                                });
                toastEvent.fire();
                //console.log('orderId'+orderId);
                var navService = component.find("navService");
                var pageReference = {
                    type: 'standard__recordPage',
                        attributes: {
                            recordId: orderId,
                                actionName: 'view'
                                    }
                };
                    navService.navigate(pageReference);
            }
            else {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": errorTitle,
                    "message": errorMessage,
                    "type": errorTitle
                });
                toastEvent.fire();
                console.log("Error creating attachment: " + response.getError());
            }
        });
        $A.enqueueAction(action);
        return true;
    },
    createAndSendPdf : function(cmp,orderId) {
        var action = cmp.get("c.getLatestDocumentForSendingAnEmail");
        action.setParams({
            orderId: orderId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === 'SUCCESS' && response.getReturnValue() != null) {
                var actionAPI = cmp.find("quickActionAPI");
                var contentDocumentIds = [];
                contentDocumentIds = response.getReturnValue().contentDocumentIds;
                //contentDocumentIds.push(response.getReturnValue().contentDocumentId);
                var targetFields = {
                    Subject:{
                        value:response.getReturnValue().subject
                            }, 
                                HtmlBody:{
                                    value: response.getReturnValue().body
                                        },
                                            ToAddress:{
                                                value: response.getReturnValue().contactEmail
                                                    },
                                                        ContentDocumentIds:{
                                                            value: contentDocumentIds
                                                                }
                };
                    
                    
                    var args = { actionName:"Order.SendEmail", entityName:"Order", targetFields: targetFields};
                        
                        actionAPI.setActionFieldValues(args).then(function() {
                            //actionAPI.invokeAction(args);
                        }).catch(function(e) {
                            if (e.errors) {
                                console.log('--> Email order error: '+JSON.stringify(e.errors));
                                // If the specified action isn't found on the page, 
                                // show an error message in the my component 
                            }
                        });
            }else{
                var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": errorTitle,
                "message": errorMessage,
                "type": errorTitle
            });
            toastEvent.fire();
            }
            
        })
            
            
            $A.enqueueAction(action);
        
    },

    getOrderRecord : function(cmp,orderId) {
        return new Promise($A.getCallback(function(resolve, reject) {
            // Call the Apex class method
            var action = cmp.get("c.getOrderDetails");
            action.setParams({
                orderId: orderId
            });

            // Add any parameters to the action if needed
            // action.setParams({/* parameterObject */});

            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS" && response.getReturnValue() != null) {
                    // Resolve the Promise with the Apex class response
                    resolve(response.getReturnValue());
                } else {
                    // Reject the Promise with an error message
                    reject("Error calling Apex method: " + state);
                }
            });

            // Enqueue the action to be executed
            $A.enqueueAction(action);
        }));
    }
})