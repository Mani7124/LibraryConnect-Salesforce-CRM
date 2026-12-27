@IsTest
public class LibraryTestDataFactory {
    public static Library_Branch__c branch() {
        Library_Branch__c b = new Library_Branch__c(Name = 'Central', City__c = 'Hyderabad', Active__c = true);
        insert b;
        return b;
    }
    public static Resource__c resource(Id branchId, Integer copies, Boolean restricted) {
        Resource__c r = new Resource__c(Name = 'Test Resource', Library_Branch__c = branchId,
            Total_Copies__c = copies, Available_Copies__c = copies, Restricted__c = restricted,
            Resource_Type__c = 'Book', ISBN__c = 'ISBN' + String.valueOf(Math.abs(Crypto.getRandomInteger())));
        insert r;
        return r;
    }
    public static Contact member(String status) {
        Contact c = new Contact(LastName = 'Member', Email = 'm' + Math.abs(Crypto.getRandomInteger()) + '@example.com',
            Membership_Status__c = status);
        insert c;
        return c;
    }
    public static List<Library_Request__c> resourceRequests(Integer n, Id memberId, Resource__c res) {
        Id rt = Schema.SObjectType.Library_Request__c.getRecordTypeInfosByDeveloperName()
            .get('Resource_Request').getRecordTypeId();
        List<Library_Request__c> rows = new List<Library_Request__c>();
        for (Integer i = 0; i < n; i++) {
            rows.add(new Library_Request__c(RecordTypeId = rt, Member__c = memberId, Resource__c = res.Id,
                Pickup_Branch__c = res.Library_Branch__c, Status__c = 'New',
                Request_Date__c = Date.today().addDays(-5)));
        }
        insert rows;
        return rows;
    }
    public static Library_Request__c membershipRequest(Id memberId, String type) {
        Id rt = Schema.SObjectType.Library_Request__c.getRecordTypeInfosByDeveloperName()
            .get('Membership_Request').getRecordTypeId();
        Library_Request__c q = new Library_Request__c(RecordTypeId = rt, Member__c = memberId,
            Requested_Membership_Type__c = type, ID_Proof_Type__c = 'Passport',
            ID_Proof_Number__c = 'P1234567', Status__c = 'New', Request_Date__c = Date.today().addDays(-5));
        insert q;
        return q;
    }
    public static User librarianUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard Platform User' LIMIT 1];
        User u = new User(Alias = 'lib1', Email = 'lib1@example.com', LastName = 'Librarian', ProfileId = p.Id,
            Username = 'lib1.' + System.currentTimeMillis() + '@example.com', TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_IN', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US');
        insert u;
        insert new PermissionSetAssignment(AssigneeId = u.Id,
            PermissionSetId = [SELECT Id FROM PermissionSet WHERE Name = 'Librarian' LIMIT 1].Id);
        return u;
    }
}
