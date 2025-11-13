import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/staff.dart';

final staffRepositoryProvider = Provider<StaffRepository>((ref) =>
    StaffRepository(ref.read));

class StaffRepository {
  final Reader _read;
  StaffRepository(this._read);

  FirebaseFirestore get _db => _read(dbCheckinProvider);

  Stream<List<Staff>> watchStaff(String institutionId) {
    return _db.collection('institutions/$institutionId/staff')
      .where('active', isEqualTo: true)
      .where('face_enrolled', isEqualTo: true)
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map((d) => Staff.fromMap(d.id, d.data())).toList());
  }

  Future<void> upsertStaff(String institutionId, Staff staff, {String? createdBy}) async {
    final ref = _db.doc('institutions/$institutionId/staff/${staff.id}');
    await ref.set({
      ...staff.toMap(),
      'active': true,
      'face_enrolled': false,
      if (createdBy != null) 'created_by_uid': createdBy,
      if (createdBy != null) 'created_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

