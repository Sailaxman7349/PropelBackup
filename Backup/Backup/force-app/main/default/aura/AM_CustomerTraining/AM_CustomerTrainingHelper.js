({
    /*checkTrainingReport : function(cmp,caseId) {
        return new Promise($A.getCallback(function(resolve, reject) {
            // Call the Apex class method
            var action = cmp.get("c.checkTrainingReport");
            action.setParams({
                caseId: caseId
            });

            action.setCallback(this, function(response) {
                var state = response.getState();
                // console.log(state);
                if (state === "SUCCESS") {
                    // console.log('response'+JSON.stringify(response.getReturnValue()))
                    resolve(response.getReturnValue());
                } else {
                    // Reject the Promise with an error message
                    reject("Error calling Apex method: " + state);
                }
            });

            // Enqueue the action to be executed
            $A.enqueueAction(action);
        }));
    },*/
    handleDownloadPdf: function(component, event, helper) {
        console.log('Inside helper');
        var action = component.get("c.generateAndSavePdf");
        console.log(component.get("v.recordId"));
        action.setParams({ caseId: component.get("v.recordId") });


        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var contentDocumentId = response.getReturnValue();

                $A.get('e.force:showToast').setParams({
                    "title": "Success!",
                    "message": "PDF generated and saved successfully.",
                    "type": "success"
                }).fire();
                // Navigate to the Files related list
                var navService = component.find("navService");
                var pageReference = {
                    type: "standard__recordRelationshipPage",
                    attributes: {
                        recordId: component.get("v.recordId"),
                        objectApiName: "Case", // Adjust this to your specific object API name if needed
                        relationshipApiName: "CombinedAttachments",
                        actionName: "view"
                    }
                };
                navService.navigate(pageReference);
            } 
            else {
                $A.get('e.force:showToast').setParams({
                    "title": "Error!",
                    "message": "There was a problem generating the PDF.",
                    "type": "error"
                }).fire();
            }
        });

        $A.enqueueAction(action);
    }
})