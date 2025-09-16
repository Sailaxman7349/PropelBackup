({
    handleStartDateChange : function(component, event, helper) {
        let startDate = event.getSource().get("v.value");
        component.set("v.startDate", startDate);

        let endDate = component.get("v.endDate");

        let isDownloadEnabled = startDate && endDate ? false : true;
        component.set("v.isDownloadEnabled", isDownloadEnabled);
        let isDateAvailable = startDate && endDate ? true : false;
        component.set("v.isDateAvailable", isDateAvailable);
    },
    
    handleEndDateChange : function(component, event, helper) {
        let endDate = event.getSource().get("v.value");
        component.set("v.endDate", endDate);

        let startDate = component.get("v.startDate");

        let isDownloadEnabled = startDate && endDate ? false : true;
        component.set("v.isDownloadEnabled", isDownloadEnabled);
        let isDateAvailable = startDate && endDate ? true : false;
        component.set("v.isDateAvailable", isDateAvailable);
    },
    handleSubmit : function(component, event, helper) {
        var iframe = component.find("myIframe").getElement();

        var src = iframe.src;
        console.log('src', src); // src = src.replace(/&startDate=.*&/, '&startDate=' + component.get("v.startDate") + '&');
        iframe.src = src;
    },
    
    handleDownload : function(component, event, helper) {
        let startDate = component.get("v.startDate");
        let endDate = component.get("v.endDate");
        let recordId = component.get("v.recordId");

        let action = component.get("c.generateAndSavePdf");
        action.setParams({
            amcOmcId: recordId,
            startDate: startDate,
            endDate: endDate
        });

        action.setCallback(this, function(response) {
            let state = response.getState();
            if(state === "SUCCESS") {
                helper.showToast('Success', 'PDF generated and saved successfully', 'success');
                helper.refreshComponent();
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
                endDate = '';
                startDate = '';
            } else {
                let error = response.getError();
                helper.showToast('Error', error[0].message, 'error');
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
            }
        });

        $A.enqueueAction(action);
    },

    handleCancel : function(component, event, helper) {
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    }
})