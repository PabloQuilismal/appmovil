// ============================================================
// ARCHIVO: lib/services/notification_service.dart
// DESCRIPCIÓN: Notificaciones push con FCM (sin local notifications)
// ============================================================

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Mensaje en background: ${message.messageId}');
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Mensaje recibido: ${message.notification?.title}');
    });

    await saveTokenToFirestore();

    _messaging.onTokenRefresh.listen((token) async {
      await _saveToken(token);
    });
  }

  static Future<void> saveTokenToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final token = await _messaging.getToken();
    if (token == null) return;
    await _saveToken(token);
  }

  static Future<void> _saveToken(String token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .update({'fcmToken': token});
    debugPrint('Token FCM guardado');
  }

  static Future<void> notifyParent({
    required String studentId,
    required String topic,
    required String tip,
  }) async {
    try {
      final studentDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(studentId)
          .get();

      final parentId = studentDoc.data()?['linkedParentId'] as String?;
      if (parentId == null) return;

      final parentDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(parentId)
          .get();

      final parentToken = parentDoc.data()?['fcmToken'] as String?;
      if (parentToken == null) return;

      await FirebaseFirestore.instance.collection('notifications').add({
        'to': parentToken,
        'parentId': parentId,
        'studentId': studentId,
        'topic': topic,
        'tip': tip,
        'title': 'Tu estudiante necesita apoyo',
        'body': 'Ha consultado sobre "$topic". Toca para ver consejos.',
        'timestamp': FieldValue.serverTimestamp(),
        'sent': false,
      });

      debugPrint('Notificacion guardada para padre: $parentId');
    } catch (e) {
      debugPrint('Error guardando notificacion: $e');
    }
  }
}