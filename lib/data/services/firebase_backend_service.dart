import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';

class AuthUserProfile {
  const AuthUserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    required this.isAnonymous,
  });

  final String uid;
  final String email;
  final String displayName;
  final String role; // 'customer' | 'driver' | 'admin'
  final bool isAnonymous;
}

/// Manages Firebase Auth & Cloud Firestore real-time synchronization.
/// Gracefully degrades to local mode when Firebase is not initialized (e.g., tests)
/// or when Firestore API/database has not been provisioned yet.
class FirebaseBackendService {
  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  FirebaseAuth? get _auth => isFirebaseReady ? FirebaseAuth.instance : null;
  FirebaseFirestore? get _db =>
      isFirebaseReady ? FirebaseFirestore.instance : null;

  Stream<AuthUserProfile?> authStateChanges() {
    final auth = _auth;
    if (auth == null) return const Stream.empty();
    return auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      var role = 'customer';
      var displayName = user.displayName ??
          (user.isAnonymous ? 'Tamu Sarana Hijau' : (user.email ?? 'Pengguna'));
      try {
        final doc = await _db?.collection('users').doc(user.uid).get();
        if (doc != null && doc.exists) {
          final data = doc.data();
          if (data != null) {
            role = (data['role'] as String?) ?? role;
            displayName = (data['displayName'] as String?) ?? displayName;
          }
        }
      } catch (_) {
        // Ignore Firestore read failures if database is not yet active
      }
      return AuthUserProfile(
        uid: user.uid,
        email: user.email ?? '',
        displayName: displayName,
        role: role,
        isAnonymous: user.isAnonymous,
      );
    });
  }

  Future<AuthUserProfile?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) return null;
    final cred = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) return null;
    return AuthUserProfile(
      uid: user.uid,
      email: user.email ?? email.trim(),
      displayName: user.displayName ?? email.trim().split('@').first,
      role: 'customer',
      isAnonymous: false,
    );
  }

  Future<AuthUserProfile?> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String role,
  }) async {
    final auth = _auth;
    if (auth == null) return null;
    final cred = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) return null;
    await user.updateDisplayName(displayName.trim());

    final safeRole = role == 'driver' ? 'driver' : 'customer';
    try {
      await _db?.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email ?? email.trim(),
        'displayName': displayName.trim(),
        'role': safeRole,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Allow auth to succeed even if Firestore isn't provisioned yet
    }

    return AuthUserProfile(
      uid: user.uid,
      email: user.email ?? email.trim(),
      displayName: displayName.trim(),
      role: safeRole,
      isAnonymous: false,
    );
  }

  Future<AuthUserProfile?> signInAnonymously() async {
    final auth = _auth;
    if (auth == null) return null;
    final cred = await auth.signInAnonymously();
    final user = cred.user;
    if (user == null) return null;
    return AuthUserProfile(
      uid: user.uid,
      email: '',
      displayName: 'Tamu Sarana Hijau',
      role: 'customer',
      isAnonymous: true,
    );
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  Stream<List<ShipmentOrder>> watchOrders() {
    final db = _db;
    if (db == null) return const Stream.empty();
    return db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => _orderFromMap(d.data()))
              .whereType<ShipmentOrder>()
              .toList(),
        );
  }

  Future<void> saveOrder(ShipmentOrder order) async {
    final db = _db;
    final uid = _auth?.currentUser?.uid ?? 'guest';
    if (db == null) return;
    await db.collection('orders').doc(order.id).set({
      'id': order.id,
      'customerUid': uid,
      'customer': order.customer,
      'category': order.category,
      'commodity': order.commodity,
      'pickup': order.pickup,
      'stops': order.stops,
      'dropoff': order.dropoff,
      'distanceKm': order.distanceKm,
      'weightKg': order.weightKg,
      'vehicle': order.vehicle,
      'roadAccess': order.roadAccess,
      'tags': order.tags,
      'status': order.status.name,
      'stepIndex': order.stepIndex,
      'vendorName': order.vendorName,
      'driverUid': '',
      'driverName': order.driverName,
      'modalPrice': order.modalPrice,
      'sellPrice': order.sellPrice,
      'extraCost': order.extraCost,
      'docs': {
        'doReady': order.docs.doReady,
        'suratJalan': order.docs.suratJalan,
        'fotoPickup': order.docs.fotoPickup,
        'epod': order.docs.epod,
        'beritaAcara': order.docs.beritaAcara,
      },
      'eta': order.eta,
      'paymentMethod': order.paymentMethod.name,
      'rating': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateOrderFields(
    String orderId,
    Map<String, Object?> fields,
  ) async {
    final db = _db;
    if (db == null) return;
    await db.collection('orders').doc(orderId).update({
      ...fields,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> sendOrderChatMessage({
    required String orderId,
    required ChatMessage message,
  }) async {
    final db = _db;
    final uid = _auth?.currentUser?.uid ?? 'guest';
    if (db == null) return;
    await db.collection('orders').doc(orderId).collection('messages').add({
      'senderUid': uid,
      'fromCustomer': message.fromCustomer,
      'text': message.text,
      'time': message.time,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  ShipmentOrder? _orderFromMap(Map<String, dynamic> m) {
    try {
      final statusStr = (m['status'] as String?) ?? 'pendingHybrid';
      final status = OrderStatus.values.firstWhere(
        (e) => e.name == statusStr,
        orElse: () => OrderStatus.pendingHybrid,
      );
      final pmStr = (m['paymentMethod'] as String?) ?? 'virtualAccount';
      final pm = PaymentMethod.values.firstWhere(
        (e) => e.name == pmStr,
        orElse: () => PaymentMethod.virtualAccount,
      );
      final docsMap = (m['docs'] as Map<String, dynamic>?) ?? const {};
      return ShipmentOrder(
        id: (m['id'] as String?) ?? 'SH-000',
        category: (m['category'] as String?) ?? 'Pertanian',
        commodity: (m['commodity'] as String?) ?? 'Muatan Tani',
        customer: (m['customer'] as String?) ?? 'Customer',
        pickup: (m['pickup'] as String?) ?? '-',
        stops: ((m['stops'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        dropoff: (m['dropoff'] as String?) ?? '-',
        distanceKm: (m['distanceKm'] as num?)?.toInt() ?? 100,
        weightKg: (m['weightKg'] as num?)?.toInt() ?? 1000,
        vehicle: (m['vehicle'] as String?) ?? 'CDE Engkel',
        roadAccess: (m['roadAccess'] as String?) ?? 'Aspal Utama',
        tags: ((m['tags'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        status: status,
        stepIndex: (m['stepIndex'] as num?)?.toInt() ?? 0,
        vendorName: (m['vendorName'] as String?) ?? '-',
        driverName: (m['driverName'] as String?) ?? '-',
        modalPrice: (m['modalPrice'] as num?)?.toInt() ?? 0,
        sellPrice: (m['sellPrice'] as num?)?.toInt() ?? 0,
        extraCost: (m['extraCost'] as num?)?.toInt() ?? 0,
        docs: ShipmentDocs(
          doReady: (docsMap['doReady'] as bool?) ?? true,
          suratJalan: (docsMap['suratJalan'] as bool?) ?? false,
          fotoPickup: (docsMap['fotoPickup'] as bool?) ?? false,
          epod: (docsMap['epod'] as bool?) ?? false,
          beritaAcara: (docsMap['beritaAcara'] as bool?) ?? false,
        ),
        eta: (m['eta'] as String?) ?? '-',
        paymentMethod: pm,
      );
    } catch (_) {
      return null;
    }
  }
}
