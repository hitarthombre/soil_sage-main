import 'dart:convert';

class PlantList {
  final int total;
  final List<Fruit> fruits; // Changed from List<String> to List<Fruit>

  PlantList({
    required this.total,
    required this.fruits,
  });

  factory PlantList.fromJson(Map<String, dynamic> json) {
    return PlantList(
      total: json['total'],
      fruits: (json['fruits'] as List)
          .map((fruit) => Fruit.fromJson(fruit))
          .toList(),
    );
  }
}

class Fruit {
  final String uri;
  final String name;

  Fruit({required this.uri, required this.name});

  factory Fruit.fromJson(Map<String, dynamic> json) {
    return Fruit(
      uri: json['uri'] ?? '',
      name: json['name'] ?? '',
    );
  }
}

class PlantStages {
  final String fruit;
  final List<String> stages;

  PlantStages({
    required this.fruit,
    required this.stages,
  });

  factory PlantStages.fromJson(Map<String, dynamic> json) {
    return PlantStages(
      fruit: json['fruit'],
      stages: List<String>.from(json['stages']),
    );
  }
}

class PlantStageDetails {
  final String fruit;
  final StageInfo stage;

  PlantStageDetails({
    required this.fruit,
    required this.stage,
  });

  factory PlantStageDetails.fromJson(Map<String, dynamic> json) {
    return PlantStageDetails(
      fruit: json['fruit'],
      stage: StageInfo.fromJson(json['stage']),
    );
  }
}

class StageInfo {
  final String id;
  final String growthStage;
  final String moisture;
  final String pH;
  final String sunlight;
  final String uvLight;
  final String waterPerWeek;
  final int uvValue;
  final String temperature;
  final int uvIndex;
  final int sunlightIndex;

  StageInfo({
    required this.id,
    required this.growthStage,
    required this.moisture,
    required this.pH,
    required this.sunlight,
    required this.uvLight,
    required this.waterPerWeek,
    required this.uvValue,
    required this.temperature,
    required this.uvIndex,
    required this.sunlightIndex,
  });

  factory StageInfo.fromJson(Map<String, dynamic> json) {
    return StageInfo(
      id: json['_id'],
      growthStage: json['Growth Stage'],
      moisture: json['Moisture'],
      pH: json['pH'],
      sunlight: json['Sunlight'],
      uvLight: json['UV Light'],
      waterPerWeek: json['Water (per week)'],
      uvValue: json['UV Value'],
      temperature: json['Temperature'],
      uvIndex: json['UV Index'],
      sunlightIndex: json['Sunlight Index'],
    );
  }

  // Helper method to extract min and max values from range strings
  Map<String, dynamic> getTemperatureRange() {
    // Parse temperature range like "25-32°C"
    final regex = RegExp(r'(\d+)-(\d+)°C');
    final match = regex.firstMatch(temperature);
    if (match != null) {
      return {
        'min': double.parse(match.group(1)!),
        'max': double.parse(match.group(2)!),
      };
    }
    return {'min': 20.0, 'max': 30.0}; // Default values
  }

  Map<String, dynamic> getMoistureRange() {
    // Parse moisture range like "65-75%"
    final regex = RegExp(r'(\d+)-(\d+)%');
    final match = regex.firstMatch(moisture);
    if (match != null) {
      return {
        'min': double.parse(match.group(1)!),
        'max': double.parse(match.group(2)!),
      };
    }
    return {'min': 50.0, 'max': 70.0}; // Default values
  }
}
