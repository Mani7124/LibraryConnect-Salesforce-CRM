public with sharing class ExpireStalePickupsBatch implements Database.Batchable<SObject>, Schedulable {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        Date today = Date.today();
        return Database.getQueryLocator([
            SELECT Id, Status__c FROM Library_Request__c
            WHERE Status__c = 'Ready for Pickup' AND Due_Date__c < :today]);
    }
    public void execute(Database.BatchableContext bc, List<Library_Request__c> scope) {
        for (Library_Request__c r : scope) r.Status__c = 'Expired';
        update scope;
    }
    public void finish(Database.BatchableContext bc) {}

    public void execute(SchedulableContext sc) {
        Library_Setting__mdt s = Library_Setting__mdt.getInstance('Default');
        Database.executeBatch(new ExpireStalePickupsBatch(), s.Batch_Size__c.intValue());
    }
}
