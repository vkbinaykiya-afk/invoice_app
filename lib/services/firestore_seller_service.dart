import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/seller.dart';

class FirestoreSellerService {
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<void> saveSeller(Seller seller) async {
    final uid = _auth.currentUser!.uid;

    await _db.collection('users').doc(uid).set({
      'seller': {
        'businessName': seller.businessName,
        'gstin': seller.gstin,
        'address': seller.address,
        'state': seller.state,
      },
    }, SetOptions(merge: true));
  }

  static Future<Seller?> getSeller() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final doc = await _db.collection('users').doc(uid).get();

    if (!doc.exists) return null;

    final data = doc.data();
    if (data == null || data['seller'] == null) return null;

    final sellerData = data['seller'];

    return Seller(
      businessName: sellerData['businessName'] ?? '',
      gstin: sellerData['gstin'] ?? '',
      address: sellerData['address'] ?? '',
      state: sellerData['state'] ?? '',
    );
  }
}
