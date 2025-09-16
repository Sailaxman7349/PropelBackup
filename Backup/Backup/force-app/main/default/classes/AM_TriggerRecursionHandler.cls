public without sharing class AM_TriggerRecursionHandler {
    private Map<String, Boolean> isExecutingDict = new Map<String, Boolean>();

    public void setIsExecuting(String id) {
        isExecutingDict.put(id, true);
    }

    public void resetIsExecuting() {
        isExecutingDict = new Map<String, Boolean>();
    }

    public Boolean getIsExecuting(String id) {
        if (isExecutingDict.get(id) != null) {
            return isExecutingDict.get(id);
        }
        return false;
    }

}