import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../../all_reports/presentation/view/all_reports_view.dart';
import '../../../home/presentation/view/home_view.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final DatabaseReference _laminarRef =
  FirebaseDatabase.instance.ref('Laminar');

  List<String> serials = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSerials();
  }

  Future<void> _fetchSerials() async {
    try {
      final snapshot = await _laminarRef.get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        setState(() {
          serials = data.keys.map((e) => e.toString()).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          serials = [];
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching serials: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DrawerHeader(
              child: Center(
                child: Text(
                  'Chem-Tech Menu',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange),
                ),
              ),
            ),

            // Loading indicator
            if (isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(color: Colors.deepOrange),
                ),
              ),

            // No serials
            if (!isLoading && serials.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("No serials found"),
              ),

            // List of serials
            if (!isLoading && serials.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: serials.length,
                  itemBuilder: (context, index) {
                    final serial = serials[index];
                    return ExpansionTile(
                      leading:
                      const Icon(Icons.devices, color: Colors.deepOrange),
                      title: Text(serial),
                      children: [
                        ListTile(
                          leading: const Icon(Icons.home,
                              color: Colors.blueAccent),
                          title: const Text("Open Dashboard"),
                          onTap: () {
                            Navigator.pop(context); // Close drawer
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => HomeView(serial: serial),
                              ),
                            );
                          },
                        ),
                        ListTile(
                          leading:
                          const Icon(Icons.report, color: Colors.orange),
                          title: const Text("View Reports"),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AllReportsView(serial: serial),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
