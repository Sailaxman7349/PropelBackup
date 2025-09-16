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
    }
})