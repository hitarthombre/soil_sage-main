import 'dart:convert';

class SensorReadings {
  final String timestamp;
  final double batteryPercent;
  final double batteryVoltage;
  final double humidity;
  final double irradiance;
  final double lux;
  final double moisturePercent;
  final double moistureRaw;
  final double temperature;
  final double uvIndex;
  final double uvIntensity;
  final double uvRaw;
  final double uvVoltage;

  SensorReadings({
    required this.timestamp,
    required this.batteryPercent,
    required this.batteryVoltage,
    required this.humidity,
    required this.irradiance,
    required this.lux,
    required this.moisturePercent,
    required this.moistureRaw,
    required this.temperature,
    required this.uvIndex,
    required this.uvIntensity,
    required this.uvRaw,
    required this.uvVoltage,
  });

  factory SensorReadings.fromJson(Map<String, dynamic> json) {
    final readings = json['data']['readings'];
    return SensorReadings(
      timestamp: json['data']['timestamp'],
      batteryPercent: readings['battery_percent'].toDouble(),
      batteryVoltage: readings['battery_voltage'].toDouble(),
      humidity: readings['humidity'].toDouble(),
      irradiance: readings['irradiance'].toDouble(),
      lux: readings['lux'].toDouble(),
      moisturePercent: readings['moisture_percent'].toDouble(),
      moistureRaw: readings['moisture_raw'].toDouble(),
      temperature: readings['temperature'].toDouble(),
      uvIndex: readings['uv_index'].toDouble(),
      uvIntensity: readings['uv_intensity'].toDouble(),
      uvRaw: readings['uv_raw'].toDouble(),
      uvVoltage: readings['uv_voltage'].toDouble(),
    );
  }
}
