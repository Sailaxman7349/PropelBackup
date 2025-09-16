({
    handleCancel: function(component, event, helper) {
        console.log('msg from aura');
        
        var navService = component.find("navService");
        
        var pageReference = {
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Case',
                actionName: 'list'
            },
            state: {
                filterName: "MyCases"
            }
        };
        navService.navigate(pageReference);
    },
    handleSave: function(component, event, helper) {
        var details = event.getParams();
        console.log('details'+JSON.stringify(details));
        
        console.log('recordId'+details.id);
        var navService = component.find("navService");
        var pageReference = {
            type: 'standard__recordPage',
            attributes: {
                recordId: details.id,
                objectApiName:'Case',
                actionName: 'view'
            }
        }
        navService.navigate(pageReference);   
    },
    doInit: function(cmp) {
        var recordTypeId = cmp.get("v.pageReference").state.recordTypeId;
        var action = cmp.get("c.getRecordTypeName");
        action.setParams({ recordTypeId : recordTypeId,sObjectName : 'Case'  });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('response'+response.getReturnValue());
                cmp.set("v.recordTypeId", recordTypeId);
                cmp.set("v.recordTypeName", response.getReturnValue());
                console.log('Record Type Name:', cmp.get("v.recordTypeName"));
                cmp.set("v.isSuccess", true);
                
                /*if(response.getReturnValue() === 'Complaint'){
                    cmp.set("v.showComplaintRecordForm", true);
                }
                else if(response.getReturnValue() === 'Activity'){
                    cmp.set("v.showActivityRecordForm", true);  
                }*/
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors && errors.length > 0) {
                    console.error("Error message: " + errors[0].message);
                } else {
                    console.error("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    }
})