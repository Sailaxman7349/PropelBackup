({
    doInit: function(cmp, event, helper) {
        var quoteId = cmp.get("v.recordId");
        helper.getQuoteStatus(cmp,quoteId).then(function(data){
        console.log('data'+data);
        if(data == 'No Approval'){
            
            cmp.set("v.showSpinner", true);
            console.log('Init Method')
            var result = helper.emailQuote(cmp,quoteId);
        }else{
            helper.showErrorToast(cmp);
        }
        
    })}
})