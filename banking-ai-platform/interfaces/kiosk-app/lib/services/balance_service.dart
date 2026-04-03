import 'dart:convert';
import 'package:http/http.dart' as http;

class BalanceService {
  static Future<Map<String, dynamic>> getBalance(String customerId) async {
    // Mocking the API response as per instruction
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    
    // In a real app we would do:
    // final response = await http.get(Uri.parse('http://localhost:8080/cbs/account/$customerId/summary'));
    
    // Hardcoded parsed response
    return {
      "account_type": "SAVINGS",
      "balance": 124500.00,
      "available_balance": 120000.00,
      "account_number": "XXXX1234",
      "currency": "INR"
    };
  }
}
