import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/tarea.dart';

/// Error que se muestra al usuario cuando la API no responde como se espera.
class ApiException implements Exception {
  ApiException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

class TareasService {
  TareasService({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;
  static const _tiempoMaximo = Duration(seconds: 5);

  Uri _uri(String ruta) => Uri.parse('$apiUrl$ruta');

  dynamic _leerJson(http.Response respuesta) =>
      jsonDecode(utf8.decode(respuesta.bodyBytes));

  /// Ejemplo resuelto: GET /v1/info.
  Future<InfoApi> obtenerInfo() async {
    final respuesta =
        await _cliente.get(_uri('/v1/info')).timeout(_tiempoMaximo);
    if (respuesta.statusCode != 200) {
      throw ApiException('La API respondió ${respuesta.statusCode}');
    }
    return InfoApi.fromJson(_leerJson(respuesta) as Map<String, dynamic>);
  }

  // TODO 3 resuelto: GET /v1/tareas.
  Future<List<Tarea>> obtenerTareas() async {
    final respuesta =
        await _cliente.get(_uri('/v1/tareas')).timeout(_tiempoMaximo);
    if (respuesta.statusCode != 200) {
      throw ApiException('La API respondió ${respuesta.statusCode}');
    }
    final lista = _leerJson(respuesta) as List<dynamic>;
    return lista.map((e) => Tarea.fromJson(e as Map<String, dynamic>)).toList();
  }

  // TODO 4 resuelto: POST /v1/tareas.
  Future<Tarea> crearTarea(NuevaTarea nueva) async {
    final respuesta = await _cliente
        .post(
          _uri('/v1/tareas'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(nueva.toJson()),
        )
        .timeout(_tiempoMaximo);
    if (respuesta.statusCode != 201) {
      throw ApiException('No se pudo crear la tarea (${respuesta.statusCode})');
    }
    return Tarea.fromJson(_leerJson(respuesta) as Map<String, dynamic>);
  }
}
