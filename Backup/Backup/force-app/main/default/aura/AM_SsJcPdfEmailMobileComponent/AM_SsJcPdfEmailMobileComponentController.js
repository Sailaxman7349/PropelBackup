({
    doInit: function(cmp, event, helper) {
        var caseId = cmp.get("v.recordId");
        helper.sendEmailWithAttachment(cmp, caseId);
    }
})