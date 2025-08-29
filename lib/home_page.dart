// Fixed HomePage - prevents dropdown from resetting when selection changes

import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:soil_sage/API/api_service.dart';
import 'package:soil_sage/Utils/navigation_drawer.dart';
import 'package:soil_sage/API/sensor_model.dart';
import 'package:soil_sage/API/plant_model.dart';
import 'package:soil_sage/widgets/fruit_stage_dropdown.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  String selectedPlant = 'Tomato';
  String selectedStage = 'Seedling';
  SensorReadings? sensorData;
  PlantStageDetails? stageDetails;
  bool isInitialLoading = true; // For initial page load
  bool isStageLoading = false; // For stage details loading only
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    fetchData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  fetchData() async {
    setState(() {
      isInitialLoading = true;
    });

    try {
      // Fetch sensor data
      await fetchSensorData();

      // Fetch stage details for initial selection
      await fetchStageDetails();

      setState(() {
        isInitialLoading = false;
      });

      // Start animations after data is loaded
      _animationController.forward();
    } catch (e) {
      print('Error fetching data: $e');
      setState(() {
        isInitialLoading = false;
      });
    }
  }

  fetchSensorData() async {
    try {
      final readings = await ApiService.getCurrentSensorReadings();
      setState(() {
        sensorData = readings;
      });
    } catch (e) {
      print('Error fetching sensor data: $e');
    }
  }

  fetchStageDetails() async {
    try {
      final details = await ApiService.getPlantStageDetails(
          selectedPlant.toLowerCase(), selectedStage.toLowerCase());
      setState(() {
        stageDetails = details;
      });
    } catch (e) {
      print('Error fetching stage details: $e');
    }
  }

  // Callback for when fruit/stage selection changes
  void onPlantSelectionChanged(String fruit, String stage) async {
    if (fruit != selectedPlant || stage != selectedStage) {
      setState(() {
        selectedPlant = fruit;
        selectedStage = stage;
        isStageLoading = true; // Only show loading for stage details
      });

      await fetchStageDetails();

      setState(() {
        isStageLoading = false;
      });

      // Reset and restart animation for new stage
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.agriculture, color: Colors.green),
            SizedBox(width: 8),
            Text('Soil Sage'),
          ],
        ),
        actions: [
          // Battery indicator
          if (sensorData != null) _buildBatteryIndicator(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchData,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Container(
        color: Colors.green[50],
        child: isInitialLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.green))
            : SingleChildScrollView(
                padding:
                    EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    // Dropdown stays visible even when loading stage details
                    FruitStageDropdown(
                      onSelectionChanged: onPlantSelectionChanged,
                    ),
                    const SizedBox(height: 24),
                    // Show loading indicator for metrics only when loading stage details
                    isStageLoading
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(
                                  color: Colors.green),
                            ),
                          )
                        : _buildMetricsGrid(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Plant Health Dashboard',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.green[700],
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Monitor your plant\'s environmental conditions in real-time',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.green[600],
              ),
        ),
      ],
    );
  }

  Widget _buildBatteryIndicator() {
    if (sensorData == null) return const SizedBox.shrink();

    final batteryLevel = sensorData!.batteryPercent;
    Color batteryColor = batteryLevel > 50
        ? Colors.green
        : batteryLevel > 20
            ? Colors.orange
            : Colors.red;

    IconData batteryIcon = batteryLevel > 75
        ? Icons.battery_full
        : batteryLevel > 50
            ? Icons.battery_5_bar
            : batteryLevel > 25
                ? Icons.battery_3_bar
                : batteryLevel > 10
                    ? Icons.battery_2_bar
                    : Icons.battery_1_bar;

    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: batteryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: batteryColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(batteryIcon, color: batteryColor, size: 18),
          const SizedBox(width: 4),
          Text(
            '${batteryLevel.toInt()}%',
            style: TextStyle(
              color: batteryColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    if (sensorData == null) {
      return const Center(child: Text('No sensor data available'));
    }

    // Get optimal ranges from stage details
    Map<String, dynamic> tempRange = {'min': 20.0, 'max': 30.0};
    Map<String, dynamic> moistureRange = {'min': 50.0, 'max': 70.0};
    int optimalUvIndex = 3;
    int optimalLux = 1500;

    if (stageDetails != null) {
      tempRange = stageDetails!.stage.getTemperatureRange();
      moistureRange = stageDetails!.stage.getMoistureRange();
      optimalUvIndex = stageDetails!.stage.uvIndex;
      optimalLux = stageDetails!.stage.sunlightIndex * 500;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 800 ? 3 : 2;
        double childAspectRatio = constraints.maxWidth > 800 ? 0.8 : 0.75;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: childAspectRatio,
          children: [
            _buildMetricCard(
              title: "Humidity",
              subtitle: "Plant Monitor",
              value: "${sensorData!.humidity.toStringAsFixed(1)}%",
              requirement:
                  "${moistureRange['min'].toInt()}-${moistureRange['max'].toInt()}%",
              status: _getStatus(sensorData!.humidity, moistureRange['min'],
                  moistureRange['max']),
              statusColor: _getStatusColor(sensorData!.humidity,
                  moistureRange['min'], moistureRange['max']),
              icon: Icons.water_drop,
              min: 0,
              max: 100,
              currentValue: sensorData!.humidity,
              recommendation: _getRecommendation(
                  "humidity",
                  sensorData!.humidity,
                  moistureRange['min'],
                  moistureRange['max']),
            ),
            _buildMetricCard(
              title: "Temperature",
              subtitle: "Plant Monitor",
              value: "${sensorData!.temperature.toStringAsFixed(1)}°C",
              requirement:
                  "${tempRange['min'].toInt()}-${tempRange['max'].toInt()}°C",
              status: _getStatus(
                  sensorData!.temperature, tempRange['min'], tempRange['max']),
              statusColor: _getStatusColor(
                  sensorData!.temperature, tempRange['min'], tempRange['max']),
              icon: Icons.thermostat,
              min: 0,
              max: 50,
              currentValue: sensorData!.temperature,
              recommendation: _getRecommendation("temperature",
                  sensorData!.temperature, tempRange['min'], tempRange['max']),
            ),
            _buildMetricCard(
              title: "Moisture",
              subtitle: "Soil Monitor",
              value: "${sensorData!.moisturePercent.toStringAsFixed(1)}%",
              requirement:
                  "${moistureRange['min'].toInt()}-${moistureRange['max'].toInt()}%",
              status: _getStatus(sensorData!.moisturePercent,
                  moistureRange['min'], moistureRange['max']),
              statusColor: _getStatusColor(sensorData!.moisturePercent,
                  moistureRange['min'], moistureRange['max']),
              icon: Icons.water,
              min: 0,
              max: 100,
              currentValue: sensorData!.moisturePercent,
              recommendation: _getRecommendation(
                  "moisture",
                  sensorData!.moisturePercent,
                  moistureRange['min'],
                  moistureRange['max']),
            ),
            _buildMetricCard(
              title: "Light",
              subtitle: "Light Monitor",
              value: "${sensorData!.lux.toStringAsFixed(0)} lux",
              requirement: "${optimalLux - 500}-${optimalLux + 500} lux",
              status: _getStatus(
                  sensorData!.lux, optimalLux - 500, optimalLux + 500),
              statusColor: _getStatusColor(
                  sensorData!.lux, optimalLux - 500, optimalLux + 500),
              icon: Icons.wb_sunny,
              min: 0,
              max: 3000,
              currentValue: sensorData!.lux,
              recommendation: _getRecommendation(
                  "light", sensorData!.lux, optimalLux - 500, optimalLux + 500),
            ),
            _buildMetricCard(
              title: "UV Index",
              subtitle: "UV Monitor",
              value: "${sensorData!.uvIndex.toStringAsFixed(1)}",
              requirement: "${optimalUvIndex - 1}-${optimalUvIndex + 1}",
              status: _getStatus(
                  sensorData!.uvIndex, optimalUvIndex - 1, optimalUvIndex + 1),
              statusColor: _getStatusColor(
                  sensorData!.uvIndex, optimalUvIndex - 1, optimalUvIndex + 1),
              icon: Icons.wb_twighlight,
              min: 0,
              max: 10,
              currentValue: sensorData!.uvIndex,
              recommendation: _getRecommendation("uv", sensorData!.uvIndex,
                  optimalUvIndex - 1, optimalUvIndex + 1),
            ),
          ],
        );
      },
    );
  }

  String _getStatus(double value, double min, double max) {
    if (value < min) {
      return "Low";
    } else if (value > max) {
      return "High";
    } else {
      return "Optimal";
    }
  }

  Color _getStatusColor(double value, double min, double max) {
    if (value < min) {
      return Colors.orange;
    } else if (value > max) {
      return Colors.red;
    } else {
      return Colors.green;
    }
  }

  String _getRecommendation(
      String metric, double value, double min, double max) {
    if (value < min) {
      switch (metric) {
        case "humidity":
          return "Increase humidity by misting the plant or using a humidifier.";
        case "temperature":
          return "Increase temperature by moving the plant to a warmer location.";
        case "moisture":
          return "Water the plant. The soil is too dry for optimal growth.";
        case "light":
          return "Increase light exposure by moving the plant to a brighter location.";
        case "uv":
          return "Increase UV exposure by moving the plant to a sunnier location.";
        default:
          return "Value is below optimal range.";
      }
    } else if (value > max) {
      switch (metric) {
        case "humidity":
          return "Decrease humidity by improving air circulation or using a dehumidifier.";
        case "temperature":
          return "Decrease temperature by moving the plant to a cooler location or providing shade.";
        case "moisture":
          return "Reduce watering. The soil is too wet for optimal growth.";
        case "light":
          return "Reduce light exposure by moving the plant to a location with partial shade.";
        case "uv":
          return "Reduce UV exposure by providing shade or moving the plant indoors.";
        default:
          return "Value is above optimal range.";
      }
    } else {
      return "Conditions are optimal for $selectedPlant in $selectedStage stage.";
    }
  }

  Color _getNeedleColor(double value, double min, double max) {
    double range = max - min;
    if (value < min + 0.2 * range) {
      return Colors.green;
    } else if (value < min + 0.4 * range) {
      return Colors.lightGreen;
    } else if (value < min + 0.6 * range) {
      return Colors.yellow;
    } else if (value < min + 0.8 * range) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  Widget _buildMetricCard({
    required String title,
    required String subtitle,
    required String value,
    required String requirement,
    required String status,
    required Color statusColor,
    required IconData icon,
    required double min,
    required double max,
    required double currentValue,
    required String recommendation,
  }) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        double animatedValue =
            min + (currentValue - min) * _animationController.value;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.green.withOpacity(0.5)),
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                              color: Colors.black, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                flex: 3,
                child: Center(
                  child: SfRadialGauge(
                    axes: <RadialAxis>[
                      RadialAxis(
                        minimum: min,
                        maximum: max,
                        showLabels: true,
                        showTicks: true,
                        axisLineStyle: const AxisLineStyle(
                          thickness: 0.15,
                          thicknessUnit: GaugeSizeUnit.factor,
                          gradient: SweepGradient(
                            colors: [Colors.green, Colors.orange, Colors.red],
                            stops: [0.3, 0.7, 1],
                          ),
                        ),
                        pointers: <GaugePointer>[
                          NeedlePointer(
                            value: animatedValue,
                            needleColor:
                                _getNeedleColor(currentValue, min, max),
                            knobStyle: KnobStyle(
                                color: _getNeedleColor(currentValue, min, max)),
                            needleLength: 0.8,
                            needleStartWidth: 1,
                            needleEndWidth: 3,
                          ),
                        ],
                        annotations: <GaugeAnnotation>[
                          GaugeAnnotation(
                            widget: Text(
                              value,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _getNeedleColor(currentValue, min, max),
                              ),
                            ),
                            angle: 90,
                            positionFactor: 0.8,
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Colors.green.shade400.withOpacity(0.5))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Required for $title",
                      style:
                          const TextStyle(fontSize: 11, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      requirement,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                            status == "Optimal"
                                ? Icons.check_circle
                                : Icons.warning,
                            color: statusColor,
                            size: 14),
                        const SizedBox(width: 4),
                        Text(
                          status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.tips_and_updates,
                            color: Colors.green[700], size: 14),
                        const SizedBox(width: 4),
                        Text(
                          "Recommendation",
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recommendation,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.green[900],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
