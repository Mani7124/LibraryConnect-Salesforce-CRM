public abstract class RequestProcessorBase implements IRequestProcessor {
    public abstract void validate(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap);
    public abstract void process(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap);

    protected Boolean isStatusChangedTo(Library_Request__c newRec, Map<Id, Library_Request__c> oldMap, String targetStatus) {
        if (oldMap == null || !oldMap.containsKey(newRec.Id)) {
            return newRec.Status__c == targetStatus;
        }
        return newRec.Status__c == targetStatus && oldMap.get(newRec.Id).Status__c != targetStatus;
    }
}
