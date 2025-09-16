({
    sendCaseEmail: function(cmp, event, helper) {
        cmp.set("v.showSpinner", true);
        var caseId = cmp.get("v.recordId");
        helper.sendEmailWithAttachment(cmp, caseId);
    }
})