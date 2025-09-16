({
    doInit: function(cmp, event, helper) {
        var orderId = cmp.get("v.recordId");
        cmp.set("v.showSpinner", true);
        console.log('Init Method')
        var result = helper.emailQuote(cmp,orderId);
    }
})