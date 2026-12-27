public without sharing class ResourceRequestProcessor extends RequestProcessorBase {

    private Boolean reserves(Library_Request__c r, Library_Request__c o) {
        return r.Status__c == 'Approved' && !HOLDING.contains(o.Status__c);
    }

    public override void validate(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap) {
        Set<Id> resIds = new Set<Id>();
        for (Library_Request__c r : newList) {
            if (r.Resource__c != null && reserves(r, oldMap.get(r.Id))) resIds.add(r.Resource__c);
        }
        Map<Id, Resource__c> stock = new Map<Id, Resource__c>(
            [SELECT Id, Available_Copies__c FROM Resource__c WHERE Id IN :resIds]);
        Map<Id, Decimal> used = new Map<Id, Decimal>();
        for (Library_Request__c r : newList) {
            if (!stock.containsKey(r.Resource__c) || !reserves(r, oldMap.get(r.Id))) continue;
            Decimal n = (used.containsKey(r.Resource__c) ? used.get(r.Resource__c) : 0) + 1;
            used.put(r.Resource__c, n);
            if (stock.get(r.Resource__c).Available_Copies__c < n) {
                r.addError('No copies available for this resource.');
            }
        }
    }

    public override void process(List<Library_Request__c> newList, Map<Id, Library_Request__c> oldMap) {
        Map<Id, Decimal> delta = new Map<Id, Decimal>();
        for (Library_Request__c r : newList) {
            if (r.Resource__c == null) continue;
            Library_Request__c o = oldMap.get(r.Id);
            Decimal d = delta.containsKey(r.Resource__c) ? delta.get(r.Resource__c) : 0;
            if (reserves(r, o)) d -= 1;
            if (HOLDING.contains(o.Status__c) && RELEASING.contains(r.Status__c)) d += 1;
            delta.put(r.Resource__c, d);
        }
        List<Resource__c> toUpdate = new List<Resource__c>();
        for (Resource__c res : [SELECT Id, Available_Copies__c FROM Resource__c WHERE Id IN :delta.keySet()]) {
            if (delta.get(res.Id) != 0) {
                res.Available_Copies__c += delta.get(res.Id);
                toUpdate.add(res);
            }
        }
        if (!toUpdate.isEmpty()) update toUpdate;
    }
}
