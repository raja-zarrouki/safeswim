import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';

class Dashboard extends StatefulWidget {
  @override
  _DashboardState createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final DatabaseReference _databaseReference = FirebaseDatabase.instance.ref();
  List<FlSpot> _heartRateSpots = [];
  int _rythmeCardiaque = 0;
  double _temperature = 0.0;
  int _activeStatus = 0;

  String _gpsRawData = '';
  String _utcTime = '';
  String _latitude = '';
  String _longitude = '';
  String _validityStatus = 'Safe zone';

  @override
  void initState() {
    super.initState();
    _fetchInitialValues();
    _setupListeners();
  }

  void _setupListeners() {
    _databaseReference.child('rythmecardiaque').onValue.listen((event) {
      final dynamic rythmeCardiaque = event.snapshot.value;
      setState(() {
        _rythmeCardiaque = rythmeCardiaque ?? 0;
        _addHeartRateSpot(_rythmeCardiaque.toDouble());
      });
    });

    _databaseReference.child('temperature').onValue.listen((event) {
      setState(() {
        _temperature = (event.snapshot.value as num?)?.toDouble() ?? 0.0;
      });
    });

    _databaseReference.child('Active').onValue.listen((event) {
      setState(() {
        _activeStatus = (event.snapshot.value is int)
            ? event.snapshot.value as int
            : int.tryParse(event.snapshot.value.toString()) ?? 0;
      });
    });

    _databaseReference.child('gps').onValue.listen((event) {
      setState(() {
        _gpsRawData = event.snapshot.value?.toString() ?? '';
        _parseGpsData(_gpsRawData);
      });
    });
  }

  void _addHeartRateSpot(double heartRate) {
    final DateTime now = DateTime.now();
    final double timeInMinutes = now.minute + now.second / 60.0;
    setState(() {
      _heartRateSpots.add(FlSpot(timeInMinutes, heartRate));
      if (_heartRateSpots.length > 20) _heartRateSpots.removeAt(0);
    });
  }

  void _parseGpsData(String gpsData) {
    if (gpsData.startsWith("\$GPGGA")) {
      final parts = gpsData.split(',');
      if (parts.length > 6) {
        _utcTime = parts[1];
        double latitudeValue = double.parse(parts[2]);
        String latitudeDirection = parts[3];
        double longitudeValue = double.parse(parts[4]);
        String longitudeDirection = parts[5];

        _latitude = '${(latitudeValue ~/ 100).toInt()}° ${(latitudeValue % 100).toStringAsFixed(3)}\' $latitudeDirection';
        _longitude = '${(longitudeValue ~/ 100).toInt()}° ${(longitudeValue % 100).toStringAsFixed(3)}\' $longitudeDirection';

        _validityStatus = parts[6] == '1' ? 'Actif' : 'Inactif';
      }
    }
  }

  String _formatUtcTime(String rawTime) {
    if (rawTime.length >= 6) {
      final hours = rawTime.substring(0, 2);
      final minutes = rawTime.substring(2, 4);
      final seconds = rawTime.substring(4, 6);
      return '$hours:$minutes:$seconds';
    }
    return 'Invalid Time';
  }

  Future<void> _fetchInitialValues() async {
    final rythmeCardiaqueSnapshot = await _databaseReference.child('rythmecardiaque').get();
    final temperatureSnapshot = await _databaseReference.child('temperature').get();
    final activeStatusSnapshot = await _databaseReference.child('Active').get();
    final gpsSnapshot = await _databaseReference.child('gps').get();

    setState(() {
      _rythmeCardiaque = (rythmeCardiaqueSnapshot.value ?? 0) as int;
      _temperature = ((temperatureSnapshot.value ?? 0.0) as num).toDouble();
      _activeStatus = (activeStatusSnapshot.value is int)
          ? activeStatusSnapshot.value as int
          : int.tryParse(activeStatusSnapshot.value.toString()) ?? 0;
      _gpsRawData = gpsSnapshot.value?.toString() ?? '';
      _parseGpsData(_gpsRawData);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Dashboard'),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade800, Colors.blue.shade100],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    StatusCard(activeStatus: _activeStatus),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: SensorCard(
                            title: 'Rythme Cardiaque',
                            icon: Icons.favorite,
                            color: Colors.red,
                            child: Column(
                              children: [
                                Text(
                                  '$_rythmeCardiaque',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                                const Text(
                                  'BPM',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  height: 100,
                                  child: LineChart(
                                    LineChartData(
                                      gridData: FlGridData(show: false),
                                      titlesData: FlTitlesData(show: false),
                                      borderData: FlBorderData(show: false),
                                      minX: 0,
                                      maxX: 60,
                                      minY: 0,
                                      maxY: 200,
                                      lineBarsData: [
                                        LineChartBarData(
                                          spots: _heartRateSpots,
                                          isCurved: true,
                                          color: Colors.red.withOpacity(0.8),
                                          barWidth: 2,
                                          dotData: FlDotData(show: false),
                                          belowBarData: BarAreaData(
                                            show: true,
                                            color: Colors.red.withOpacity(0.1),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SensorCard(
                            title: 'Température',
                            icon: Icons.thermostat,
                            color: Colors.orange,
                            child: Center(
                              child: Column(
                                children: [
                                  Text(
                                    '${_temperature.toStringAsFixed(1)}',
                                    style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                  const Text(
                                    '°C',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SensorCard(
                      title: 'Localisation GPS',
                      icon: Icons.location_on,
                      color: Colors.blue,
                      child: Column(
                        children: [
                          InfoRow(
                            icon: Icons.access_time,
                            label: 'Heure UTC',
                            value: _formatUtcTime(_utcTime),
                          ),
                          InfoRow(
                            icon: Icons.compass_calibration,
                            label: 'Latitude',
                            value: _latitude,
                          ),
                          InfoRow(
                            icon: Icons.explore,
                            label: 'Longitude',
                            value: _longitude,
                          ),
                          InfoRow(
                            icon: Icons.gps_fixed,
                            label: 'Statut',
                            value: _validityStatus,
                            valueColor: _validityStatus == 'Actif'
                                ? Colors.green
                                : Colors.red,
                          ),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusCard extends StatelessWidget {
  final int activeStatus;

  const StatusCard({Key? key, required this.activeStatus}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: activeStatus == 1
            ? Colors.green.withOpacity(0.9)
            : Colors.red.withOpacity(0.9),
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            activeStatus == 1 ? Icons.check_circle : Icons.cancel,
            color: Colors.white,
            size: 30,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              activeStatus == 1 ? 'Système Actif' : 'Système Inactif',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class SensorCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;

  const SensorCard({
    Key? key,
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          child,
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const InfoRow({
    Key? key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Text(
                  '$label : ',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                Flexible(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: valueColor ?? Colors.black,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}