import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// Models for API responses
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

class FruitsResponse {
  final int total;
  final List<Fruit> fruits;

  FruitsResponse({required this.total, required this.fruits});

  factory FruitsResponse.fromJson(Map<String, dynamic> json) {
    return FruitsResponse(
      total: json['total'] ?? 0,
      fruits: (json['fruits'] as List? ?? [])
          .map((fruit) => Fruit.fromJson(fruit))
          .toList(),
    );
  }
}

class StagesResponse {
  final String fruit;
  final List<String> stages;

  StagesResponse({required this.fruit, required this.stages});

  factory StagesResponse.fromJson(Map<String, dynamic> json) {
    return StagesResponse(
      fruit: json['fruit'] ?? '',
      stages: List<String>.from(json['stages'] ?? []),
    );
  }
}

// Enhanced Dropdown Widget
class FruitStageDropdown extends StatefulWidget {
  final Function(String fruit, String stage)? onSelectionChanged;
  final String? initialFruit;
  final String? initialStage;

  const FruitStageDropdown({
    super.key,
    this.onSelectionChanged,
    this.initialFruit,
    this.initialStage,
  });

  @override
  State<FruitStageDropdown> createState() => _FruitStageDropdownState();
}

class _FruitStageDropdownState extends State<FruitStageDropdown> {
  List<Fruit> fruits = [];
  List<String> stages = [];
  Fruit? selectedFruit;
  String? selectedStage;
  bool isLoadingFruits = false;
  bool isLoadingStages = false;

  @override
  void initState() {
    super.initState();
    _loadFruits();
  }

  Future<void> _loadFruits() async {
    setState(() {
      isLoadingFruits = true;
    });

    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/api/fruits/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final fruitsResponse = FruitsResponse.fromJson(
          jsonDecode(response.body),
        );
        setState(() {
          fruits = fruitsResponse.fruits;

          // Set initial selection if provided
          if (widget.initialFruit != null) {
            selectedFruit = fruits.firstWhere(
              (fruit) =>
                  fruit.name.toLowerCase() ==
                  widget.initialFruit!.toLowerCase(),
              orElse: () =>
                  fruits.isNotEmpty ? fruits[0] : Fruit(uri: '', name: ''),
            );
            if (selectedFruit!.name.isNotEmpty) {
              _loadStages(selectedFruit!.name);
            }
          }

          isLoadingFruits = false;
        });
      } else {
        throw Exception('Failed to load fruits');
      }
    } catch (e) {
      setState(() {
        isLoadingFruits = false;
      });
      print('Error loading fruits: $e');
    }
  }

  Future<void> _loadStages(String fruitName) async {
    setState(() {
      isLoadingStages = true;
      selectedStage = null;
    });

    try {
      final response = await http.get(
        Uri.parse(
            'http://localhost:3000/api/fruits/${fruitName.toLowerCase()}/stages'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final stagesResponse = StagesResponse.fromJson(
          jsonDecode(response.body),
        );
        setState(() {
          stages = stagesResponse.stages;

          // Set initial stage if provided, otherwise use first stage
          if (widget.initialStage != null &&
              stages.contains(widget.initialStage)) {
            selectedStage = widget.initialStage;
          } else {
            selectedStage = stages.isNotEmpty ? stages[0] : null;
          }

          isLoadingStages = false;
        });

        // Notify parent widget of selection change
        if (selectedStage != null) {
          widget.onSelectionChanged?.call(fruitName, selectedStage!);
        }
      } else {
        throw Exception('Failed to load stages');
      }
    } catch (e) {
      setState(() {
        isLoadingStages = false;
      });
      print('Error loading stages: $e');
    }
  }

  Widget _buildFruitImage(String? imageUri, String fruitName) {
    if (imageUri == null || imageUri.isEmpty) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          Icons.eco,
          color: Colors.green[700],
          size: 20,
        ),
      );
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(
          imageUri,
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.eco,
                color: Colors.green[700],
                size: 20,
              ),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.green,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.agriculture, color: Colors.green[700], size: 24),
              const SizedBox(width: 8),
              Text(
                'Plant Selection',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.green[700],
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Fruit Selection
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.eco, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Select Fruit/Plant',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.green[800],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green.withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: isLoadingFruits
                    ? Container(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text('Loading fruits...'),
                          ],
                        ),
                      )
                    : DropdownButtonFormField<Fruit>(
                        value: selectedFruit,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: InputBorder.none,
                          hintText: 'Choose a fruit or plant',
                          hintStyle: TextStyle(color: Colors.grey[600]),
                        ),
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.green[700],
                        ),
                        isExpanded: true,
                        items: fruits.map((fruit) {
                          return DropdownMenuItem<Fruit>(
                            value: fruit,
                            child: Row(
                              children: [
                                _buildFruitImage(fruit.uri, fruit.name),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    fruit.name,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (fruit) {
                          if (fruit != null) {
                            setState(() {
                              selectedFruit = fruit;
                            });
                            _loadStages(fruit.name);
                          }
                        },
                      ),
              ),
            ],
          ),

          // Show selected fruit info
          if (selectedFruit != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  _buildFruitImage(selectedFruit!.uri, selectedFruit!.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selected: ${selectedFruit!.name}',
                          style: TextStyle(
                            color: Colors.green[800],
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (selectedStage != null)
                          Text(
                            'Stage: $selectedStage',
                            style: TextStyle(
                              color: Colors.green[700],
                              fontSize: 14,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Growth Stage Selection
          if (selectedFruit != null) ...[
            const SizedBox(height: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.timeline, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Growth Stage',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.green[800],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green.withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: isLoadingStages
                      ? Container(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text('Loading stages...'),
                            ],
                          ),
                        )
                      : DropdownButtonFormField<String>(
                          value: selectedStage,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: InputBorder.none,
                            hintText: 'Choose growth stage',
                            hintStyle: TextStyle(color: Colors.grey[600]),
                          ),
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.green[700],
                          ),
                          isExpanded: true,
                          items: stages.map((stage) {
                            return DropdownMenuItem<String>(
                              value: stage,
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Icon(
                                      _getStageIcon(stage),
                                      color: Colors.green[700],
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    stage,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (stage) {
                            if (stage != null) {
                              setState(() {
                                selectedStage = stage;
                              });
                              widget.onSelectionChanged?.call(
                                selectedFruit!.name,
                                stage,
                              );
                            }
                          },
                        ),
                ),
              ],
            ),
          ],

          // Summary Card
          if (selectedFruit != null && selectedStage != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade50,
                    Colors.green.shade100,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green[700],
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monitoring Configuration',
                          style: TextStyle(
                            color: Colors.green[800],
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${selectedFruit!.name} • $selectedStage Stage',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildFruitImage(selectedFruit!.uri, selectedFruit!.name),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getStageIcon(String stage) {
    switch (stage.toLowerCase()) {
      case 'seedling':
        return Icons.spa;
      case 'vegetative':
        return Icons.eco;
      case 'flowering':
        return Icons.local_florist;
      case 'fruiting':
      case 'fruiting/harvest':
      case 'harvest':
        return Icons.agriculture;
      default:
        return Icons.timeline;
    }
  }
}
