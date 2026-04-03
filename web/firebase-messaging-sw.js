importScripts("https://www.gstatic.com/firebasejs/9.10.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/9.10.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyDrFMJcyaRJxvo3WI7I8LWvCzALGcB8U7Q",
  appId: "1:1087413216668:android:0bef4bdcbf6b914fb45459",
  messagingSenderId: "1087413216668",
  projectId: "debtquest-61e20",
  authDomain: "debtquest-61e20.firebaseapp.com",
  storageBucket: "debtquest-61e20.firebasestorage.app",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((message) => {
  const title =
    message.notification?.title || "DebtQuest reward is waiting";
  const options = {
    body:
      message.notification?.body ||
      "Jump back in and protect today's streak.",
    icon: "/icons/Icon-192.png",
    badge: "/icons/Icon-maskable-192.png",
    data: message.data || {},
  };

  self.registration.showNotification(title, options);
});
