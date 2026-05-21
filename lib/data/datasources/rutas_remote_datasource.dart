import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';

class RutasRemoteDatasource {
  final http.Client client;
  const RutasRemoteDatasource(this.client);

  Future<Map<String, dynamic>> getConfig() {
    return _getJson(ApiConstants.configEndpoint);
  }

  Future<Map<String, dynamic>> getRutas() {
    return _getJson(ApiConstants.rutasEndpoint);
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$path');
    late final http.Response res;
    try {
      res = await client.get(uri).timeout(ApiConstants.requestTimeout);
    } catch (e) {
      throw NetworkFailure('No se pudo conectar al servidor ($uri): $e');
    }

    if (res.statusCode != 200) {
      throw ServerFailure(
        'Respuesta inesperada (${res.statusCode}) en $path',
      );
    }

    try {
      return json.decode(res.body) as Map<String, dynamic>;
    } catch (e) {
      throw ParsingFailure('No se pudo parsear la respuesta de $path');
    }
  }
}
