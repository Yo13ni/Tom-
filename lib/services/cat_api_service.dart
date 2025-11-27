// lib/services/cat_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cat_model.dart';

class CatApiService {
  static const String _baseUrl = 'https://api.thecatapi.com/v1';

  // Get random cat images - The Cat API doesn't support pagination
  Future<List<CatImage>> getRandomCats({int limit = 20}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/images/search?limit=$limit'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => CatImage.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load cat images: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get all cat breeds
  Future<List<Breed>> getBreeds() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/breeds'));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Breed.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load breeds: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}