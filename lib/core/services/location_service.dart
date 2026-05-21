import 'package:geolocator/geolocator.dart';

/// Wrapper delgado sobre [Geolocator]. Maneja chequeo y solicitud de permisos
/// y expone un stream de posiciones con filtro de 20 m.
class LocationService {
  /// Pide permisos al usuario si aun no estan concedidos.
  /// Retorna true solo si se obtuvo permiso de ubicacion en uso o always.
  Future<bool> requestPermission() async {
    final servicioActivo = await Geolocator.isLocationServiceEnabled();
    if (!servicioActivo) return false;

    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    return permiso == LocationPermission.always ||
        permiso == LocationPermission.whileInUse;
  }

  Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition();
    } catch (_) {
      return null;
    }
  }

  Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 20,
      ),
    );
  }
}
