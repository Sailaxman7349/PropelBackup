({
    /*doInit: function(cmp, event, helper) {
        cmp.set("v.showSpinner", true);
        var caseId = cmp.get("v.recordId");
        helper.checkTrainingReport(cmp,caseId).then(function(data){
            // console.log('data'+data);
            if(data === true){
                // console.log('If Part');
                cmp.set("v.showPdf", true);
            }else{
                // console.log('Else Part');
                cmp.set("v.showPdf", false);
            }
            cmp.set("v.showSpinner", false);
        })
    },*/
    handleDownloadPdf: function(component, event, helper) {
        console.log('Inside Com Controller');
        helper.handleDownloadPdf(component, event, helper);
    }
})