# Feature Specification: Local Database Storage & Push-Only Outbox Sync Queue

## 1. Executive Summary
Implement the offline-first local database layer for the `money_logger` application using **Drift** and **`drift_flutter`**. The architecture must strictly support a **Push-Only synchronization model** powered by an **Outbox Pattern**. The database design must be heavily optimized for **maximum storage efficiency and minimum footprint**, utilizing normalized structures and optimized queue handling to avoid redundant data overhead.

---

## 2. Database Entities & Storage Optimization Requirements
* **Core Entities (`categories`, `transactions`):** 
  * Structure the local SQLite tables to be fully normalized.
  * `categories` must store metadata (UUID, name, type, icon, color, updated timestamp) so that transaction rows only reference category IDs, eliminating data duplication.
  * `transactions` must store financial records cleanly with typed columns, ensuring fast indexing and minimal binary storage overhead.
* **Push-Only Outbox Queue (`sync_queue`):**
  * Implement an outbox queue mechanism to capture local mutations (`INSERT`, `UPDATE`, `DELETE`) for offline-first reliability.
  * The queue design must prioritize **storage efficiency** (either via typed columns matching entity fields or highly optimized payloads) to ensure minimal storage consumption and fast FIFO processing.

---

## 3. Implementation Guidelines (Drift & Drift Flutter)
* **Framework Integration:** Utilize `drift_flutter` for setting up the local database instance and managing database file lifecycle correctly across mobile platforms.
* **Atomic Transactions:** All CRUD operations on transactions/categories must execute within a local SQLite transaction (`database.transaction(...)`) to guarantee atomicity—ensuring that changes to the main tables and the corresponding mutation logs in the sync queue succeed or roll back together.
* **Type-Safety & Performance:** Avoid unnecessary serialization bloat where possible, ensuring high-performance local queries and seamless future integration with a cloud background sync worker.