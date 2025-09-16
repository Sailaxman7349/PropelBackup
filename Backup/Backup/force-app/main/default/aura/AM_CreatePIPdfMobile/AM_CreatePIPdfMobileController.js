({
    doInit: function(cmp, event, helper) {
        var orderId = cmp.get("v.recordId");
        cmp.set("v.showSpinner", true);
        var result = helper.createPdf(cmp,orderId);
    }
})