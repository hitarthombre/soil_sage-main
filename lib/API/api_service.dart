import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:soil_sage/API/sensor_model.dart';
import 'package:soil_sage/API/plant_model.dart';

class ApiService {
  static const String baseUrl = "http://localhost:3000/api/";

  static Future<http.Response> callPostApi(
      Object param, String endPoint) async {
    print("param = $param");
    print(endPoint);
    final url = Uri.parse("$baseUrl$endPoint");
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(param),
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to call API: ${response.statusCode} - ${response.body}');
    } else if (response.body.isEmpty) {
      throw Exception('Empty response from API');
    } else {
      print("Response: ${response.body}");
    }
    return response;
  }

  static Future<http.Response> callGetApi(String endPoint) async {
    print(endPoint);
    final url = Uri.parse("$baseUrl$endPoint");
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to call API: ${response.statusCode} - ${response.body}');
    } else if (response.body.isEmpty) {
      throw Exception('Empty response from API');
    } else {
      print("Response: ${response.body}");
    }
    return response;
  }

  static Future<SensorReadings> getCurrentSensorReadings() async {
    final response = await callGetApi('sensors/current-readings');
    final jsonData = jsonDecode(response.body);
    return SensorReadings.fromJson(jsonData);
  }

  static Future<PlantList> getPlantList() async {
    final response = await callGetApi('fruits');
    final jsonData = jsonDecode(response.body);
    return PlantList.fromJson(jsonData);
  }

  static Future<PlantStages> getPlantStages(String plant) async {
    final response = await callGetApi('fruits/$plant/stages');
    final jsonData = jsonDecode(response.body);
    return PlantStages.fromJson(jsonData);
  }

  static Future<PlantStageDetails> getPlantStageDetails(
      String plant, String stage) async {
    final response =
        await callGetApi('fruits/$plant/stages/${stage.toLowerCase()}');
    final jsonData = jsonDecode(response.body);
    return PlantStageDetails.fromJson(jsonData);
  }
}
