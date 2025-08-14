import 'package:chem_tech_dash_board/features/home/presentation/widgets/latest_report_card.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../../../../service/dashboard_service.dart';
import '../../../all_reports/presentation/view/all_reports_view.dart';
import '../widgets/app_drawer.dart';
import '../widgets/status_card.dart';

class HomeView extends StatefulWidget {
  final String? serial;

  const HomeView({super.key, this.serial});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  DashboardService? _dashboardService;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String? selectedSerial;
  Map<String, dynamic>? latestReport;
  double? fanSpeed;

  @override
  void initState() {
    super.initState();
    if (widget.serial?.isNotEmpty ?? false) {
      _onSerialSelected(widget.serial!);
    }
  }

  Future<void> fetchLatestReport() async {
    if (selectedSerial == null) return;

    final event = await FirebaseDatabase.instance
        .ref('Laminar/$selectedSerial/Issues')
        .orderByChild('timestamp')
        .limitToLast(1)
        .once();

    _updateReportFromSnapshot(event.snapshot.value);
  }

  void _listenToLatestReport() {
    if (selectedSerial == null) return;

    FirebaseDatabase.instance
        .ref('Laminar/$selectedSerial/Issues')
        .orderByChild('timestamp')
        .limitToLast(1)
        .onValue
        .listen((event) => _updateReportFromSnapshot(event.snapshot.value));
  }

  void _listenToFanSpeed(String serial) {
    FirebaseDatabase.instance
        .ref('Laminar/$serial/Fan_Speed')
        .onValue
        .listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          fanSpeed = double.tryParse(event.snapshot.value.toString());
        });
      } else {
        setState(() {
          fanSpeed = null;
        });
      }
    });
  }

  void _updateReportFromSnapshot(dynamic snapshotValue) {
    if (snapshotValue != null) {
      final data = Map<String, dynamic>.from(snapshotValue as Map);
      final lastReport = data.values.first as Map;
      if (mounted) {
        setState(() {
          latestReport = Map<String, dynamic>.from(lastReport);
        });
      }
    } else {
      setState(() => latestReport = null);
    }
  }

  void _onSerialSelected(String serial) {
    setState(() {
      selectedSerial = serial;
      _dashboardService = DashboardService(serial: serial);
      latestReport = null;
    });
    fetchLatestReport();
    _listenToLatestReport();
    _listenToFanSpeed(serial);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          selectedSerial != null
              ? 'Dashboard - $selectedSerial'
              : 'Chem-Tech Dashboard',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black87),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          if (selectedSerial != null)
            IconButton(
              icon: const Icon(Icons.article, color: Colors.black87),
              tooltip: 'View all reports',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AllReportsView(serial: selectedSerial!),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black87),
            onPressed: fetchLatestReport,
          ),
        ],
      ),
      body: selectedSerial == null
          ? const Center(
        child: Text(
          '📋 Please select a serial from the drawer.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : RefreshIndicator(
        onRefresh: fetchLatestReport,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: StreamBuilder<int>(
            stream: _dashboardService!.statusStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final status = snapshot.data!;
              final components = [
                {
                  'label': 'Door Status',
                  'on': _dashboardService!.isDoorOn(status),
                  'icon': Icons.meeting_room
                },
                {
                  'label': 'UV Status',
                  'on': _dashboardService!.isUvOn(status),
                  'icon': Icons.wb_sunny
                },
                {
                  'label': fanSpeed != null
                      ? 'Fan Status (${fanSpeed!.toStringAsFixed(0)} %)'
                      : 'Fan Status',
                  'on': _dashboardService!.isFanOn(status),
                  'icon': Icons.speed
                },
                {
                  'label': 'LED Status',
                  'on': _dashboardService!.isLedOn(status),
                  'icon': Icons.lightbulb
                },
                {
                  'label': 'Socket Status',
                  'on': _dashboardService!.isSocketOn(status),
                  'icon': Icons.power
                },
                {
                  'label': 'LM Status',
                  'on': _dashboardService!.isLmOn(status),
                  'icon': Icons.switch_access_shortcut
                },
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (latestReport != null)
                    LatestReportCard(latestReport: latestReport!),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      itemCount: components.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = components[index];
                        final isOn = item['on'] as bool;
                        return StatusCard(
                          icon: item['icon'] as IconData,
                          item: item['label'] as String,
                          status: isOn ? 'On' : 'Off',
                          color:
                          isOn ? Colors.blue : Colors.grey.shade400,
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
