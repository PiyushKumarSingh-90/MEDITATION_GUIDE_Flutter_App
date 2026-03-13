import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform, defaultTargetPlatform;
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class ApiService {
  // Auto-detect platform:
  // - Web / iOS simulator → localhost
  // - Android emulator    → 10.0.2.2
  static String get baseUrl 
  {
    if (kIsWeb) 
    {
      return 'http://localhost:5001/api/auth';
    }

    if (defaultTargetPlatform == TargetPlatform.android) 
    {
      return 'http://10.0.2.2:5001/api/auth';
    }

    return 'http://localhost:5001/api/auth';
  }

  // Register user
  static Future<Map<String, dynamic>> registerUser(
    String name,
    String email,
    String password,
  ) 
  async 
  {
    try 
    {
      final response = await http.post(

        Uri.parse('$baseUrl/register'),

        headers: {'Content-Type': 'application/json'},

        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),

      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) 
      {
        return {'success': true, 'message': data['message']};
      } 
      else 
      {
        return {'success': false, 'message': data['message']};
      }

    } 
    catch (e) 
    {
      return {'success': false, 'message': 'Could not connect to server'};
    }

  }

  // Login user
  static Future<Map<String, dynamic>> loginUser(
    String email,
    String password,
  ) async 
  {
    try 
    {
      final response = await http.post(

        Uri.parse('$baseUrl/login'),

        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
        {
          'email': email,
          'password': password,
        }),

      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) 
      {
        // Save JWT token and user info locally
        await StorageService.saveToken(data['token']);

        await StorageService.saveUserInfo(
          data['user']['name'],
          data['user']['email'],
        );

        return {'success': true, 'message': data['message']};
      } 
      else 
      {
        return {'success': false, 'message': data['message']};
      }
    } 

    catch (e) 
    {
      return {'success': false, 'message': 'Could not connect to server'};
    }

  }

  // Get user profile (protected route)
  static Future<Map<String, dynamic>> getProfile() async 
  {
    try 
    {
      final token = await StorageService.getToken();

      if (token == null) 
      {
        return {'success': false, 'message': 'No token found'};
      }

      final response = await http.get(

        Uri.parse('$baseUrl/profile'),

        headers: 
        {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },

      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) 
      {
        return {'success': true, 'data': data};
      } 
      else 
      {
        return {'success': false, 'message': data['message']};
      }

    } 
    catch (e) 
    {
      return {'success': false, 'message': 'Could not connect to server'};
    }
  }
}
