@IsTest
private class LibraryRequestHandlerTest {
    @TestSetup
    static void setup() {
        Library_Branch__c b = LibraryTestDataFactory.branch();
        LibraryTestDataFactory.resource(b.Id, 5, false);
        LibraryTestDataFactory.member('Active');
    }
    private static Resource__c res() { return [SELECT Id, Library_Branch__c, Available_Copies__c, Total_Copies__c FROM Resource__c LIMIT 1]; }
    private static Contact mem() { return [SELECT Id FROM Contact LIMIT 1]; }
    private static Integer copies(Id resId) {
        return Integer.valueOf([SELECT Available_Copies__c FROM Resource__c WHERE Id = :resId].Available_Copies__c);
    }

    @IsTest static void approveReservesCopy() {
        Resource__c r = res();
        List<Library_Request__c> reqs = LibraryTestDataFactory.resourceRequests(1, mem().Id, r);
        reqs[0].Status__c = 'Approved';
        Test.startTest(); update reqs; Test.stopTest();
        System.assertEquals(4, copies(r.Id), 'One copy should be reserved');
    }

    @IsTest static void approveFailsWhenNoStock() {
        Resource__c r = res();
        update new Resource__c(Id = r.Id, Available_Copies__c = 0);
        List<Library_Request__c> reqs = LibraryTestDataFactory.resourceRequests(1, mem().Id, r);
        reqs[0].Status__c = 'Approved';
        Database.SaveResult sr = Database.update(reqs[0], false);
        System.assert(!sr.isSuccess(), 'Approval must fail with no stock');
        System.assert(sr.getErrors()[0].getMessage().contains('No copies'));
    }

    @IsTest static void cancelReleasesCopy() {
        Resource__c r = res();
        List<Library_Request__c> reqs = LibraryTestDataFactory.resourceRequests(1, mem().Id, r);
        reqs[0].Status__c = 'Approved'; update reqs;
        reqs[0].Status__c = 'Cancelled'; update reqs;
        System.assertEquals(5, copies(r.Id), 'Copy should be released');
    }

    @IsTest static void bulkApprove200() {
        Resource__c r = res();
        update new Resource__c(Id = r.Id, Total_Copies__c = 200, Available_Copies__c = 200);
        List<Library_Request__c> reqs = LibraryTestDataFactory.resourceRequests(200, mem().Id, r);
        for (Library_Request__c q : reqs) q.Status__c = 'Approved';
        Test.startTest(); update reqs; Test.stopTest();
        System.assertEquals(0, copies(r.Id), 'All 200 copies reserved in one transaction');
    }

    @IsTest static void membershipApprovalActivatesContact() {
        Contact c = LibraryTestDataFactory.member('Pending');
        Library_Request__c q = LibraryTestDataFactory.membershipRequest(c.Id, 'Senior');
        q.Status__c = 'Approved'; update q;
        c = [SELECT Membership_Status__c, Membership_Expiry__c FROM Contact WHERE Id = :c.Id];
        Integer years = Library_Setting__mdt.getInstance('Default').Senior_Validity_Years__c.intValue();
        System.assertEquals('Active', c.Membership_Status__c);
        System.assertEquals(Date.today().addYears(years), c.Membership_Expiry__c);
    }

    @IsTest static void batchExpiresStalePickups() {
        Resource__c r = res();
        List<Library_Request__c> reqs = LibraryTestDataFactory.resourceRequests(1, mem().Id, r);
        reqs[0].Status__c = 'Approved'; update reqs;
        reqs[0].Status__c = 'Ready for Pickup'; update reqs;
        reqs[0].Due_Date__c = Date.today().addDays(-1); update reqs;
        Test.startTest(); Database.executeBatch(new ExpireStalePickupsBatch(), 200); Test.stopTest();
        System.assertEquals('Expired', [SELECT Status__c FROM Library_Request__c WHERE Id = :reqs[0].Id].Status__c);
        System.assertEquals(5, copies(r.Id), 'Copy released after expiry');
    }

    @IsTest static void schedulerRegisters() {
        Test.startTest();
        String jobId = System.schedule('Expire pickups test', '0 0 1 * * ?', new ExpireStalePickupsBatch());
        Test.stopTest();
        System.assertNotEquals(null, jobId);
    }

    @IsTest static void librarianCannotSeeIdProof() {
        User u = LibraryTestDataFactory.librarianUser();
        System.runAs(u) {
            System.assertEquals(false, Schema.SObjectType.Library_Request__c.fields.ID_Proof_Number__c.isAccessible());
        }
    }
}
