({
    saveToQuote : function(cmp, event, helper) {
        var quoteId = cmp.get("v.recordId");
        cmp.set("v.showSpinner", true);
        var result = helper.createPdf(cmp,quoteId);
    },
        
    sendQuoteEmail: function(cmp, event, helper) {
        cmp.set("v.showSpinner", true);
        var quoteId = cmp.get("v.recordId");
        var result = helper.createPdf(cmp,quoteId);
        if(result === true){
            helper.createAndSendPdf(cmp,quoteId)
        }
    },

    doInit: function(cmp, event, helper) {
        var quoteId = cmp.get("v.recordId");
        helper.getQuoteStatus(cmp,quoteId).then(function(data){
            console.log('data'+data);
            if(data == 'No Approval'){
                cmp.set("v.showSendEmail", true);
            }else{
                console.log('Else Part');
                cmp.set("v.showSendEmailNote", true);
            }
            // if(data.Status === 'Technical Approved' || data.Status === 'Discount Approved' || data.Status === 'Accepted'){
            //     cmp.set("v.showSendEmail", true);
            // }
            // else{
            //     cmp.set("v.showSendEmailNote", true);
            // }
        })
        .catch(function(error){

        })
    }
})