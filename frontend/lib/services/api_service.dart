import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/driver_profile_model.dart';
import '../models/home_model.dart';
import '../models/team_profile_model.dart';

class ApiService {
  ApiService._();

  // ============================================================
  // HOME
  // ============================================================

  static Future<HomeModel> getHome() async {
    final uri = Uri.parse(
      ApiConfig.home,
    );

    final response = await http
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
          },
        )
        .timeout(
          const Duration(seconds: 15),
        );

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      final decoded = jsonDecode(
        response.body,
      );

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
          'La respuesta de /api/home no tiene el formato esperado.',
        );
      }

      return HomeModel.fromJson(
        decoded,
      );
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _extractErrorMessage(
        response.body,
      ),
    );
  }

  // ============================================================
  // TEAM PROFILE
  //
  // GET:
  // /api/constructors/{constructorId}/profile?year=2026
  // ============================================================

  static Future<TeamProfileModel> getTeamProfile({
    required String constructorId,
    required int year,
  }) async {
    final uri = Uri.parse(
        ApiConfig.constructorProfile(
          constructorId,
          year,
        ),
      );

    final response = await http
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
          },
        )
        .timeout(
          const Duration(seconds: 15),
        );

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      final decoded = jsonDecode(
        response.body,
      );

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
          'La respuesta de /api/constructors/'
          '{constructor_id}/profile '
          'no tiene el formato esperado.',
        );
      }

      return TeamProfileModel.fromJson(
        decoded,
      );
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _extractErrorMessage(
        response.body,
      ),
    );
  }

  // ============================================================
  // DRIVER PROFILE
  //
  // GET:
  // /api/drivers/{driver_id}
  // ============================================================

  static Future<DriverProfileModel> getDriverProfile({
    required String driverId,
  }) async {
    final uri = Uri.parse(
      ApiConfig.driver(driverId),
    );

    final response = await http
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
          },
        )
        .timeout(
          const Duration(seconds: 15),
        );

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      final decoded = jsonDecode(
        response.body,
      );

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
          'La respuesta de /api/drivers/{driver_id} '
          'no tiene el formato esperado.',
        );
      }

      return DriverProfileModel.fromJson(
        decoded,
      );
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _extractErrorMessage(
        response.body,
      ),
    );
  }

  // ============================================================
  // EXTRAER MENSAJE DE ERROR
  // ============================================================

  static String _extractErrorMessage(
    String body,
  ) {
    try {
      final decoded = jsonDecode(
        body,
      );

      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];

        if (detail != null) {
          return detail.toString();
        }
      }
    } catch (_) {
      // Si no es JSON válido, usamos el body.
    }

    if (body.trim().isNotEmpty) {
      return body;
    }

    return 'Error desconocido del servidor.';
  }
}

// ============================================================
// API EXCEPTION
// ============================================================

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() {
    return 'ApiException($statusCode): $message';
  }
}