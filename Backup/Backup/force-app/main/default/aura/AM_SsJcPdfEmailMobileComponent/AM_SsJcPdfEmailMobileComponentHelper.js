({
    sendEmailWithAttachment: function(cmp, caseId) {
        var action = cmp.get("c.sendingAnEmailFromMobile");
        var errorMessage = $A.get("$Label.c.Error_Sys_Admin_Contact");
        var successMessage = 'Secondary Station - Joint Commissioning Report Sent Successfully.';
        action.setParams({
            caseId: caseId
        });
        
        /*var action = cmp.get("c.sendingAnEmailFromMobile");
        action.setParams({
            caseId: caseId
                });*/
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" && response.getReturnValue() != null) {
                var returnValue = response.getReturnValue();
                if (returnValue.isSuccess) {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                        "message": successMessage,
                            "type": "success"
                                });
                toastEvent.fire();
                console.log('caseId'+caseId);
                var navService = cmp.find("navService");
                var pageReference = {
                    type: 'standard__recordPage',
                        attributes: {
                            recordId: caseId,
                                actionName: 'view'
                                    }
                };
                    navService.navigate(pageReference);
            }else {
                // Show error toast with the returned error message
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error",
                    "message": returnValue.errorMessage || errorMessage,
                    "type": "error"
                });
                toastEvent.fire();
                console.log("Error creating attachment: " + returnValue.errorMessage);
            }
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
    }
})