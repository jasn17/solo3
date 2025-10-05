import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Handles getting data from the Dog CEO API with error handling
class DogService {
  static const _base = 'https://dog.ceo/api';

  Future<Map<String, List<String>>> fetchBreeds() async {
    final uri = Uri.parse('$_base/breeds/list/all');
    final res = await http.get(uri).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) {
      throw HttpException('Failed to load breeds (${res.statusCode})');
    }
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    if (decoded['status'] != 'success') {
      throw StateError('API status: ${decoded['status']}');
    }
    final msg = decoded['message'] as Map<String, dynamic>;
    // message = { "hound": ["afghan", "basset", ...], ... }
    return msg.map((k, v) => MapEntry(k, (v as List).cast<String>()));
  }

  Future<List<String>> fetchRandomImages(int count) async {
    final n = count.clamp(1, 50);
    final uri = Uri.parse('$_base/breeds/image/random/$n');
    final res = await http.get(uri).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) {
      throw HttpException('Failed to load images (${res.statusCode})');
    }
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    if (decoded['status'] != 'success') {
      throw StateError('API status: ${decoded['status']}');
    }
    final list = (decoded['message'] as List).cast<String>();
    if (list.isEmpty) throw StateError('API returned an empty list');
    return list;
  }

  Future<String> fetchBreedRandomImage(String breed, {String? subBreed}) async {
    final path = (subBreed == null || subBreed.isEmpty)
        ? 'breed/$breed/images/random'
        : 'breed/$breed/$subBreed/images/random';
    final uri = Uri.parse('$_base/$path');
    final res = await http.get(uri).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) {
      throw HttpException('Failed to load breed image (${res.statusCode})');
    }
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    if (decoded['status'] != 'success') {
      throw StateError('API status: ${decoded['status']}');
    }
    return decoded['message'] as String;
  }
}
