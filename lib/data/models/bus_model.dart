import '../../domain/entities/bus.dart';

class BusModel extends Bus {
  const BusModel({
    required super.id,
    required super.lat,
    required super.lng,
    required super.direccion,
    required super.progreso,
    super.lastLat,
    super.lastLng,
    super.historial,
  });

  factory BusModel.fromJson(Map<String, dynamic> json) {
    return BusModel(
      id: json['id'] as int,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      direccion: json['direccion'] as String? ?? 'ida',
      progreso: (json['progreso'] as num?)?.toInt() ?? 0,
    );
  }
}
