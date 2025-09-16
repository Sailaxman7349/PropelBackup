({
    saveToOrder : function(cmp, event, helper) {
        var orderId = cmp.get("v.recordId");
        cmp.set("v.showSpinner", true);
        var result = helper.createPdf(cmp,orderId);
    },
        
    sendOrderEmail: function(cmp, event, helper) {
        cmp.set("v.showSpinner", true);
        var orderId = cmp.get("v.recordId");
        var result = helper.createPdf(cmp,orderId);
        if(result === true){
            helper.createAndSendPdf(cmp,orderId)
        }
    },

    doInit: function(cmp, event, helper) {
        var orderId = cmp.get("v.recordId");
        helper.getOrderRecord(cmp,orderId).then(function(data){
            if(data.Approval_Status__c === 'Approved'){
                cmp.set("v.showSendEmail", true);
            }
            else{
                cmp.set("v.showSendEmailNote", true);
            }
        })
        .catch(function(error){

        })
    }
})