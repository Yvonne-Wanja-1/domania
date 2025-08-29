import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DomainService {
  final String _baseUrl;
  final String _apiKey;
  final String _apiSecret;

  DomainService()
    : _baseUrl = dotenv.env['REGISTRAR_API_URL'] ?? '',
      _apiKey = dotenv.env['REGISTRAR_API_KEY'] ?? '',
      _apiSecret = dotenv.env['REGISTRAR_API_SECRET'] ?? '';

  Future<bool> checkDomainAvailability(String domain) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/check?domain=$domain'),
        headers: {
          'Authorization':
              'Basic ${base64Encode(utf8.encode('$_apiKey:$_apiSecret'))}',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['available'] == true;
      }

      throw Exception('Failed to check domain availability');
    } catch (e) {
      throw Exception('Error checking domain: $e');
    }
  }

  Future<Map<String, dynamic>> registerDomain({
    required String domain,
    required String registrar,
    required Map<String, dynamic> contactInfo,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: {
          'Authorization':
              'Basic ${base64Encode(utf8.encode('$_apiKey:$_apiSecret'))}',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'domain': domain,
          'registrar': registrar,
          'contactInfo': contactInfo,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }

      throw Exception('Failed to register domain');
    } catch (e) {
      throw Exception('Error registering domain: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getUserDomains(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/domains?userId=$userId'),
        headers: {
          'Authorization':
              'Basic ${base64Encode(utf8.encode('$_apiKey:$_apiSecret'))}',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      }

      throw Exception('Failed to fetch user domains');
    } catch (e) {
      throw Exception('Error fetching domains: $e');
    }
  }
}
