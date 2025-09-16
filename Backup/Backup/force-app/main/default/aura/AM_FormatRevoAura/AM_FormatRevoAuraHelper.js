({
    showToast : function(title, message, variant) {
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": variant
        });
        toastEvent.fire();
    },
    
    refreshComponent : function() {
        $A.get('e.force:refreshView').fire();
    }
})