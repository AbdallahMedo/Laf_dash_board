import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LatestReportCard extends StatelessWidget {
  final Map<String, dynamic> latestReport;
  const LatestReportCard({super.key, required this.latestReport});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.orange.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🚨 Latest Report',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepOrange,
              ),
            ),
            const SizedBox(height: 8),
            Text('👤 Name: ${latestReport['name'] ?? 'N/A'}'),
            Text('📞 Phone: ${latestReport['phone'] ?? 'N/A'}'),
            Text('📝 Issue: ${latestReport['description'] ?? 'N/A'}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      final reportText = '''
Name: ${latestReport['name'] ?? 'N/A'}
Phone: ${latestReport['phone'] ?? 'N/A'}
Issue: ${latestReport['description'] ?? 'N/A'}
''';
                      Clipboard.setData(ClipboardData(text: reportText));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Last report copied!')),
                      );
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text("Copy Report"),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      final phone = latestReport['phone'] ?? '';
                      Clipboard.setData(ClipboardData(text: phone));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Phone number copied!')),
                      );
                    },
                    icon: const Icon(Icons.phone),
                    label: const Text("Copy Phone"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
