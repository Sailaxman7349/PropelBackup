({
    sendEmailWithAttachment: function(cmp, caseId) {
        var action = cmp.get("c.getLatestDocumentForSendingAnEmail");
        action.setParams({
            caseId: caseId
        });

        action.setCallback(this, function(response) {
            var state = response.getState();
			console.log('state'+state);
            console.log('response.getReturnValue()'+JSON.stringify(response.getReturnValue()));
            if (state === "SUCCESS" && response.getReturnValue()) {
                // console.log(JSON.stringify(response.getReturnValue()));
                // console.log('response.getReturnValue()'+response.getReturnValue().contentDocumentIds);
                var contentDocumentId = response.getReturnValue().contentDocumentId;
                console.log('contentDocumentId : ' + contentDocumentId);
                var emailDetails = response.getReturnValue();
                if (emailDetails.errorMessage) {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error",
                        "message": emailDetails.errorMessage,
                        "type": "error"
                    });
                    toastEvent.fire();
                } else {
                var actionAPI = cmp.find("quickActionAPI");
                
                var targetFields = {
                    Subject: {
                        value: response.getReturnValue().subject
                    },
                    HtmlBody: {
                        value: response.getReturnValue().body
                    },
                    ToAddress: {
                        value: response.getReturnValue().contactEmail
                    },
                    ContentDocumentIds: {
                        value: contentDocumentId
                    }
                };
                try {
                    var args = {
                        actionName: "Case.Send_Email",
                        entityName: "Case",
                        targetFields: targetFields
                    };
                    actionAPI.setActionFieldValues(args).then(function() {
                        
                        // Handle success
                    }).catch(function(e) {
                        if (e.errors) {
                            console.log('--> Email Report error: '+JSON.stringify(e.errors));
                        }
                    });
                    
                } catch (e) {
                    console.log('--> Error: ' + e.message);
                }
            }
            } else {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error",
                    "message": "Failed to send email",
                    "type": "error"
                });
                toastEvent.fire();
            }
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
        	dismissActionPanel.fire();
        });
        $A.enqueueAction(action);
    }
})