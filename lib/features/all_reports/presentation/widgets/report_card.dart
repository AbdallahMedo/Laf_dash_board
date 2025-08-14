import 'package:flutter/material.dart';

class ReportCard extends StatelessWidget {

  final String name;
  final String phone;
  final String dsc;
  const ReportCard({super.key, required this.name, required this.phone, required this.dsc});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border.all(color: Colors.deepOrange.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🚨 Latest Report',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.deepOrange,
              ),
            ),
            const SizedBox(height: 8),
            Text('👤 Name: $name'),
            Text('📞 Phone: $phone'),
            Text('📝 Issue: $dsc'),
          ],
        ),
      ),
    );
  }
}
