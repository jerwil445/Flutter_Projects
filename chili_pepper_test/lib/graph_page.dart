import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;

class GraphPage extends StatefulWidget {
  @override
  _GraphPageState createState() => _GraphPageState();
}

class _GraphPageState extends State<GraphPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref("predictions");
  List<Map<String, dynamic>> _predictions = [];
  bool _isLoading = true;
  Map<String, int> _classFrequency = {};
  List<String> _labels = [];

  @override
  void initState() {
    super.initState();
    _loadLabels();
    _fetchData();
  }

  Future<void> _loadLabels() async {
    try {
      // Load labels from assets
      String labelsData = await DefaultAssetBundle.of(
        context,
      ).loadString("assets/tflite/labels.txt");
      List<String> labelsList = labelsData.split('\n')
        ..removeWhere((label) => label.isEmpty);

      // Extract just the class names (without numbers)
      _labels = labelsList.map((label) {
        // Split by space and take everything after the first space
        List<String> parts = label.split(' ');
        if (parts.length > 1) {
          return parts.sublist(1).join(' ');
        }
        return label;
      }).toList();
    } catch (e) {
      print("Error loading labels: $e");
      // Fallback labels
      _labels = [
        'Jalapeño',
        'Habanero',
        'Cayenne',
        'Serrano',
        'Ghost Pepper',
        'Carolina Reaper',
        'Thai Chili',
        'Poblano',
        'Anaheim',
        'Bird\'s Eye Chili',
      ];
    }
  }

  Future<void> _fetchData() async {
    try {
      final snapshot = await _dbRef.orderByChild('timestamp').once();
      final data = snapshot.snapshot.value;

      if (data != null && data is Map) {
        List<Map<String, dynamic>> predictionsList = [];
        data.forEach((key, value) {
          if (value is Map) {
            predictionsList.add({
              'id': value['id'] ?? '',
              'className': value['className'] ?? 'Unknown',
              'accuracy': value['accuracy'] ?? '0.0000',
              'timestamp': value['timestamp'] ?? 0,
            });
          }
        });

        // Sort by timestamp in descending order (newest first)
        predictionsList.sort(
          (a, b) => b['timestamp'].compareTo(a['timestamp']),
        );

        setState(() {
          _predictions = predictionsList;
          _calculateClassFrequency();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (error) {
      print('Error fetching data: $error');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error fetching data: $error')));
    }
  }

  void _calculateClassFrequency() {
    Map<String, int> frequency = {};

    // Initialize all classes with zero count
    for (var label in _labels) {
      frequency[label] = 0;
    }

    // Count occurrences of each class
    for (var prediction in _predictions) {
      String className = prediction['className'];
      // Handle both numeric prefixes and plain names
      if (className.contains(' ')) {
        // If it has a space, it likely has the numeric prefix
        List<String> parts = className.split(' ');
        if (parts.length > 1) {
          className = parts.sublist(1).join(' ');
        }
      }
      frequency[className] = (frequency[className] ?? 0) + 1;
    }

    // Remove any classes with zero counts to avoid duplicate labels
    frequency.removeWhere((key, value) => value == 0);

    setState(() {
      _classFrequency = frequency;
    });
  }

  List<FlSpot> _generateSpots() {
    List<FlSpot> spots = [];
    int index = 0;
    List<String> addedLabels = [];

    _classFrequency.forEach((className, count) {
      // Only add unique labels
      if (!addedLabels.contains(className)) {
        spots.add(FlSpot(index.toDouble(), count.toDouble()));
        addedLabels.add(className);
        index++;
      }
    });

    return spots;
  }

  List<String> _getXAxisLabels() {
    List<String> labels = [];
    _classFrequency.forEach((className, count) {
      // Only add unique labels
      if (!labels.contains(className)) {
        labels.add(className);
      }
    });
    return labels;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Prediction Frequency Graph'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [IconButton(icon: Icon(Icons.refresh), onPressed: _fetchData)],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _predictions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No prediction data available',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _fetchData,
                    child: Text('Refresh Data'),
                  ),
                ],
              ),
            )
          : _buildChart(),
    );
  }

  Widget _buildChart() {
    if (_classFrequency.isEmpty) {
      return Center(
        child: Text(
          'No data to display',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Prediction Frequency by Class',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Shows how often each chili pepper class was predicted',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            SizedBox(height: 16),
            // Increased height for the chart
            Container(
              height:
                  350, // Adjust this value to make the chart taller or shorter
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 70,
                        getTitlesWidget: (value, meta) {
                          int index = value.toInt();
                          if (index >= 0 && index < _classFrequency.length) {
                            String className = _classFrequency.keys.elementAt(
                              index,
                            );
                            // Truncate long names for display
                            String displayName = className.length > 8
                                ? className.substring(0, 8) + '..'
                                : className;
                            return Transform.rotate(
                              angle: -math.pi / 4, // Slant the text
                              child: Text(
                                displayName,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            );
                          }
                          return Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(fontSize: 12),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  minX: 0,
                  maxX: _classFrequency.length > 1
                      ? (_classFrequency.length - 1).toDouble()
                      : _classFrequency.length > 0
                      ? 1
                      : 0,
                  minY: 0,
                  maxY:
                      (_classFrequency.values.fold<double>(
                            0,
                            (max, value) =>
                                value > max ? value.toDouble() : max,
                          ) *
                          1.2) +
                      1,
                  lineBarsData: [
                    LineChartBarData(
                      spots: _generateSpots(),
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            _buildLegend(),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Class Frequencies:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 8),
          // Organize class names on the left and frequencies on the right
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _classFrequency.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Class name on the left
                    Text(
                      entry.key,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    // Frequency on the right
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        entry.value.toString(),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
