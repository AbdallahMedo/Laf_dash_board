import 'package:firebase_database/firebase_database.dart';

class DashboardService {
  final String serial;
  late final DatabaseReference _statusRef;

  DashboardService({required this.serial}) {
    _statusRef = FirebaseDatabase.instance.ref('Laminar/$serial/Status');
  }

  /// 1️⃣ Get all serials under Laminar
  static Future<List<String>> getAllSerials() async {
    final ref = FirebaseDatabase.instance.ref('Laminar');
    final snapshot = await ref.get();
    if (snapshot.exists && snapshot.value is Map) {
      return (snapshot.value as Map).keys.map((e) => e.toString()).toList();
    }
    return [];
  }

  /// 2️⃣ Stream of status integer
  Stream<int> get statusStream {
    return _statusRef.onValue.map((event) {
      final data = event.snapshot.value;
      print('🔥 Received from Firebase: $data');

      if (data is int) return data;
      if (data is double) return data.toInt();
      if (data is String) return int.tryParse(data) ?? 0;

      return 0;
    });
  }

  // Bitwise decoding
  bool isFanOn(int status) => (status & (1 << 0)) != 0;
  bool isUvOn(int status) => (status & (1 << 1)) != 0;
  bool isSocketOn(int status) => (status & (1 << 2)) != 0;
  bool isLedOn(int status) => (status & (1 << 3)) != 0;
  bool isDoorOn(int status) => (status & (1 << 4)) != 0;
  bool isLmOn(int status) => (status & (1 << 6)) != 0;

  /// 3️⃣ Get all issues for a serial
  static Future<List<Map>> getSerialReports(String serial) async {
    final ref = FirebaseDatabase.instance.ref('Laminar/$serial/Issues');
    final snapshot = await ref.get();

    if (snapshot.exists && snapshot.value is Map) {
      final data = snapshot.value as Map;
      return data.entries.map((entry) {
        return {
          'id': entry.key,
          ...(entry.value as Map),
        };
      }).toList();
    }
    return [];
  }
}
