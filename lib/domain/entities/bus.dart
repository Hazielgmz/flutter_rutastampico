import 'package:latlong2/latlong.dart';

class Bus {
  static const int historialMax = 8;

  final int id;
  final double lat;
  final double lng;
  final String direccion;
  final int progreso;

  /// Posicion en el tick anterior. Usado por la animacion del marcador para
  /// interpolar entre el frame previo y el actual. Si es null, se asume que
  /// es la primera vez que vemos el bus (no hay animacion).
  final double? lastLat;
  final double? lastLng;

  /// Cola de las ultimas posiciones visitadas (max [historialMax]), ordenadas
  /// de mas antigua a mas reciente. Se usa para dibujar la estela.
  final List<LatLng> historial;

  const Bus({
    required this.id,
    required this.lat,
    required this.lng,
    required this.direccion,
    required this.progreso,
    this.lastLat,
    this.lastLng,
    this.historial = const [],
  });

  double get effectiveLastLat => lastLat ?? lat;
  double get effectiveLastLng => lastLng ?? lng;
}
