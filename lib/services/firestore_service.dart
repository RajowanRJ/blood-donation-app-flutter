import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/donor_model.dart';
import '../models/blood_request_model.dart';
import '../utils/haversine.dart';

class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseFirestore get db => FirebaseFirestore.instance;

  Future<void> addDonor(DonorModel donor) async {
    await _db.collection('donors').add(donor.toMap());
  }

  Future<List<DonorModel>> searchDonors(String bloodGroup, double reqLat, double reqLng) async {
    final snapshot = await _db.collection('donors')
        .where('bloodGroup', isEqualTo: bloodGroup)
        .where('isAvailable', isEqualTo: true)
        .get();

    List<DonorModel> donors = snapshot.docs.map((doc) => DonorModel.fromMap(doc.data(), doc.id)).toList();

    // Sort by location (nearest first)
    donors.sort((a, b) {
      double distA = Haversine.distance(reqLat, reqLng, a.locationLat, a.locationLng);
      double distB = Haversine.distance(reqLat, reqLng, b.locationLat, b.locationLng);
      return distA.compareTo(distB);
    });

    return donors;
  }
  
  Future<void> sendBloodRequest(BloodRequestModel request) async {
    await _db.collection('bloodRequests').add(request.toMap());
  }
  
  Stream<List<BloodRequestModel>> getRequestsForDonor(String donorId) {
    return _db.collection('bloodRequests')
        .where('donorId', isEqualTo: donorId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BloodRequestModel.fromMap(doc.data(), doc.id)).toList());
  }
  
  Future<void> updateRequestStatus(String requestId, String status, {String? reason}) async {
    Map<String, dynamic> updateData = {'status': status};
    if (reason != null) updateData['cancellationReason'] = reason;
    await _db.collection('bloodRequests').doc(requestId).update(updateData);
  }

  Future<void> acceptRequestAndUpdateDonor(String requestId, String donorId) async {
    WriteBatch batch = _db.batch();
    
    // update request
    DocumentReference reqRef = _db.collection('bloodRequests').doc(requestId);
    batch.update(reqRef, {'status': 'accepted'});
    
    // update donor
    DocumentReference donorRef = _db.collection('donors').doc(donorId);
    DateTime today = DateTime.now();
    DateTime availableAfter = today.add(const Duration(days: 90));
    batch.update(donorRef, {
      'isAvailable': false,
      'lastDonatedDate': Timestamp.fromDate(today),
      'availableAfter': Timestamp.fromDate(availableAfter),
    });
    
    await batch.commit();
  }
  
  Future<void> checkAndRestoreAvailability(String donorId) async {
    DocumentSnapshot doc = await _db.collection('donors').doc(donorId).get();
    if (!doc.exists) return;
    
    DonorModel donor = DonorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    if (!donor.isAvailable && donor.availableAfter != null) {
      if (DateTime.now().isAfter(donor.availableAfter!) || DateTime.now().isAtSameMomentAs(donor.availableAfter!)) {
        await _db.collection('donors').doc(donorId).update({'isAvailable': true});
      }
    }
  }

  // Utility to fetch a single donor (useful for getting the current logged in donor profile)
  Future<DonorModel?> getDonorByPhoneAndPin(String phone, String pinHash) async {
    final snapshot = await _db.collection('donors')
      .where('phone', isEqualTo: phone)
      .where('pinHash', isEqualTo: pinHash)
      .limit(1)
      .get();
      
    if (snapshot.docs.isNotEmpty) {
      return DonorModel.fromMap(snapshot.docs.first.data(), snapshot.docs.first.id);
    }
    return null;
  }
}
