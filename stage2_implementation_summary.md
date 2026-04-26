# Stage 2 Implementation Summary: Auth & Role-Based Access

This document details the implementation of the authentication and role-based access control (RBAC) for CampusEats.

---

## 1. Authentication Flow & Role Detection

### The Workflow:
1.  **Main Entry:** `main.dart` initializes Firebase and provides `AuthViewModel` to the entire widget tree.
2.  **State Listener:** `AuthViewModel` listens to `authStateChanges()`.
3.  **Role Fetching:** As soon as a user logs in, the `AuthViewModel` immediately calls `_loadUserRole(uid)`.
4.  **UI Decision:** The `AuthWrapper` observes the `AuthViewModel`.
    *   If `isLoading` or `isRoleLoading` is true, it shows a `LoadingScreen`. This prevents the "flash" of the wrong screen (Student home appearing before Admin role is verified).
    *   It then routes based on the `isAdmin` boolean.

---

## 2. Error Handling Strategy

### Service Layer:
*   **AuthService:** Uses a centralized `_handleAuthError` method to map complex `FirebaseAuthException` codes to user-friendly strings.
*   **DatabaseService:** Explicitly handles the case where a user is authenticated but their Firestore document is missing (a critical edge case in Firebase).

### ViewModel Layer:
*   **Stateful Error Storage:** Errors are captured in a nullable `_errorMessage` field.
*   **UI Propagation:** The UI can observe `errorMessage` and show a Snackbar or Alert.
*   **Loading States:** Separate `isLoading` (for general auth) and `isRoleLoading` (specifically for Firestore fetch) ensures the UI stays in a controlled state during asynchronous transitions.

---

## 3. Handling Critical Edge Cases

| Edge Case | Implementation Solution |
| :--- | :--- |
| **Missing User Document** | `DatabaseService` throws a specific exception if `doc.exists` is false. `AuthViewModel` catches this and ensures `isAdmin` defaults to `false`. |
| **Race Conditions** | `AuthWrapper` explicitly checks `isRoleLoading`. The UI remains on the Loading screen until the role fetch is confirmed. |
| **Network Failure** | `AuthService` maps `network-request-failed` to a friendly message. The UI can retry the login action. |
| **Logout Reset** | `AuthViewModel` explicitly resets `_user = null`, `_isAdmin = false`, and `_isLoading = false` upon logout, ensuring no "stale" data remains for the next user. |

---

## 4. Bonus: Advanced Role Management

### Manually Setting an Admin
To grant a user Admin privileges, navigate to the Firebase Console:
1.  Go to **Firestore Database**.
2.  Find the `users` collection.
3.  Locate the document with the user's `uid`.
4.  Change the `isAdmin` field value to `true`.
*The app will automatically reflect this change upon the next login (or immediate refresh if using a Snapshot listener).*

### Moving to Firebase Custom Claims
While Firestore-based roles are excellent for real-time UI, **Custom Claims** are more secure for server-side operations.
*   **How to extend:** Use a Cloud Function that triggers when the `isAdmin` field in Firestore changes. This function can use the Firebase Admin SDK to set a custom claim: `admin: true`.
*   **Benefit:** Custom Claims are part of the JWT (token). They can be checked directly in Security Rules without an additional `get()` call, reducing latency and cost:
    ```javascript
    allow write: if request.auth.token.admin == true;
    ```
