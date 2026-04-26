# Technical Justification: Cloud Messaging & Real-Time Notifications

This document outlines the architecture for the **CampusEats** push notification system, specifically addressing the requirements for order status updates and admin alerts.

---

## 1. Architecture: Server-Side Triggers (The "Gold Standard")

To fulfill the requirement: *"When an order status changes to 'ready', send a push notification to the student,"* a production-grade system uses **Firebase Cloud Functions (Background Triggers)** rather than client-side logic.

### Why Server-Side?
1.  **Reliability:** The notification is sent even if the Admin's app crashes or the network blips immediately after updating the status.
2.  **Security:** The API keys for FCM remain on the server, not exposed in the Flutter binary.
3.  **Battery Efficiency:** The student's device doesn't need to poll Firestore constantly; it receives a lightweight wake-up signal from FCM.

### Implementation Workflow (Logical Path)
1.  **Status Change:** Admin updates `orders/{orderId}/status` to `"ready"` via the `AdminOrdersView`.
2.  **Trigger:** A Cloud Function `onUpdate` listens to the `orders` collection.
3.  **Identification:** The function reads the `userId` from the order document.
4.  **Token Retrieval:** The function fetches the `fcmToken` from `users/{userId}/fcmToken` (implemented in `NotificationService`).
5.  **Dispatch:** The function calls the FCM Admin SDK to send a high-priority message:
    *   **Title:** *"Order Ready! 🍔"*
    *   **Body:** *"Your order #${orderId.substring(0,5)} is ready for pickup."*

---

## 2. Admin Alerts: Topic-Based Messaging

For the requirement: *"When a new order is placed, send a notification to all admins,"* we utilize **FCM Topics**.

### Strategy: `admins` Topic
1.  **Subscription:** Upon login, if `isAdmin == true`, the app subscribes the device to the `admins` topic: `FirebaseMessaging.instance.subscribeToTopic('admins')`.
2.  **New Order Trigger:** When `placeOrder` transaction completes, a Cloud Function `onCreate` triggers on the `orders` collection.
3.  **Broadcast:** The function sends a message to the `admins` topic:
    *   **Title:** *"New Order! 🚀"*
    *   **Body:** *"A new order has been placed. Check the kitchen queue."*

---

## 3. Client-Side Implementation Status

The current Flutter implementation (`NotificationService`) handles:
*   **Permissions:** Requesting user consent for alerts and sounds.
*   **Token Management:** Retrieving unique device tokens and syncing them to Firestore for targeted delivery.
*   **Foreground Listening:** Handling notifications while the app is active to show in-app feedback.

This architecture ensures the system is **scalable** and follows **distributed systems best practices**.
