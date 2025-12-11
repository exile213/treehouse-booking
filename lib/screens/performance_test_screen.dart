import 'package:flutter/material.dart';
import '../services/realtime_db_service.dart';
import '../services/firestore_service.dart';
import '../utils/app_colors.dart';
import 'dart:async';

class PerformanceTestScreen extends StatefulWidget {
  const PerformanceTestScreen({super.key});

  @override
  State<PerformanceTestScreen> createState() => _PerformanceTestScreenState();
}

class _PerformanceTestScreenState extends State<PerformanceTestScreen> {
  final RealtimeDatabaseService _realtimeDb = RealtimeDatabaseService();
  final FirestoreService _firestoreService = FirestoreService();

  String _realtimeDbStatus = 'Not tested';
  String _firestoreStatus = 'Not tested';
  String _realtimeDbTime = '-';
  String _firestoreTime = '-';
  int _realtimeDbCount = 0;
  int _firestoreCount = 0;
  bool _isTesting = false;

  Future<void> _testRealtimeDatabase() async {
    setState(() {
      _isTesting = true;
      _realtimeDbStatus = 'Testing...';
    });

    try {
      final stopwatch = Stopwatch()..start();
      final treehouses = await _realtimeDb.getAllTreehouses();
      stopwatch.stop();

      setState(() {
        _realtimeDbTime = '${stopwatch.elapsedMilliseconds}ms';
        _realtimeDbCount = treehouses.length;
        _realtimeDbStatus = 'Success';
      });
    } catch (e) {
      setState(() {
        _realtimeDbStatus = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  Future<void> _testFirestore() async {
    setState(() {
      _isTesting = true;
      _firestoreStatus = 'Testing...';
    });

    try {
      final stopwatch = Stopwatch()..start();
      final treehouses = await _firestoreService.getAllTreehouses();
      stopwatch.stop();

      setState(() {
        _firestoreTime = '${stopwatch.elapsedMilliseconds}ms';
        _firestoreCount = treehouses.length;
        _firestoreStatus = 'Success';
      });
    } catch (e) {
      setState(() {
        _firestoreStatus = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  Future<void> _testBoth() async {
    await Future.wait([
      _testRealtimeDatabase(),
      _testFirestore(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Performance Test'),
        backgroundColor: AppColors.lightPurple,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Database Performance Comparison',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Test the read performance of both databases. '
                      'For accurate results, ensure both databases have similar data.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isTesting ? null : _testBoth,
              icon: const Icon(Icons.speed),
              label: const Text('Test Both Databases'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Card(
                    color: AppColors.lightPurple.withOpacity(0.3),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.flash_on, color: AppColors.purpleAccent),
                              const SizedBox(width: 8),
                              Text(
                                'Realtime Database',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildTestResult(
                            'Status',
                            _realtimeDbStatus,
                            _realtimeDbStatus == 'Success'
                                ? Colors.green
                                : _realtimeDbStatus == 'Testing...'
                                    ? Colors.blue
                                    : Colors.grey,
                          ),
                          const SizedBox(height: 8),
                          _buildTestResult('Query Time', _realtimeDbTime),
                          const SizedBox(height: 8),
                          _buildTestResult('Items Retrieved', '$_realtimeDbCount'),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _isTesting ? null : _testRealtimeDatabase,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Test Realtime DB'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    color: AppColors.lightPurple.withOpacity(0.3),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.cloud, color: AppColors.purpleAccent),
                              const SizedBox(width: 8),
                              Text(
                                'Firestore',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildTestResult(
                            'Status',
                            _firestoreStatus,
                            _firestoreStatus == 'Success'
                                ? Colors.green
                                : _firestoreStatus == 'Testing...'
                                    ? Colors.blue
                                    : Colors.grey,
                          ),
                          const SizedBox(height: 8),
                          _buildTestResult('Query Time', _firestoreTime),
                          const SizedBox(height: 8),
                          _buildTestResult('Items Retrieved', '$_firestoreCount'),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _isTesting ? null : _testFirestore,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Test Firestore'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Use Cases & Recommendations',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    _buildUseCase(
                      'Realtime Database',
                      'Best for:',
                      [
                        'Real-time chat and messaging',
                        'Collaborative features',
                        'Frequent small updates',
                        'Simple data structure',
                        'Lower latency requirements',
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildUseCase(
                      'Firestore',
                      'Best for:',
                      [
                        'Complex queries and filtering',
                        'Scalable applications',
                        'Offline support',
                        'Structured data with relationships',
                        'Advanced security rules',
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.lightPurple.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Note: Performance results may vary based on network conditions, '
                        'data size, and Firebase configuration. '
                        'Run tests multiple times for accurate comparison.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestResult(String label, String value, [Color? color]) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$label:',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }

  Widget _buildUseCase(String title, String subtitle, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        ...points.map((point) => Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(fontSize: 16)),
                  Expanded(child: Text(point)),
                ],
              ),
            )),
      ],
    );
  }
}




