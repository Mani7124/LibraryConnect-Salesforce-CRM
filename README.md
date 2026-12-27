# LibraryConnect — Salesforce CRM

LibraryConnect is a multi-branch library operations and request management CRM built on Salesforce. It streamlines patron membership lifecycles, branch resource inventory tracking, pickup scheduling, and real-time operational analytics.

---

## Key Highlights

- **Data Model:** Custom objects `Library_Branch__c`, `Resource__c` (Master-Detail to Branch, non-reparentable), and `Library_Request__c` (Auto-Number `REQ-{00000}`, Record Types: `Resource Request` & `Membership Request`), integrated with standard `Contact` for patron memberships.
- **Object-Oriented Apex Architecture:** Logic-less `LibraryRequestTrigger` delegating to a bulkified `LibraryRequestHandler`, built on an extensible OOP framework (`IRequestProcessor` interface, `RequestProcessorBase` abstract class, `ResourceRequestProcessor`, and `MembershipRequestProcessor`).
- **Automation & Scheduling:**
  - Record-Triggered Flow: **LR Ready For Pickup Due Date** (reads `Library_Setting__mdt` to calculate `Due_Date__c`).
  - Batch & Scheduled Apex: **ExpireStalePickupsBatch** scheduled daily at 1:00 AM (`0 0 1 * * ?`) to expire overdue pickups and release reserved copies automatically.
- **Multi-Tier Security Model:**
  - **OWD:** `Private` on `Contact` & `Library Request`, `Controlled by Parent` on `Resource`, `Public Read Only` on `Library Branch`.
  - **Sharing Rules:** Criteria-based rule (`Status = Pending Approval` → `Branch Manager`, Read Only) and Owner-based rule (`Librarian` → `Library Head`, Read/Write).
  - **Field-Level Security:** Strict least-privilege FLS restricting `ID_Proof_Number__c` on `Standard Platform User` profile and `Librarian` Permission Set.
- **Testing & Code Coverage:** **9/9 passing tests** in `LibraryRequestHandlerTest` with **98% overall org code coverage** (full breakdown in [`docs/TEST_COVERAGE_SUMMARY.md`](docs/TEST_COVERAGE_SUMMARY.md)).
- **Custom Reporting & Analytics:** **LibraryConnect Operations Dashboard** in a clean 3-column side-by-side layout displaying live data from:
  - *Library Requests by Status* (Summary Report — Horizontal Bar Chart)
  - *Requests by Branch and Type* (Matrix Report — Stacked Horizontal Bar Chart)
  - *Resource Inventory by Availability* (Summary Report — Horizontal Bar Chart)

---

## Project Structure

```text
LibraryConnect-Salesforce-CRM/
├── force-app/
│   └── main/
│       └── default/
│           ├── classes/
│           │   ├── ExpireStalePickupsBatch.cls
│           │   ├── IRequestProcessor.cls
│           │   ├── LibraryRequestHandler.cls
│           │   ├── LibraryRequestHandlerTest.cls
│           │   ├── LibraryTestDataFactory.cls
│           │   ├── MembershipRequestProcessor.cls
│           │   ├── RequestProcessorBase.cls
│           │   └── ResourceRequestProcessor.cls
│           └── triggers/
│               └── LibraryRequestTrigger.trigger
├── docs/
│   └── TEST_COVERAGE_SUMMARY.md
└── README.md
```

---

## Code Coverage Summary

| Class / Trigger | Coverage |
| :--- | :--- |
| **Overall Org Coverage** | **98%** |
| `LibraryRequestHandler` | 100% |
| `RequestProcessorBase` | 100% |
| `ExpireStalePickupsBatch` | 100% |
| `LibraryRequestTrigger` | 100% |
| `ResourceRequestProcessor` | 96% |
| `MembershipRequestProcessor` | 94% |
| `IRequestProcessor` | N/A *(interface)* |

---

## Key Defects Diagnosed & Resolved

1. **`@Override` Compile Error:** Declared `public abstract` method signatures for `validate` and `process` in `RequestProcessorBase`.
2. **`librarianCannotSeeIdProof` Assertion Failure:** Restricted Read/Edit FLS for `ID_Proof_Number__c` at the `Standard Platform User` profile level in addition to the `Librarian` Permission Set.
3. **`Resource__c` DML Field Inaccessibility:** Updated tests to pass fresh sObjects (`new Resource__c(Id = r.Id, ...)`) instead of full queried records containing non-reparentable Master-Detail fields.
