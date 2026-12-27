public interface IRequestProcessor {
    void validate(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap);
    void process(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap);
}
