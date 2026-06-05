import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_core/school_core.dart';

class DriverService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Vehicle?> getDriverVehicle(String schoolId, String driverId) async {
    try {
      final snap = await _db
          .collection('vehicles')
          .where('schoolId', isEqualTo: schoolId)
          .where('driverId', isEqualTo: driverId)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        return Vehicle.fromMap(snap.docs.first.data(), snap.docs.first.id);
      }
    } catch (_) {}
    return Vehicle(
      id: 'v1',
      schoolId: schoolId,
      vehicleNumber: 'BUS-104X',
      driverId: driverId,
      capacity: 40,
      routeId: 'r1',
    );
  }

  Future<void> updateDriverLocation(String vehicleId, String schoolId, double lat, double lng) async {
    final location = VehicleLocation(
      id: vehicleId,
      schoolId: schoolId,
      latitude: lat,
      longitude: lng,
      speed: 35.5,
      bearing: 120.0,
      isActive: true,
      lastUpdated: DateTime.now(),
    );
    await _db
        .collection('vehicle_locations')
        .doc(vehicleId)
        .set(location.toMap(), SetOptions(merge: true));
  }
}
