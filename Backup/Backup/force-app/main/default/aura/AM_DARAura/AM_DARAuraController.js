({
    handleCancel: function (component, event, helper) {
        console.log('msg from aura');
        
        var navService = component.find("navService");
        
        var pageReference = {
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'AM_Travel__c',
                actionName: 'list'
            },
            state: {
                filterName: 'My DARs'
            }
        };
        navService.navigate(pageReference);
    },
    handleSave: function (component, event, helper) {
        var details = event.getParams();
        console.log('details' + JSON.stringify(details));
        
        console.log('recordId' + details.id);
        var navService = component.find("navService");
        var pageReference = {
            type: 'standard__recordPage',
            attributes: {
                recordId: details.id,
                objectApiName: 'AM_Travel__c',
                actionName: 'view'
            }
        }
        navService.navigate(pageReference);
    },
    doInit: function (cmp) {
        var recordTypeId = cmp.get("v.pageReference").state.recordTypeId;
        console.log('recordTypeId', recordTypeId);
        var action = cmp.get("c.getDARRecordTypeName");
        var recordTypeName;
        action.setParams({ recordTypeId: recordTypeId, sObjectName: 'AM_Travel__c' });
        action.setCallback(this, function (response) {
            console.log('getRecordTypeName method response:',response);
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('response:' + response.getReturnValue());
                cmp.set("v.recordTypeId", recordTypeId);
                console.log('Record Type ID:', recordTypeId);
                cmp.set("v.recordTypeName", response.getReturnValue());
                console.log('Record Type Name:', cmp.get("v.recordTypeName"));
                recordTypeName = response.getReturnValue();
                cmp.set("v.isSuccess", true);
                
                // if (recordTypeName === 'Sales') {
                //     cmp.set("v.isSuccess", true);
                //     // cmp.set("v.showSalesForm", true);
                // }
                // else if (recordTypeName === 'Service') {
                //     cmp.set("v.showServiceForm", true);
                //     // cmp.set("v.isServiceRecord", true);
                //     // var accountCreator = cmp.find("amtravel");
                //     // accountCreator.getNewRecord("AM_Travel__c", recordTypeId, false, $A.getCallback(function() {
                //     //     cmp.set("v.isServiceRecord", true);
                //     // }));
                // }
                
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