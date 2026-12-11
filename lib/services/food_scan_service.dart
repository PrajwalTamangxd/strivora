import 'dart:convert';
import 'dart:io';

import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:http/http.dart' as http;

/// Get your own free key at https://fdc.nal.usda.gov/api-key-signup
/// DEMO_KEY works for quick tests but is very limited (30 requests/hour).
const String kUsdaApiKey = 'ck9fwqMkcKq99JDFNFNQtbNGkkhj7GLCMrRtPKzG';

/// Nutrition values are per 100 g.
class FoodNutrition {
  const FoodNutrition({
    required this.name,
    required this.query,
    required this.kcalPer100g,
    this.protein,
    this.carbs,
    this.fat,
  });

  final String name; // USDA description, e.g. "Apples, raw, with skin"
  final String query; // the word we searched for, e.g. "Apple"
  final double kcalPer100g;
  final double? protein;
  final double? carbs;
  final double? fat;
}

/// What the photo scan found.
class ScanOutcome {
  const ScanOutcome({required this.looksLikeFood, required this.candidates});

  /// False when ML Kit saw no food at all (for example a hand or a room).
  final bool looksLikeFood;

  /// Specific food names, best match first (may be empty).
  final List<String> candidates;
}

class FoodScanService {
  final ImageLabeler _labeler = ImageLabeler(
    options: ImageLabelerOptions(confidenceThreshold: 0.5),
  );
  final http.Client _client = http.Client();

  // If ML Kit returns none of these, the photo is not treated as food.
  static const Set<String> _foodSignals = {
    'food', 'fruit', 'vegetable', 'dish', 'cuisine', 'meal', 'ingredient',
    'produce', 'natural foods', 'staple food', 'recipe', 'snack', 'dessert',
    'baked goods', 'fast food', 'junk food', 'comfort food', 'finger food',
    'superfood', 'whole food', 'local food', 'vegan nutrition',
    'leaf vegetable', 'breakfast', 'lunch', 'dinner', 'drink',
  };

  // Words that are useless as a calorie search.
  static const Set<String> _generic = {
    ..._foodSignals,
    'tableware', 'plate', 'cup', 'bowl', 'table', 'kitchen', 'dishware',
    'serveware', 'plant',
  };

  // Common non-food labels that can show up next to food.
  static const Set<String> _notFood = {
    'hand', 'finger', 'nail', 'skin', 'person', 'face', 'selfie', 'sky',
    'tree', 'grass', 'love', 'statue', 'wall', 'floor', 'furniture', 'room',
    'hair', 'smile', 'shirt', 'clothing', 'sleeve', 'fun', 'leisure', 'arm',
    'leg', 'joint', 'thumb', 'flesh', 'muscle', 'happy', 'pattern', 'fashion',
  };

  Future<ScanOutcome> detectFoods(File image) async {
    final labels = await _labeler.processImage(InputImage.fromFile(image));
    labels.sort((a, b) => b.confidence.compareTo(a.confidence));
    final names = labels.map((l) => l.label).toList();

    final looksLikeFood =
    names.any((n) => _foodSignals.contains(n.toLowerCase()));
    if (!looksLikeFood) {
      return const ScanOutcome(looksLikeFood: false, candidates: []);
    }

    final candidates = names.where((n) {
      final l = n.toLowerCase();
      return !_generic.contains(l) && !_notFood.contains(l);
    }).take(5).toList();

    return ScanOutcome(looksLikeFood: true, candidates: candidates);
  }

  /// Tries each candidate until one matches a real food in the database.
  Future<FoodNutrition?> lookupAny(List<String> candidates) async {
    for (final c in candidates) {
      final result = await lookup(c, strict: true);
      if (result != null) return result;
    }
    return null;
  }

  /// Looks the food up in USDA FoodData Central. Returns null if not found.
  /// With [strict], the result must really be about the searched word, so
  /// "Hand" can no longer match "Applebee's, fish, hand battered".
  Future<FoodNutrition?> lookup(String query, {bool strict = false}) async {
    final uri = Uri.https('api.nal.usda.gov', '/fdc/v1/foods/search', {
      'api_key': kUsdaApiKey,
      'query': query,
      'pageSize': '8',
      'dataType': 'Foundation,SR Legacy',
    });

    final http.Response res;
    try {
      res = await _client.get(uri).timeout(const Duration(seconds: 15));
    } on SocketException {
      throw Exception('No internet connection.');
    } on Exception {
      throw Exception('The calorie service did not respond. Try again.');
    }

    if (res.statusCode == 429) {
      throw Exception('Too many requests. Add your own free USDA API key.');
    }
    if (res.statusCode != 200) {
      throw Exception('Calorie service error (${res.statusCode}).');
    }

    final foods = ((jsonDecode(res.body)['foods'] as List?) ?? [])
        .cast<Map<String, dynamic>>();

    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3)
        .map((w) => w.endsWith('s') && w.length > 3
        ? w.substring(0, w.length - 1)
        : w)
        .toList();

    for (final food in foods) {
      if (strict) {
        final firstPart = (food['description'] ?? '')
            .toString()
            .split(',')
            .first
            .toLowerCase();
        if (!words.any(firstPart.contains)) continue;
      }
      final parsed = _toNutrition(food, query);
      if (parsed != null) return parsed;
    }
    return null;
  }

  FoodNutrition? _toNutrition(Map<String, dynamic> food, String query) {
    final nutrients =
    (food['foodNutrients'] as List? ?? []).cast<Map<String, dynamic>>();

    String name(Map<String, dynamic> n) =>
        (n['nutrientName'] ?? '').toString();

    double? find(bool Function(Map<String, dynamic> n) test) {
      for (final n in nutrients) {
        if (test(n)) return (n['value'] as num?)?.toDouble();
      }
      return null;
    }

    final kcal = find((n) =>
    name(n).startsWith('Energy') &&
        (n['unitName'] ?? '').toString().toUpperCase() == 'KCAL');
    if (kcal == null) return null;

    return FoodNutrition(
      name: (food['description'] ?? query).toString(),
      query: query,
      kcalPer100g: kcal,
      protein: find((n) => name(n) == 'Protein'),
      carbs: find((n) => name(n).startsWith('Carbohydrate')),
      fat: find((n) => name(n).startsWith('Total lipid')),
    );
  }

  void dispose() {
    _labeler.close();
    _client.close();
  }
}