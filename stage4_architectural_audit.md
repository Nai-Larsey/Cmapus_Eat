# Stage 4 Architectural Audit: Distributed Systems & Transactional Integrity

This document provides a senior-level technical audit of the Stage 4 implementation for CampusEats, focusing on systemic reliability and correctness in a multi-user environment.

---

## 1. Transaction Safety & Concurrency Analysis

The "Place Order" operation is the most architecturally sensitive part of the system due to its reliance on shared state (`menu_item/stock`).

### Distributed Contention Resolution
Firestore transactions utilize an **Optimistic Concurrency Control (OCC)** model. Unlike traditional RDBMS row-level locks that block others, Firestore transactions perform a "Read-Validate-Commit" cycle:
*   **The Re-read Requirement:** If any of the documents read within a transaction are modified by another process before the commit, the transaction automatically retries. This re-reads the fresh state to ensure the `stock >= quantity` check remains valid.
*   **Atomic Guarantees:** The transaction is **truly atomic**. Either all writes (Stock decrement, Global Order creation, User Order creation) succeed, or none do. This eliminates the risk of "partial orders" where money is deducted but stock is not updated.

---

## 2. Edge Case & Failure Handling Review

### Double-Submission Risk
A common UX failure is the "double-tap" on the checkout button. To mitigate this:
1.  **UI-Level Locking:** The `OrderViewModel` must implement a `isProcessing` flag that disables the button immediately upon the first tap.
2.  **Idempotency Keys:** Every order should be assigned a client-side generated UUID before the transaction starts. This key is stored in the order document. If a retry or network jitter causes a duplicate write attempt, the server-side logic can reject the second write if the ID already exists.

### Failure Recovery
*   **Network Jitter:** If the network drops during the commit phase, the client might receive a timeout error while the server succeeded. This is where the **Idempotency Key** is critical for reconciliation.
*   **App Crash:** Since the cart is stored in Hive (Local), it survives app crashes. If the app crashes mid-transaction, the cart remains intact, allowing the user to restart the process.

---

## 3. Offline Consistency Evaluation

### Order Placement Constraint
**Offline orders are intentionally blocked.** In a stock-sensitive system, allowing an "offline order queue" introduces a high risk of **Over-selling**. If a user is offline, we cannot verify the real-time stock state. 
*   **Reconciliation:** The system ensures that the Hive Cart is only cleared *after* a successful transaction callback from Firestore. This provides a "Fail-Safe" mechanism where the user's intent is never lost until it is officially recorded on the server.

---

## 4. Cross-Collection Data Integrity

### Batch Write vs. Transaction
For the dual-write to `users/{uid}/orders` and `/orders`, a **Firestore Transaction** is superior to a Batch Write. 
*   **Why:** A Batch Write is atomic for the writes but doesn't allow for a conditional check based on a read. Since we must read the `menu` stock levels before writing the order, a Transaction is the only correct distributed pattern.
*   **Consistency Guarantee:** By including both collection writes in a single transaction block, we ensure that the Student's personal history and the Admin's kitchen queue are always perfect mirrors of each other.

---

## 5. Production Reliability Enhancements

### Recommended Hardening Measures:
1.  **Transaction Retry Limits:** Firestore defaults to 5 retries. In extreme contention cases (e.g., a limited-time meal drop), the UI should handle "Busy Server" errors gracefully by asking the user to wait 2 seconds.
2.  **Optimistic UI Locking:** While the transaction is pending, the app should prevent any modifications to the Hive Cart to avoid "Cart Shifting" where the item being ordered is changed while the network request is in flight.
3.  **Server-Side Validation:** While client-side transactions are powerful, critical validation (like checking if the cafeteria is actually "open") should ideally be mirrored in Cloud Functions to protect against malicious actors using the client SDK directly.
