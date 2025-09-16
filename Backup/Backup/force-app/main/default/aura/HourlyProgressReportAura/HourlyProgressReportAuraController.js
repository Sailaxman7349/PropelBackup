({
    handleParentRecords: function(component, event, helper) {
        
        var details = event.getParams();
        let recordId = component.get("v.recordId");
        const idsString = details.ids.join(',');
        let vfPageUrl = '/apex/HouryProgressReportVF?recordIds=' + idsString;

        // Set the vfPageUrl attribute so it updates the iframe src
        component.set("v.vfPageUrl", vfPageUrl);
        component.set("v.startDate", details.startDate);
        component.set("v.endDate", details.endDate);
        component.set("v.parentIds", idsString);
        if (details.isDesktop) {
            component.set("v.showVF", true);
        }else if (details.isMobile) {
            component.set("v.showSpinner", true);
            helper.createPdf(component,idsString,recordId,details.startDate,details.endDate);
        }

    },
    handleSave: function(component, event, helper) {

        component.set("v.showSpinner", true);

        helper.createPdf(component,component.get("v.parentIds"),component.get("v.recordId"),component.get("v.startDate"),component.get("v.endDate"));

    }
})