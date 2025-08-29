import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

// Models for Report Data
class ReportData {
  final String date;
  final double temperature;
  final double humidity;
  final double soilMoisture;
  final double ph;
  final double nitrogen;
  final double phosphorus;
  final double potassium;

  ReportData({
    required this.date,
    required this.temperature,
    required this.humidity,
    required this.soilMoisture,
    required this.ph,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
  });

  factory ReportData.fromJson(Map<String, dynamic> json) {
    return ReportData(
      date: json['date']?.toString() ??
          json['timestamp']?.toString() ??
          json['createdAt']?.toString() ??
          DateTime.now().toIso8601String(),
      temperature: _parseDouble(json['temperature'] ?? json['temp']),
      humidity: _parseDouble(json['humidity']),
      soilMoisture: _parseDouble(
          json['soilMoisture'] ?? json['soil_moisture'] ?? json['moisture']),
      ph: _parseDouble(json['ph'] ?? json['pH']),
      nitrogen: _parseDouble(json['nitrogen'] ?? json['N']),
      phosphorus: _parseDouble(json['phosphorus'] ?? json['P']),
      potassium: _parseDouble(json['potassium'] ?? json['K']),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        return 0.0;
      }
    }
    return 0.0;
  }
}

class ReportsService {
  static const String baseUrl = "http://localhost:3000/api/";

  static Future<List<ReportData>> getReportData(
      String startDate, String endDate) async {
    try {
      final url = Uri.parse(
          "${baseUrl}reports/data?startDate=$startDate&endDate=$endDate");
      print('Calling API: $url');

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 404) {
        // API endpoint not found - return empty list
        print('API endpoint not found - returning empty list');
        return [];
      } else if (response.statusCode == 500) {
        // Server error - check if it's a database issue
        throw Exception(
            'Server Error (500): The API server encountered an internal error. Please check if the backend server is running and database is connected.');
      } else if (response.statusCode != 200) {
        throw Exception('API Error (${response.statusCode}): ${response.body}');
      }

      if (response.body.isEmpty) {
        return [];
      }

      final jsonData = jsonDecode(response.body);
      List<ReportData> reportData = [];

      try {
        // Handle different possible response structures
        dynamic data;
        if (jsonData is Map<String, dynamic>) {
          if (jsonData.containsKey('data')) {
            data = jsonData['data'];
          } else if (jsonData.containsKey('results')) {
            data = jsonData['results'];
          } else if (jsonData.containsKey('reports')) {
            data = jsonData['reports'];
          } else {
            // If the response itself is the data array
            data = jsonData;
          }
        } else if (jsonData is List) {
          data = jsonData;
        }

        if (data != null && data is List) {
          for (var item in data) {
            if (item is Map<String, dynamic>) {
              reportData.add(ReportData.fromJson(item));
            }
          }
        }
      } catch (e) {
        print('Error parsing report data: $e');
        throw Exception('Failed to parse report data: $e');
      }

      return reportData;
    } catch (e) {
      print('Exception in getReportData: $e');
      rethrow;
    }
  }

  static Future<List<ReportData>> getLast24HoursData() async {
    try {
      final url = Uri.parse("${baseUrl}reports/last24hours");
      print('Calling API: $url');

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 404) {
        // API endpoint not found - return empty list
        print('API endpoint not found - returning empty list');
        return [];
      } else if (response.statusCode == 500) {
        // Server error
        throw Exception(
            'Server Error (500): The API server encountered an internal error. Please check if the backend server is running and database is connected.');
      } else if (response.statusCode != 200) {
        throw Exception('API Error (${response.statusCode}): ${response.body}');
      }

      if (response.body.isEmpty) {
        return [];
      }

      final jsonData = jsonDecode(response.body);
      List<ReportData> reportData = [];

      try {
        // Handle different possible response structures
        dynamic data;
        if (jsonData is Map<String, dynamic>) {
          if (jsonData.containsKey('data')) {
            data = jsonData['data'];
          } else if (jsonData.containsKey('results')) {
            data = jsonData['results'];
          } else if (jsonData.containsKey('sensorData')) {
            data = jsonData['sensorData'];
          } else if (jsonData.containsKey('readings')) {
            data = jsonData['readings'];
          } else if (jsonData.containsKey('last24hours')) {
            data = jsonData['last24hours'];
          } else {
            // If the response itself is the data array
            data = jsonData;
          }
        } else if (jsonData is List) {
          data = jsonData;
        }

        if (data != null && data is List) {
          for (var item in data) {
            if (item is Map<String, dynamic>) {
              reportData.add(ReportData.fromJson(item));
            }
          }
        }
      } catch (e) {
        print('Error parsing last 24 hours data: $e');
        throw Exception('Failed to parse last 24 hours data: $e');
      }

      return reportData;
    } catch (e) {
      print('Exception in getLast24HoursData: $e');
      rethrow;
    }
  }

  static Future<String> generatePDFReport(
      String startDate, String endDate, String reportType) async {
    final url = Uri.parse("${baseUrl}reports/generate");
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'startDate': startDate,
        'endDate': endDate,
        'reportType': reportType,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to generate PDF report: ${response.statusCode}');
    }

    final jsonData = jsonDecode(response.body);
    return jsonData['filename'] ?? '';
  }

  static Future<void> downloadReport(String filename) async {
    final url = Uri.parse("${baseUrl}reports/download/$filename");
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to download report: ${response.statusCode}');
    }

    // Handle file download - this would typically save to device storage
    print('Report downloaded: $filename');
  }
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  List<ReportData> _reportData = [];
  bool _isLoading = false;
  bool _isGeneratingPDF = false;
  String _selectedReportType = 'daily';
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadLast24HoursData();
  }

  void _loadMockData() {
    // Generate mock data for demonstration
    List<ReportData> mockData = [];
    final now = DateTime.now();

    for (int i = 0; i < 10; i++) {
      final date = now.subtract(Duration(hours: i * 2));
      mockData.add(ReportData(
        date: DateFormat('yyyy-MM-dd HH:mm').format(date),
        temperature: 25.0 + (i % 5),
        humidity: 60.0 + (i % 10),
        soilMoisture: 45.0 + (i % 15),
        ph: 6.5 + (i * 0.1),
        nitrogen: 120.0 + (i % 20),
        phosphorus: 80.0 + (i % 15),
        potassium: 200.0 + (i % 25),
      ));
    }

    setState(() {
      _reportData = mockData;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Loaded mock data for demonstration'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Future<void> _loadLast24HoursData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await ReportsService.getLast24HoursData();
      setState(() {
        _reportData = data;
      });
    } catch (e) {
      _showErrorDialog('Failed to load last 24 hours data', e.toString(),
          showMockDataOption: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadReportData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final startDateStr = DateFormat('yyyy-MM-dd').format(_startDate);
      final endDateStr = DateFormat('yyyy-MM-dd').format(_endDate);
      final data = await ReportsService.getReportData(startDateStr, endDateStr);
      setState(() {
        _reportData = data;
      });
    } catch (e) {
      _showErrorDialog('Failed to load report data', e.toString(),
          showMockDataOption: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _generateAndDownloadPDF() async {
    setState(() {
      _isGeneratingPDF = true;
    });

    try {
      final startDateStr = DateFormat('yyyy-MM-dd').format(_startDate);
      final endDateStr = DateFormat('yyyy-MM-dd').format(_endDate);

      final filename = await ReportsService.generatePDFReport(
        startDateStr,
        endDateStr,
        _selectedReportType,
      );

      await ReportsService.downloadReport(filename);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Report downloaded successfully: $filename'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error generating PDF: $e');
      if (e.toString().contains('500')) {
        _showErrorDialog(
          'PDF Generation Failed',
          'The server encountered an error while generating the PDF report. This might be due to:\n\n• Backend server issues\n• Missing report generation dependencies\n• Database connectivity problems\n\nPlease check the server logs for more details.',
        );
      } else {
        _showErrorDialog('PDF Generation Failed', e.toString());
      }
    } finally {
      setState(() {
        _isGeneratingPDF = false;
      });
    }
  }

  void _showErrorDialog(String title, String message,
      {bool showMockDataOption = false}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              const SizedBox(height: 16),
              const Text(
                'Possible solutions:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('• Check if the backend server is running'),
              const Text('• Verify the API endpoint URL'),
              const Text('• Ensure database connection is working'),
              const Text('• Check network connectivity'),
              if (showMockDataOption) ...[
                const SizedBox(height: 16),
                const Text(
                  'For demonstration purposes, you can load mock data:',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              ],
            ],
          ),
          actions: [
            if (showMockDataOption)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _loadMockData();
                },
                child: const Text('Load Mock Data'),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Report Configuration Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Report Configuration',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Start Date'),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () => _selectDate(context, true),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(DateFormat('yyyy-MM-dd')
                                          .format(_startDate)),
                                      const Icon(Icons.calendar_today),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('End Date'),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () => _selectDate(context, false),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(DateFormat('yyyy-MM-dd')
                                          .format(_endDate)),
                                      const Icon(Icons.calendar_today),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Report Type'),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedReportType,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'daily',
                              child: Text('Daily (Aggregated)'),
                            ),
                            DropdownMenuItem(
                              value: 'detailed',
                              child: Text('Detailed (Raw Data)'),
                            ),
                          ],
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _selectedReportType = newValue;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _isLoading ? null : _loadReportData,
                          icon: const Icon(Icons.search),
                          label: const Text('Load Data'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: _isLoading ? null : _loadLast24HoursData,
                          icon: const Icon(Icons.access_time),
                          label: const Text('Last 24 Hours'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed:
                              _isGeneratingPDF ? null : _generateAndDownloadPDF,
                          icon: _isGeneratingPDF
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download),
                          label: Text(_isGeneratingPDF
                              ? 'Generating...'
                              : 'Download PDF'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Data Table Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sensor Data Report',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_reportData.isNotEmpty)
                          Text(
                            'Total Records: ${_reportData.length}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.green),
                          ),
                        ),
                      )
                    else if (_reportData.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.insert_chart_outlined,
                                size: 64,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No data available',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Select a date range and click "Load Data"',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(
                              label: Text(
                                'Date',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Temperature (°C)',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Humidity (%)',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Soil Moisture (%)',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'pH',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Nitrogen (ppm)',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Phosphorus (ppm)',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Potassium (ppm)',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                          rows: _reportData.map((data) {
                            return DataRow(
                              cells: [
                                DataCell(Text(data.date)),
                                DataCell(
                                    Text(data.temperature.toStringAsFixed(1))),
                                DataCell(
                                    Text(data.humidity.toStringAsFixed(1))),
                                DataCell(
                                    Text(data.soilMoisture.toStringAsFixed(1))),
                                DataCell(Text(data.ph.toStringAsFixed(2))),
                                DataCell(
                                    Text(data.nitrogen.toStringAsFixed(1))),
                                DataCell(
                                    Text(data.phosphorus.toStringAsFixed(1))),
                                DataCell(
                                    Text(data.potassium.toStringAsFixed(1))),
                              ],
                            );
                          }).toList(),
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
}
