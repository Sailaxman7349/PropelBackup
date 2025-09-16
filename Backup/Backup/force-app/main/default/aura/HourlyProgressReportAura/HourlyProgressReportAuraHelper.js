({
    createPdf : function(component,ids,plantId,startDate,endDate) {
        var errorMessage = $A.get("$Label.c.Error_Sys_Admin_Contact");
        var successMessage = $A.get("$Label.c.Quote_PDF_Saved");
        
        var action = component.get("c.savePDF");
        action.setParams({
            ids: ids,
            recordId : plantId,
            startDate : startDate,
            endDate : endDate
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                        "message": "Hourly Proress PDF Saved",
                            "type": "success"
                                });
                toastEvent.fire();
                var navService = component.find("navService");
                var pageReference = {
                    type: 'standard__recordPage',
                        attributes: {
                            recordId: plantId,
                                actionName: 'view'
                                    }
                };
                    navService.navigate(pageReference);
                    window.location.reload()
            }
            else {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error",
                    "message": errorMessage,
                    "type": "error"
                });
                toastEvent.fire();
                console.log("Error creating attachment: " + JSON.stringify(response.getError()));
            }
        });
        $A.enqueueAction(action);
        return true;
    }
})