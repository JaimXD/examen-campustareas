/// Tarea tal como la devuelve la API de CampusTareas.
class Tarea {
  const Tarea({
    required this.id,
    required this.titulo,
    this.descripcion = '',
    this.fechaEntrega,
    this.completada = false,
  });

  final int id;
  final String titulo;
  final String descripcion;
  final DateTime? fechaEntrega;
  final bool completada;

  // TODO 1 resuelto: construir una Tarea a partir del JSON de la API.
  factory Tarea.fromJson(Map<String, dynamic> json) {
    final fecha = json['fechaEntrega'] as String?;
    return Tarea(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      descripcion: (json['descripcion'] as String?) ?? '',
      fechaEntrega: fecha == null ? null : DateTime.parse(fecha),
      completada: (json['completada'] as bool?) ?? false,
    );
  }
}

/// Datos que se envían a la API para crear una tarea.
class NuevaTarea {
  const NuevaTarea({
    required this.titulo,
    this.descripcion = '',
    this.fechaEntrega,
  });

  final String titulo;
  final String descripcion;
  final DateTime? fechaEntrega;

  // TODO 2 resuelto: fecha como "AAAA-MM-DD" o null.
  Map<String, dynamic> toJson() {
    final fecha = fechaEntrega;
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'fechaEntrega':
          fecha == null ? null : fecha.toIso8601String().substring(0, 10),
    };
  }
}

/// Respuesta de GET /v1/info.
class InfoApi {
  const InfoApi({required this.version, required this.replica});

  final String version;
  final String replica;

  factory InfoApi.fromJson(Map<String, dynamic> json) => InfoApi(
        version: json['version'] as String,
        replica: json['replica'] as String,
      );
}
