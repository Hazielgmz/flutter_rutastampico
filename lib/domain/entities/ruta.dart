import 'package:latlong2/latlong.dart';

import 'bus.dart';

class Ruta {
  final int id;
  final String nombre;
  final String color;
  final int intervalo;
  final int busesMax;
  final List<LatLng> trayectoria;
  final List<Bus> buses;

  const Ruta({
    required this.id,
    required this.nombre,
    required this.color,
    required this.intervalo,
    this.busesMax = 0,
    this.trayectoria = const [],
    this.buses = const [],
  });

  Ruta copyWith({
    List<LatLng>? trayectoria,
    List<Bus>? buses,
  }) {
    return Ruta(
      id: id,
      nombre: nombre,
      color: color,
      intervalo: intervalo,
      busesMax: busesMax,
      trayectoria: trayectoria ?? this.trayectoria,
      buses: buses ?? this.buses,
    );
  }
}
