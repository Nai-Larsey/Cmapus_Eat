const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

/**
 * Triggered when an order's status changes.
 * Notifies the student when their food is 'ready'.
 */
exports.notifyUserOnOrderReady = functions.firestore
    .document('orders/{orderId}')
    .onUpdate(async (change, context) => {
        const newValue = change.after.data();
        const previousValue = change.before.data();

        // Only notify if status changed to 'ready'
        if (previousValue.status !== 'ready' && newValue.status === 'ready') {
            const userId = newValue.userId;
            
            // 1. Fetch user's FCM Token from Firestore
            const userDoc = await admin.firestore().collection('users').doc(userId).get();
            
            if (!userDoc.exists) {
                console.log('User profile not found');
                return null;
            }

            const fcmToken = userDoc.data().fcmToken;
            if (!fcmToken) {
                console.log('User has no FCM token saved');
                return null;
            }

            // 2. Construct the message
            const message = {
                notification: {
                    title: 'Order Ready! 🍔',
                    body: 'Your meal is hot and ready for pickup at the cafeteria!',
                },
                token: fcmToken,
            };

            // 3. Send via FCM
            try {
                await admin.messaging().send(message);
                console.log(`Notification sent to user ${userId}`);
            } catch (error) {
                console.error('Error sending notification:', error);
            }
        }
        return null;
    });

/**
 * Triggered when a new order is placed.
 * Notifies all Admins so they can start preparing food.
 */
exports.notifyAdminsOnNewOrder = functions.firestore
    .document('orders/{orderId}')
    .onCreate(async (snapshot, context) => {
        const orderData = snapshot.data();
        const cafeteria = orderData.cafeteria;

        // 1. Find all admins for this cafeteria
        const adminsSnapshot = await admin.firestore()
            .collection('users')
            .where('isAdmin', '==', true)
            .where('cafeteria', '==', cafeteria)
            .get();

        if (adminsSnapshot.empty) {
            console.log('No admins found to notify');
            return null;
        }

        // 2. Collect all Admin tokens
        const tokens = [];
        adminsSnapshot.forEach(doc => {
            const token = doc.data().fcmToken;
            if (token) tokens.push(token);
        });

        if (tokens.length === 0) {
            console.log('No admin tokens found');
            return null;
        }

        // 3. Construct multicast message
        const message = {
            notification: {
                title: 'New Order Received! 📥',
                body: `A new order has been placed at ${cafeteria}. Check the dashboard!`,
            },
            tokens: tokens,
        };

        // 4. Send via FCM
        try {
            const response = await admin.messaging().sendEachForMulticast(message);
            console.log(`${response.successCount} admin notifications sent`);
        } catch (error) {
            console.error('Error sending admin notifications:', error);
        }

        return null;
    });
