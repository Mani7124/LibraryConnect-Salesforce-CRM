trigger LibraryRequestTrigger on Library_Request__c (before insert, before update, after insert, after update) {
    if (!LibraryRequestHandler.isTriggerEnabled()) {
        return;
    }
    LibraryRequestHandler.handle(
        Trigger.new,
        Trigger.oldMap,
        Trigger.isBefore,
        Trigger.isAfter,
        Trigger.isInsert,
        Trigger.isUpdate
    );
}
