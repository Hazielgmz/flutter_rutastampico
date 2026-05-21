import 'package:latlong2/latlong.dart';

import '../../domain/entities/ruta.dart';
import 'bus_model.dart';

class RutaModel extends Ruta {
  const RutaModel({
    required super.id,
    required super.nombre,
    required super.color,
    required super.intervalo,
    super.busesMax,
    super.trayectoria,
    super.buses,
  });

  /// Parsea la entrada desde GET /api/config (incluye trayectoria, sin buses).
  factory RutaModel.fromConfigJson(Map<String, dynamic> json) {
    final rawCoords = (json['trayectoria'] as List?) ?? const [];
    final puntos = rawCoords
        .whereType<List>()
        .map<LatLng>(
          (c) => LatLng(
            (c[0] as num).toDouble(),
            (c[1] as num).toDouble(),
          ),
        )
        .toList(growable: false);

    return RutaModel(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      color: json['color'] as String,
      intervalo: (json['intervalo'] as num).toInt(),
      busesMax: (json['busesMax'] as num?)?.toInt() ?? 0,
      trayectoria: puntos,
    );
  }

  /// Parsea la entrada desde GET /api/rutas (incluye buses, sin trayectoria).
  factory RutaModel.fromEstadoJson(Map<String, dynamic> json) {
    final rawBuses = (json['buses'] as List?) ?? const [];
    final buses = rawBuses
        .whereType<Map>()
        .map((b) => BusModel.fromJson(Map<String, dynamic>.from(b)))
        .toList(growable: false);

    return RutaModel(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      color: json['color'] as String,
      intervalo: (json['intervalo'] as num?)?.toInt() ?? 0,
      buses: buses,
    );
  }
}
