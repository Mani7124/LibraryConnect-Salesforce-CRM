public with sharing class LibraryRequestHandler {
    private static Set<String> processed = new Set<String>();

    public static Boolean isEnabled() {
        Library_Setting__mdt s = Library_Setting__mdt.getInstance('Default');
        return s == null || s.Trigger_Enabled__c;
    }

    public static void beforeUpdate(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap) {
        Map<String, List<Library_Request__c>> byType = split(newList);
        for (String rt : byType.keySet()) processorFor(rt).validate(byType.get(rt), oldMap);
    }

    public static void afterUpdate(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap) {
        Map<String, List<Library_Request__c>> byType = split(newList);
        for (String rt : byType.keySet()) processorFor(rt).process(byType.get(rt), oldMap);
        for (Library_Request__c r : newList) processed.add(r.Id + ':' + r.Status__c);
    }

    private static Map<String, List<Library_Request__c>> split(List<Library_Request__c> recs) {
        Map<Id, Schema.RecordTypeInfo> info = Schema.SObjectType.Library_Request__c.getRecordTypeInfosById();
        Map<String, List<Library_Request__c>> result = new Map<String, List<Library_Request__c>>();
        for (Library_Request__c r : recs) {
            if (processed.contains(r.Id + ':' + r.Status__c)) continue;
            String rt = (r.RecordTypeId == null || !info.containsKey(r.RecordTypeId))
                ? 'Resource_Request' : info.get(r.RecordTypeId).getDeveloperName();
            if (!result.containsKey(rt)) result.put(rt, new List<Library_Request__c>());
            result.get(rt).add(r);
        }
        return result;
    }

    private static IRequestProcessor processorFor(String rt) {
        if (rt == 'Membership_Request') return new MembershipRequestProcessor();
        return new ResourceRequestProcessor();
    }
}
