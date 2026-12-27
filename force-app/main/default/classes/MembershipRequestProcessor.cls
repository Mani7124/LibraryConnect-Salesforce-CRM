public without sharing class MembershipRequestProcessor extends RequestProcessorBase {

    public override void validate(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap) {
        for (Library_Request__c r : newList) {
            if (movedTo(r, oldMap.get(r.Id), 'Approved') && r.Member__c == null) {
                r.addError('A member is required before approving a membership.');
            }
        }
    }

    public override void process(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap) {
        Map<Id, Contact> toUpdate = new Map<Id, Contact>();
        for (Library_Request__c r : newList) {
            if (!movedTo(r, oldMap.get(r.Id), 'Approved') || r.Member__c == null) continue;
            Decimal years = r.Requested_Membership_Type__c == 'Senior'
                ? settings.Senior_Validity_Years__c : settings.Standard_Validity_Years__c;
            toUpdate.put(r.Member__c, new Contact(
                Id = r.Member__c,
                Membership_Status__c = 'Active',
                Membership_Type__c = r.Requested_Membership_Type__c,
                Membership_Start__c = Date.today(),
                Membership_Expiry__c = Date.today().addYears(years.intValue())));
        }
        if (!toUpdate.isEmpty()) update toUpdate.values();
    }
}
