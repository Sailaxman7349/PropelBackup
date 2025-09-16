({
    // doInit: function(cmp, event, helper) {
    //     cmp.set("v.showSpinner", true);
    //     var caseId = cmp.get("v.recordId");
    //     helper.checkPlantPerformanceReport(cmp,caseId).then(function(data){
    //         if(data === true){
    //             cmp.set("v.showPdf", true);
    //         }else{
    //             cmp.set("v.showPdf", false);
    //         }
    //         cmp.set("v.showSpinner", false);
    //     })
    // },
    handleDownloadPdf: function(component, event, helper) {
        helper.handleDownloadPdf(component, event, helper);
    }
})