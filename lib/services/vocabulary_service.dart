import 'dart:convert';

import 'package:hoshikotoba/models/vocabulary.dart';
import 'package:http/http.dart' as http;

class VocabularyService {
  final String baseUrl;
  final String apiKey;

  VocabularyService({required this.baseUrl, required this.apiKey});

  Future<List<Vocabulary>> fetchVocabularies() async {
    final uri = Uri.parse('$baseUrl/words');

    final response = await http.get(uri, headers: {'X-API-Key': apiKey});

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil kosakata: ${response.statusCode}');
    }

    final List<dynamic> data = jsonDecode(response.body);

    List<Vocabulary> listVocabularies = data
        .map((item) => Vocabulary.fromJson(item as Map<String, dynamic>))
        .toList();

    return listVocabularies;
  }

  Future<Vocabulary> createVocabulary(Vocabulary vocabulary) async {
    final uri = Uri.parse('$baseUrl/words');

    final response = await http.post(
      uri,
      body: jsonEncode(vocabulary.toJson()),
      headers: {'X-API-Key': apiKey, 'Content-Type': 'application/json'},
    );

    if (response.statusCode != 201) {
      throw Exception('Gagal menambahkan kosakata: ${response.statusCode}');
    }

    final Vocabulary data = Vocabulary.fromJson(jsonDecode(response.body));

    return data;
  }

  Future<void> deleteVocabulary(int id) async {
    final uri = Uri.parse('$baseUrl/words/$id');

    final response = await http.delete(uri, headers: {'X-API-Key': apiKey});

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus kosakata: ${response.statusCode}');
    }
  }
}
