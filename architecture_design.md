# CampusEats System Foundation Design (Stage 1)

This document outlines the complete backend architecture and system foundation for the CampusEats production-level mobile application for Valley View University.

---

## 1. Firestore Data Model

### ASCII Diagram
```text
/users (Collection)
    /{uid} (Document)
        - name: String
        - email: String
        - role: String ("student" | "admin")
        - createdAt: Timestamp
        /orders (Subcollection)
            /{orderId} (Document) - Mirror of Global Order

/menu (Collection)
    /{itemId} (Document)
        - name: String
        - description: String
        - price: Double
        - imageUrl: String
        - category: String ("Breakfast", "Lunch", etc.)
        - stockQuantity: Int
        - isAvailable: Boolean
        - lastUpdated: Timestamp

/orders (Collection - Global)
    /{orderId} (Document)
        - userId: String (Reference to user)
        - items: List<Map>
            - itemId: String
            - name: String
            - quantity: Int
            - priceAtTime: Double
        - totalAmount: Double
        - status: String ("pending", "preparing", "ready", "completed", "cancelled")
        - timestamp: Timestamp
```

### Collection Details

| Collection | Field | Type | Purpose |
| :--- | :--- | :--- | :--- |
| **users** | `role` | String | Defines access level for Security Rules and UI branching. |
| **menu** | `stockQuantity` | Int | Track availability; used in transactions to prevent overselling. |
| **menu** | `isAvailable` | Bool | Admin toggle to hide/show items regardless of stock. |
| **orders** | `items` | List<Map> | Snapshot of ordered items to protect against future menu changes (price/name). |
| **orders** | `status` | String | Drives the real-time tracking system. |

### Duplication Justification (User Subcollection + Global Collection)
1. **Student Queries (User Subcollection):** Allows students to fetch their history using a simple collection reference without needing complex filters or composite indexes on a massive global collection.
2. **Admin Queries (Global Collection):** Allows admins to listen to *all* incoming orders across the entire university in real-time using a single listener.
3. **Security Isolation:** Provides a secondary layer of protection. A student's rules can strictly limit them to their subcollection, while Admin rules allow access to the global root.

---

## 2. Firestore Relationships & Data Flow

*   **Menu to Orders:** Orders contain a *snapshot* (de-normalized data) of menu items. This ensures that if a cafeteria changes a price or deletes an item, past orders remain accurate for accounting.
*   **Users to Orders:** Linked via `userId`. The duplication allows `O(1)` access for students to their own data and `O(N)` for admins to the whole system.
*   **Admin Access:** Admins subscribe to the `orders` global collection with a `.where('status', 'in', ['pending', 'preparing'])` filter to manage the kitchen workflow.
*   **Real-time Propagation:** The Flutter app uses `StreamBuilder` or `StreamProvider` to listen to `users/{uid}/orders/{orderId}`. When an admin updates the status in the *global* collection, a Cloud Function (or the client-side transaction) ensures both copies are updated, triggering the student's UI.

---

## 3. Firestore Security Rules (Production-Grade)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // --- Helper Functions ---
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isAdmin() {
      return isAuthenticated() && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }

    // --- Rules ---

    // Users Collection
    match /users/{userId} {
      allow read: if isAuthenticated();
      allow write: if (isOwner(userId) && !(request.resource.data.diff(resource.data).affectedKeys().hasAny(['role']))) || isAdmin();
      
      match /orders/{orderId} {
        allow read: if isOwner(userId) || isAdmin();
        allow write: if isAdmin();
      }
    }

    match /menu/{itemId} {
      allow read: if isAuthenticated();
      allow write: if isAdmin();
    }

    match /orders/{orderId} {
      allow read: if isAdmin() || (isAuthenticated() && resource.data.userId == request.auth.uid);
      allow create: if isAuthenticated();
      allow update: if isAdmin();
      allow delete: if false;
    }
  }
}
```

---

## 4. MVVM Architecture Design (Flutter)

### Project Structure
```text
lib/
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
├── models/
│   ├── user_model.dart
│   ├── menu_item_model.dart
│   └── order_model.dart
├── services/
│   ├── auth_service.dart
│   ├── database_service.dart
│   └── cart_service.dart
├── viewmodels/
│   ├── auth_viewmodel.dart
│   ├── menu_viewmodel.dart
│   ├── order_viewmodel.dart
│   └── admin_viewmodel.dart
└── views/
    ├── shared/
    ├── student/
    └── admin/
```

### Layer Responsibilities
*   **Models:** Data classes with serialization.
*   **Services:** Firebase and Hive API wrappers.
*   **ViewModels:** Business logic and state management.
*   **Views:** UI components.

---

## 5. Transaction Design (Place Order)

1.  **Read Phase:** Fetch current stock for all items in cart.
2.  **Validate Phase:** Ensure all items are available and stock is sufficient.
3.  **Write Phase:**
    *   Decrement stock in `/menu`.
    *   Write order to `/orders`.
    *   Write order to `/users/{uid}/orders`.
4.  **Error Handling:** Catch `FirebaseException` and inform user of specific stock shortages.

---

## 6. Offline Strategy (Hive Cart)

*   **Storage:** Local Hive box `cart_box`.
*   **Availability:** Always available offline for adding/editing items.
*   **Persistence:** Disk-backed persistence survives app restarts.
*   **Checkout:** Requires internet; transaction fails gracefully if offline.

---

## 7. Edge Cases & Pitfalls

1.  **Stock Over-allocation:** Solved by Transactions.
2.  **Unauthorized Role Change:** Solved by Security Rules.
3.  **Stale Menu Data:** Solved by real-time streams in `MenuViewModel`.
4.  **Transaction Latency:** Can be slow on poor connections; UI must show active loading state.
5.  **Partial Writes:** Solved by atomic Transactions.
