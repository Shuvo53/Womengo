// Firebase Cloud Messaging Service Worker
// This file is required for Firebase messaging to work in the background

// Import Firebase scripts for service worker
importScripts('https://www.gstatic.com/firebasejs/9.0.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.0.0/firebase-messaging-compat.js');

// Initialize Firebase app in service worker
firebase.initializeApp({
  apiKey: "AIzaSyDKhBCKr4Y7SAmWKaFSIobRNCq_dpuV9-w",
  authDomain: "womengo-6094f.firebaseapp.com",
  projectId: "womengo-6094f",
  storageBucket: "womengo-6094f.firebasestorage.app",
  messagingSenderId: "514040497395",
  appId: "1:514040497395:web:6994c4d8f81afe9120e386",
  measurementId: "G-EVM0L0MNQ4"
});

// Initialize Firebase Cloud Messaging
const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  
  // Customize notification here
  const notificationTitle = payload.notification?.title || 'New message';
  const notificationOptions = {
    body: payload.notification?.body || 'You have a new message',
    icon: '/icons/Icon-192.png',
    badge: '/icons/Icon-192.png',
    tag: 'womengo-notification',
    requireInteraction: false,
    actions: [
      {
        action: 'open',
        title: 'Open App'
      }
    ]
  };

  return self.registration.showNotification(notificationTitle, notificationOptions);
});

// Handle notification click
self.addEventListener('notificationclick', (event) => {
  console.log('[firebase-messaging-sw.js] Notification click received.');

  event.notification.close();

  // Handle different actions
  if (event.action === 'open') {
    // Open the app
    event.waitUntil(
      clients.matchAll({type: 'window', includeUncontrolled: true}).then((clientList) => {
        // If there's already a window open, focus it
        for (const client of clientList) {
          if (client.url.includes(self.location.origin) && 'focus' in client) {
            return client.focus();
          }
        }
        // If no window is open, open a new one
        if (clients.openWindow) {
          return clients.openWindow('/');
        }
      })
    );
  } else {
    // Default action - open the app
    event.waitUntil(
      clients.matchAll({type: 'window', includeUncontrolled: true}).then((clientList) => {
        for (const client of clientList) {
          if (client.url.includes(self.location.origin) && 'focus' in client) {
            return client.focus();
          }
        }
        if (clients.openWindow) {
          return clients.openWindow('/');
        }
      })
    );
  }
});

// Handle push events (alternative to onBackgroundMessage)
self.addEventListener('push', (event) => {
  if (event.data) {
    const payload = event.data.json();
    console.log('[firebase-messaging-sw.js] Push event received:', payload);
    
    const notificationTitle = payload.notification?.title || 'Womengo';
    const notificationOptions = {
      body: payload.notification?.body || 'You have a new notification',
      icon: '/icons/Icon-192.png',
      badge: '/icons/Icon-192.png',
      tag: 'womengo-push'
    };

    event.waitUntil(
      self.registration.showNotification(notificationTitle, notificationOptions)
    );
  }
});



