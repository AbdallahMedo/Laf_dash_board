import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

class AllReportsView extends StatelessWidget {
  final String serial;
  const AllReportsView({Key? key, required this.serial}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (serial.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('No serial provided. Cannot show reports.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('All Reports - $serial'),
        backgroundColor: Colors.deepOrange,
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance
            .ref('Laminar/$serial/Issues')
            .onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('No reports found.'));
          }

          final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          final reports = data.entries.map((entry) {
            final value = Map<String, dynamic>.from(entry.value);
            return {
              'id': entry.key,
              'name': value['name'] ?? 'N/A',
              'phone': value['phone'] ?? 'N/A',
              'description': value['description'] ?? 'N/A',
              'timestamp': value['timestamp'] ?? '',
            };
          }).toList();

          // Sort by latest first
          reports.sort((a, b) {
            final at = DateTime.tryParse(a['timestamp'] ?? '') ?? DateTime(1970);
            final bt = DateTime.tryParse(b['timestamp'] ?? '') ?? DateTime(1970);
            return bt.compareTo(at);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final report = reports[index];
              final timeStr = report['timestamp'] != ''
                  ? DateFormat('yyyy-MM-dd HH:mm').format(
                  DateTime.tryParse(report['timestamp']) ?? DateTime.now())
                  : 'Unknown time';
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(report['description']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('👤 ${report['name']}'),
                      Text('📞 ${report['phone']}'),
                      Text('🕒 $timeStr'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
