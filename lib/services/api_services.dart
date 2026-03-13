import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_4/models/transaction.dart';

class ApiService {
  static const String _baseUrl = 'https://api.ynab.com/v1/budgets';
  static const String token = 'yHZTv1LTjoQ74LKrWPywjXmKCP1KIxnA0w7KH9cq3Sc';

  // Mendapatkan daftar budget
  static Future<List<Transaction>> getBudgets() async {
    final response = await http.get(
      Uri.parse(_baseUrl),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> budgets = data['data']['budgets'];
      return budgets.map((item) => Transaction.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load data: ${response.reasonPhrase}');
    }
  }

  // Mendapatkan detail budget berdasarkan ID
  static Future<Transaction> getBudgetById(String id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return Transaction.fromJson(data['data']['budget']);
    } else {
      throw Exception('Failed to load budget by ID: ${response.reasonPhrase}');
    }
  }
}
