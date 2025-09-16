({
    emailQuote : function(cmp,orderId) {
        console.log('Email Quote')
        var action = cmp.get("c.sendingAnEmail");
        var errorMessage = $A.get("$Label.c.Error_Sys_Admin_Contact");
        var successMessage = "Email Sent Successfully"
        action.setParams({
            orderId: orderId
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
                            recordId: orderId,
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
        
    }
})