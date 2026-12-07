// PURPOSE:  Talks to the online food database (REST API).
// USES:     http, Open Food Facts.
// STRATEGY: GET request with a timeout and one retry; show sample results if it fails so the app never crashes.
// DOES:     Searches foods and reports loading and error states to the screen.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/nutrition_info.dart';
import '../utils/constants.dart';

class ApiService extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<NutritionInfo> _searchResults = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<NutritionInfo> get searchResults => _searchResults;

  // Send the GET request, read the JSON, handle every error.
  Future<List<NutritionInfo>> searchFoods(String query, {int retryCount = 2}) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      _errorMessage = null;
      notifyListeners();
      return [];
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final uri = Uri.parse(
        '${AppConstants.foodApiBaseUrl}?search_terms=${Uri.encodeComponent(query)}&search_simple=1&action=process&json=1&page_size=20',
      );

      final response = await http
          .get(uri, headers: {
            'User-Agent': 'NutriTrack - Android/iOS Flutter App - Version 1.0',
            'Accept': 'application/json',
          })
          .timeout(AppConstants.apiTimeout);

      debugPrint('Food API ${response.statusCode} ${response.body.length} bytes for $uri');
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> products = data['products'] ?? [];

        _searchResults = products
            .map((item) => NutritionInfo.fromJson(item as Map<String, dynamic>))
            .where((info) => info.productName.isNotEmpty && info.productName != 'Unnamed Food Item')
            .toList();

        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return _searchResults;
      } else if (response.statusCode >= 500) {
        // The public server is sometimes overloaded (503): wait a moment and retry.
        if (retryCount > 0) {
          await Future.delayed(const Duration(milliseconds: 1500));
          return await searchFoods(query, retryCount: retryCount - 1);
        }
        throw const HttpException('Remote server error. Please try again later.');
      } else {
        if (response.statusCode == 404) {
          throw const HttpException('Food database endpoint not found (404).');
        }
        throw HttpException('Request failed with status code ${response.statusCode}.');
      }
    } on SocketException {
      if (retryCount > 0) {
        // Retry once on network glitch
        await Future.delayed(const Duration(milliseconds: 1000));
        return searchFoods(query, retryCount: retryCount - 1);
      }
      _errorMessage = 'No internet connection. Showing sample offline results.';
      _searchResults = _getMockResults(query);
    } on TimeoutException {
      _errorMessage = 'Request timed out. Please check your internet connection.';
      _searchResults = _getMockResults(query);
    } catch (e) {
      debugPrint('API error: $e');
      _errorMessage = e is HttpException
          ? '${e.message} Showing sample offline results.'
          : 'Failed to fetch nutrition data. Showing sample offline results.';
      _searchResults = _getMockResults(query);
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return _searchResults;
  }

  void clearResults() {
    _searchResults = [];
    _errorMessage = null;
    notifyListeners();
  }

  // Sample foods shown when the API cannot be reached.
  List<NutritionInfo> _getMockResults(String query) {
    final q = query.toLowerCase();
    final allMocks = [
      NutritionInfo(
        code: 'mock-1',
        productName: 'Rolled Whole Grain Oats',
        brands: 'Quaker',
        calories100g: 379,
        protein100g: 13.0,
        carbs100g: 68.0,
        fat100g: 6.5,
        ingredientsText: '100% Whole Grain Rolled Oats',
        servingSize: '40g',
      ),
      NutritionInfo(
        code: 'mock-2',
        productName: 'Greek Nonfat Plain Yogurt',
        brands: 'Chobani',
        calories100g: 59,
        protein100g: 10.0,
        carbs100g: 3.6,
        fat100g: 0.4,
        ingredientsText: 'Cultured Pasteurized Nonfat Milk',
        servingSize: '170g',
      ),
      NutritionInfo(
        code: 'mock-3',
        productName: 'Fresh Organic Bananas',
        brands: 'Organic Farms',
        calories100g: 89,
        protein100g: 1.1,
        carbs100g: 22.8,
        fat100g: 0.3,
        ingredientsText: 'Raw fresh banana',
        servingSize: '1 medium (118g)',
      ),
      NutritionInfo(
        code: 'mock-4',
        productName: 'Grilled Chicken Breast Fillet',
        brands: 'FitKitchen',
        calories100g: 165,
        protein100g: 31.0,
        carbs100g: 0.0,
        fat100g: 3.6,
        ingredientsText: 'Chicken breast, sea salt, black pepper',
        servingSize: '150g',
      ),
      NutritionInfo(
        code: 'mock-5',
        productName: 'Avocado Hass Fresh',
        brands: 'Nature Fresh',
        calories100g: 160,
        protein100g: 2.0,
        carbs100g: 8.5,
        fat100g: 14.7,
        ingredientsText: 'Hass avocado',
        servingSize: '1/2 avocado (100g)',
      ),
      NutritionInfo(
        code: 'mock-6',
        productName: 'Almond Milk Unsweetened',
        brands: 'Almond Breeze',
        calories100g: 13,
        protein100g: 0.5,
        carbs100g: 0.3,
        fat100g: 1.1,
        ingredientsText: 'Almond milk (filtered water, almonds), calcium carbonate',
        servingSize: '240ml',
      ),
    ];

    return allMocks.where((item) => item.productName.toLowerCase().contains(q) || item.brands.toLowerCase().contains(q)).toList();
  }
}
