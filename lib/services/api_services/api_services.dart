import 'dart:convert';
import 'package:http/http.dart' as http;
import '../local_storage/local_storage.dart';
import '../local_storage/local_storage_keys.dart';

class ApiServices {
  Map<String, String> _getHeaders() {
    final Map<String, String> headers = {
      "Content-Type": "application/json",
    };
    final token = LocalStorage.getData(key: LocalStorageKeys.authToken);
    if (token != null && token.toString().isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }
    return headers;
  }

  Future<String> getMethod(String completeUrl) async {
    http.Response response = await http.get(
      Uri.parse(completeUrl),
      headers: _getHeaders(),
    );
    return returnResponse(response);
  }

  Future<String> postMethod(
    String completeUrl,
    Map<String, dynamic> apiBody,
  ) async {
    http.Response response = await http.post(
      Uri.parse(completeUrl),
      body: jsonEncode(apiBody),
      headers: _getHeaders(),
    );
    return returnResponse(response);
  }

  Future<String> deleteMethod(String completeUrl) async {
    http.Response response = await http.delete(
      Uri.parse(completeUrl),
      headers: _getHeaders(),
    );
    return returnResponse(response);
  }
}

String returnResponse(http.Response response) {
  String message = 'Something went wrong';
  try {
    final decoded = jsonDecode(response.body);
    if (decoded is Map && decoded['message'] != null) {
      message = decoded['message'].toString();
    }
  } catch (_) {}

  switch (response.statusCode) {
    case 200:
    case 201:
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['success'] == false) {
          throw Exception(message);
        }
      } catch (e) {
        if (e is Exception && e.toString().contains(message)) {
          rethrow;
        }
      }
      return response.body;
    case 400:
      throw Exception(message);
    case 401:
    case 403:
      throw Exception('Unauthorized');
    case 404:
      throw Exception(message == 'Something went wrong' ? 'Not Found' : message);
    case 409:
      throw Exception(message);
    case 500:
      throw Exception('Internal Server Error');
    default:
      throw Exception(message);
  }
}
