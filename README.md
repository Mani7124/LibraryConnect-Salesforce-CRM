# LibraryConnect — Salesforce CRM

LibraryConnect is a multi-branch library operations CRM built on Salesforce, managing `Library_Branch__c`, `Resource__c`, `Library_Request__c`, and the `Contact` membership lifecycle.

## Key Highlights

- **Architecture:** Object-oriented Apex handler framework (`IRequestProcessor`, `RequestProcessorBase`, `ResourceRequestProcessor`, `MembershipRequestProcessor`, `LibraryRequestHandler`, `LibraryRequestTrigger`).
- **Automation:** `LR Ready For Pickup Due Date` Record-Triggered Flow + `ExpireStalePickupsBatch` scheduled daily at 1:00 AM (`0 0 1 * * ?`).
- **Security:** Multi-tier OWD (`Private` on `Contact` & `Library Request`, `Controlled by Parent` on `Resource`, `Public Read Only` on `Library Branch`), Role Hierarchy, Sharing Rules (`Branch Manager`, `Library Head`), and strict FLS (`ID_Proof_Number__c` restricted).
- **Testing & Coverage:** **9/9 passing tests** in `LibraryRequestHandlerTest` with **98% overall org code coverage**.
- **Analytics:** `LibraryConnect Operations Dashboard` with 3 live reports (`Library Requests by Status`, `Requests by Branch and Type`, `Resource Inventory by Availability`).

## Project Structure

```text
LibraryConnect-Salesforce-CRM/
├── force-app/
│   └── main/
│       └── default/
│           ├── classes/
│           │   ├── IRequestProcessor.cls
│           │   └── RequestProcessorBase.cls
│           └── triggers/
│               └── LibraryRequestTrigger.trigger
├── docs/
│   └── TEST_COVERAGE_SUMMARY.md
└── README.md
```
