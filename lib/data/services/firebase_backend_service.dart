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
        'verified': false,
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

  // ================= ORDERS =================

  Stream<List<ShipmentOrder>> watchOrders({String role = 'customer'}) {
    final db = _db;
    final user = _auth?.currentUser;
    if (db == null || user == null) return const Stream.empty();

    Query<Map<String, dynamic>> query = db.collection('orders');
    if (role == 'admin') {
      query = query.orderBy('createdAt', descending: true).limit(50);
    } else if (role == 'driver') {
      query = query
          .where('status', isEqualTo: 'pendingHybrid')
          .limit(50);
    } else {
      query = query
          .where('customerUid', isEqualTo: user.uid)
          .limit(50);
    }

    return query.snapshots().map(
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
      'pickupLat': order.pickupLat,
      'pickupLng': order.pickupLng,
      'dropoffLat': order.dropoffLat,
      'dropoffLng': order.dropoffLng,
      'distanceKm': order.distanceKm,
      'weightKg': order.weightKg,
      'quantity': order.quantity,
      'quantityUnit': order.quantityUnit,
      'lengthCm': order.lengthCm,
      'widthCm': order.widthCm,
      'heightCm': order.heightCm,
      'cargoCondition': order.cargoCondition,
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
      'rating': order.rating,
      'reviewNote': order.reviewNote,
      'recipientName': order.recipientName,
      'epodNote': order.epodNote,
      'epodSigned': order.epodSigned,
      'pickupPhotoLabel': order.pickupPhotoLabel,
      'bids': order.bids.map(_bidToMap).toList(),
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

  // ================= REAL-TIME ORDER CHAT =================

  Stream<List<ChatMessage>> watchOrderMessages(String orderId) {
    final db = _db;
    if (db == null) return const Stream.empty();
    return db
        .collection('orders')
        .doc(orderId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .limit(100)
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            return ChatMessage(
              fromCustomer: (data['fromCustomer'] as bool?) ?? true,
              text: (data['text'] as String?) ?? '',
              time: (data['time'] as String?) ?? '',
            );
          }).toList(),
        );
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

  // ================= VENDORS & MASTER DATA =================

  Stream<List<VendorPartner>> watchVendors() {
    final db = _db;
    if (db == null) return const Stream.empty();
    return db.collection('vendors').limit(100).snapshots().map(
          (snap) => snap.docs
              .map((d) => _vendorFromMap(d.data()))
              .whereType<VendorPartner>()
              .toList(),
        );
  }

  Future<void> saveVendor(VendorPartner vendor) async {
    final db = _db;
    if (db == null) return;
    await db.collection('vendors').doc(vendor.id).set({
      'id': vendor.id,
      'name': vendor.name,
      'region': vendor.region,
      'pool': vendor.pool,
      'fleet': vendor.fleet,
      'rating': vendor.rating,
      'trips': vendor.trips,
      'specialization': vendor.specialization,
      'priceFactor': vendor.priceFactor,
      'etaPickup': vendor.etaPickup,
      'verified': vendor.verified,
      'coverageArea': vendor.coverageArea,
      'available': vendor.available,
    });
  }

  Future<void> updateVendorFields(
    String vendorId,
    Map<String, Object?> fields,
  ) async {
    final db = _db;
    if (db == null) return;
    await db.collection('vendors').doc(vendorId).update(fields);
  }

  Future<void> saveVehicleCatalog(VehicleCatalogItem item) async {
    final db = _db;
    if (db == null) return;
    await db.collection('vehicles').doc(item.id).set({
      'id': item.id,
      'name': item.name,
      'shortName': item.shortName,
      'maxWeightKg': item.maxWeightKg,
      'dimensions': item.dimensions,
      'baseFare': item.baseFare,
      'perKmRate': item.perKmRate,
      'fullDayFare': item.fullDayFare,
      'agriNote': item.agriNote,
      'maxVolumeM3': item.maxVolumeM3,
      'maxHeightCm': item.maxHeightCm,
      'supportsOffroad': item.supportsOffroad,
      'supportsCooling': item.supportsCooling,
    });
  }

  Future<void> saveCommodityCatalog(CommodityCatalogItem item) async {
    final db = _db;
    if (db == null) return;
    await db.collection('commodities').doc(item.id).set({
      'id': item.id,
      'name': item.name,
      'category': item.category,
      'defaultCondition': item.defaultCondition.name,
      'defaultPacking': item.defaultPacking,
      'handlingHint': item.handlingHint,
    });
  }

  Future<void> saveIssue(OrderIssue issue) async {
    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db == null || uid == null) return;
    await db.collection('issues').doc(issue.id).set({
      'id': issue.id,
      'orderId': issue.orderId,
      'reporterUid': uid,
      'reporter': issue.reporter,
      'category': issue.category,
      'description': issue.description,
      'status': issue.status,
      'resolutionNote': issue.resolutionNote,
      'createdAtLabel': issue.createdAtLabel,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> resolveIssue(String issueId, String resolutionNote) async {
    final db = _db;
    if (db == null || _auth?.currentUser == null) return;
    await db.collection('issues').doc(issueId).update({
      'status': 'resolved',
      'resolutionNote': resolutionNote,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> verifyUserAccount(String uid) async {
    final db = _db;
    if (db == null) return;
    await db.collection('users').doc(uid).update({'verified': true});
  }

  static Map<String, Object?> _bidToMap(VendorBid b) => {
        'id': b.id,
        'orderId': b.orderId,
        'vendorId': b.vendorId,
        'vendorName': b.vendorName,
        'vehicle': b.vehicle,
        'offerPrice': b.offerPrice,
        'etaPickup': b.etaPickup,
        'note': b.note,
        'createdAtLabel': b.createdAtLabel,
        'status': b.status,
      };

  static VendorBid? _bidFromMap(dynamic raw) {
    if (raw is! Map) return null;
    try {
      return VendorBid(
        id: (raw['id'] as String?) ?? '',
        orderId: (raw['orderId'] as String?) ?? '',
        vendorId: (raw['vendorId'] as String?) ?? '',
        vendorName: (raw['vendorName'] as String?) ?? '',
        vehicle: (raw['vehicle'] as String?) ?? '',
        offerPrice: (raw['offerPrice'] as num?)?.toInt() ?? 0,
        etaPickup: (raw['etaPickup'] as String?) ?? '',
        note: (raw['note'] as String?) ?? '',
        createdAtLabel: (raw['createdAtLabel'] as String?) ?? '',
        status: (raw['status'] as String?) ?? 'pending',
      );
    } catch (_) {
      return null;
    }
  }

  VendorPartner? _vendorFromMap(Map<String, dynamic> m) {
    try {
      return VendorPartner(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        region: (m['region'] as String?) ?? 'Jawa Tengah',
        pool: (m['pool'] as String?) ?? '-',
        fleet: (m['fleet'] as String?) ?? '-',
        rating: (m['rating'] as num?)?.toDouble() ?? 4.7,
        trips: (m['trips'] as num?)?.toInt() ?? 0,
        specialization: (m['specialization'] as String?) ?? '-',
        priceFactor: (m['priceFactor'] as num?)?.toDouble() ?? 1.0,
        etaPickup: (m['etaPickup'] as String?) ?? '45 mnt',
        verified: (m['verified'] as bool?) ?? false,
        coverageArea: (m['coverageArea'] as String?) ?? 'Lintas Provinsi',
        available: (m['available'] as bool?) ?? true,
      );
    } catch (_) {
      return null;
    }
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
      final rawBids = (m['bids'] as List<dynamic>?) ?? const [];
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
        pickupLat: (m['pickupLat'] as num?)?.toDouble() ?? -7.2246,
        pickupLng: (m['pickupLng'] as num?)?.toDouble() ?? 110.3712,
        dropoffLat: (m['dropoffLat'] as num?)?.toDouble() ?? -6.2906,
        dropoffLng: (m['dropoffLng'] as num?)?.toDouble() ?? 106.8669,
        distanceKm: (m['distanceKm'] as num?)?.toInt() ?? 100,
        weightKg: (m['weightKg'] as num?)?.toInt() ?? 1000,
        quantity: (m['quantity'] as num?)?.toInt() ?? 1,
        quantityUnit: (m['quantityUnit'] as String?) ?? 'Koli',
        lengthCm: (m['lengthCm'] as num?)?.toInt() ?? 200,
        widthCm: (m['widthCm'] as num?)?.toInt() ?? 140,
        heightCm: (m['heightCm'] as num?)?.toInt() ?? 140,
        cargoCondition:
            (m['cargoCondition'] as String?) ?? 'Segar / Mudah Busuk',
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
        rating: (m['rating'] as num?)?.toInt() ?? 0,
        reviewNote: (m['reviewNote'] as String?) ?? '',
        recipientName: (m['recipientName'] as String?) ?? '',
        epodNote: (m['epodNote'] as String?) ?? '',
        epodSigned: (m['epodSigned'] as bool?) ?? false,
        pickupPhotoLabel: (m['pickupPhotoLabel'] as String?) ?? '',
        bids: rawBids.map(_bidFromMap).whereType<VendorBid>().toList(),
      );
    } catch (_) {
      return null;
    }
  }
}
