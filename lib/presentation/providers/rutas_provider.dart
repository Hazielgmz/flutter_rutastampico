import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/errors/failures.dart';
import '../../core/services/location_service.dart';
import '../../core/services/notification_service.dart';
import '../../domain/entities/bus.dart';
import '../../domain/entities/ruta.dart';
import '../../domain/usecases/get_config_usecase.dart';
import '../../domain/usecases/get_rutas_usecase.dart';

class RutasProvider extends ChangeNotifier {
  final GetConfigUsecase getConfigUsecase;
  final GetRutasUsecase getRutasUsecase;
  final LocationService locationService;
  final NotificationService notificationService;

  RutasProvider({
    required this.getConfigUsecase,
    required this.getRutasUsecase,
    required this.locationService,
    required this.notificationService,
  });

  static const double _radioCercaniaMetros = 200;

  Position? _ultimaPosicionUsuario;
  StreamSubscription<Position>? _posSub;
  bool _ubicacionActiva = false;

  // Mapa id -> Ruta con trayectoria poblada (viene de /api/config, una vez).
  final Map<int, Ruta> _rutasPorId = {};

  String _relojDisplay = '0.00 min';
  int _totalBuses = 0;
  bool _isLoading = false;
  bool _configLoaded = false;
  String? _errorMessage;
  Timer? _timer;

  /// Contador que se incrementa cada vez que se procesa un tick exitoso del
  /// servidor. La UI lo usa como senal para reiniciar animaciones.
  int _tickCount = 0;

  /// Conjunto de IDs de rutas que el usuario decidio ocultar via filtro.
  final Set<int> _rutasOcultas = <int>{};

  List<Ruta> get rutas => List.unmodifiable(_rutasPorId.values);
  String get relojDisplay => _relojDisplay;
  int get totalBuses => _totalBuses;
  bool get isLoading => _isLoading;
  bool get configLoaded => _configLoaded;
  String? get errorMessage => _errorMessage;
  int get tickCount => _tickCount;

  bool isRutaVisible(int rutaId) => !_rutasOcultas.contains(rutaId);

  void toggleRuta(int rutaId) {
    if (!_rutasOcultas.add(rutaId)) {
      _rutasOcultas.remove(rutaId);
    }
    notifyListeners();
  }

  // Velocidad real del simulador (server.js: 50000/3600 m/s) y separacion
  // promedio entre puntos de la trayectoria (~30 m).
  static const double _velocidadMs = 50000 / 3600;
  static const double _separacionPromedioM = 30;

  /// Encuentra el indice del punto de la trayectoria mas cercano a [punto]
  /// usando distancia euclidiana sobre lat/lng (suficiente a esta escala).
  int _indiceMasCercano(List<LatLng> trayectoria, LatLng punto) {
    var mejor = 0;
    var mejorDist = double.infinity;
    for (var i = 0; i < trayectoria.length; i++) {
      final p = trayectoria[i];
      final dLat = p.latitude - punto.latitude;
      final dLng = p.longitude - punto.longitude;
      final dist = dLat * dLat + dLng * dLng;
      if (dist < mejorDist) {
        mejorDist = dist;
        mejor = i;
      }
    }
    return mejor;
  }

  /// Devuelve el tiempo del proximo bus de [rutaId] en pasar por el punto
  /// [puntoTocado]. Retorna null si la ruta no existe, no tiene trayectoria,
  /// o no tiene buses activos.
  String? calcularTiempoLlegada(LatLng puntoTocado, int rutaId) {
    final ruta = _rutasPorId[rutaId];
    if (ruta == null) return null;
    if (ruta.trayectoria.isEmpty) return null;
    if (ruta.buses.isEmpty) return null;

    final rutaMax = ruta.trayectoria.length - 1;
    if (rutaMax <= 0) return null;

    final idx = _indiceMasCercano(ruta.trayectoria, puntoTocado);
    final progresoPunto = (idx / rutaMax) * 100;

    final tiempoVueltaSeg =
        (rutaMax * _separacionPromedioM) / _velocidadMs;

    var menor = double.infinity;
    for (final bus in ruta.buses) {
      final p = bus.progreso.toDouble();
      final delta = p < progresoPunto
          ? (progresoPunto - p) / 100
          : (100 - p + progresoPunto) / 100;
      final segundos = delta * tiempoVueltaSeg;
      if (segundos < menor) menor = segundos;
    }

    if (menor.isInfinite) return null;
    return _formatearSegundos(menor);
  }

  /// Encuentra la ruta visible cuyo punto mas cercano a [puntoTocado] sea
  /// el menor entre todas las rutas. Retorna null si ninguna ruta visible
  /// tiene trayectoria.
  Ruta? rutaVisibleMasCercana(LatLng puntoTocado) {
    Ruta? ganadora;
    var mejor = double.infinity;
    for (final ruta in _rutasPorId.values) {
      if (!isRutaVisible(ruta.id)) continue;
      if (ruta.trayectoria.isEmpty) continue;
      final idx = _indiceMasCercano(ruta.trayectoria, puntoTocado);
      final p = ruta.trayectoria[idx];
      final dLat = p.latitude - puntoTocado.latitude;
      final dLng = p.longitude - puntoTocado.longitude;
      final dist = math.sqrt(dLat * dLat + dLng * dLng);
      if (dist < mejor) {
        mejor = dist;
        ganadora = ruta;
      }
    }
    return ganadora;
  }

  static String _formatearSegundos(double segundos) {
    if (segundos >= 60) return '~${(segundos / 60).round()} min';
    return '~${segundos.round()}s';
  }

  Future<void> loadConfig() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final config = await getConfigUsecase();
      _rutasPorId
        ..clear()
        ..addEntries(config.map((r) => MapEntry(r.id, r)));
      _configLoaded = true;
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = 'Error inesperado al cargar configuracion: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    // Inicializa notificaciones y ubicacion en paralelo. Los fallos son
    // silenciosos: la app sigue funcionando sin alertas de cercania.
    unawaited(_iniciarFeaturesUbicacion());
  }

  Future<void> _iniciarFeaturesUbicacion() async {
    try {
      await notificationService.initialize();
    } catch (_) {
      // Sin notificaciones, pero la app continua.
    }

    try {
      final concedido = await locationService.requestPermission();
      if (!concedido) return;
      _ubicacionActiva = true;
      _posSub = locationService.positionStream().listen(
        _onUbicacionUsuario,
        onError: (_) {},
      );
    } catch (_) {
      // Permiso o servicio no disponible: manejo silencioso.
    }
  }

  void _onUbicacionUsuario(Position pos) {
    _ultimaPosicionUsuario = pos;
    _evaluarBusesCercanos(pos);
  }

  void _evaluarBusesCercanos(Position pos) {
    for (final ruta in _rutasPorId.values) {
      for (final bus in ruta.buses) {
        final distancia = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          bus.lat,
          bus.lng,
        );
        if (distancia <= _radioCercaniaMetros) {
          unawaited(
            notificationService.showBusNearbyNotification(
              ruta.nombre,
              bus.id,
              distancia,
            ),
          );
        }
      }
    }
  }

  bool get ubicacionActiva => _ubicacionActiva;
  Position? get ultimaPosicionUsuario => _ultimaPosicionUsuario;

  void startPolling() {
    _timer?.cancel();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _tick() async {
    try {
      final estado = await getRutasUsecase();
      _relojDisplay = estado.relojDisplay;
      _totalBuses = estado.totalBuses;

      for (final actualizada in estado.rutas) {
        final base = _rutasPorId[actualizada.id];
        if (base == null) {
          _rutasPorId[actualizada.id] = actualizada;
        } else {
          // Mapeo por id de la posicion previa de cada bus para inyectarla en
          // la nueva instancia (lastLat/lastLng) y permitir interpolacion.
          final previas = {for (final b in base.buses) b.id: b};
          final mergedBuses = actualizada.buses.map((nuevo) {
            final prev = previas[nuevo.id];
            final historial = <LatLng>[];
            if (prev != null) {
              historial.addAll(prev.historial);
              historial.add(LatLng(prev.lat, prev.lng));
              if (historial.length > Bus.historialMax) {
                historial.removeRange(
                    0, historial.length - Bus.historialMax);
              }
            }
            return Bus(
              id: nuevo.id,
              lat: nuevo.lat,
              lng: nuevo.lng,
              direccion: nuevo.direccion,
              progreso: nuevo.progreso,
              lastLat: prev?.lat ?? nuevo.lat,
              lastLng: prev?.lng ?? nuevo.lng,
              historial: List.unmodifiable(historial),
            );
          }).toList(growable: false);
          _rutasPorId[actualizada.id] = base.copyWith(buses: mergedBuses);
        }
      }
      _errorMessage = null;
      _tickCount++;
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = 'Error inesperado al actualizar buses: $e';
    } finally {
      notifyListeners();
    }
  }

  /// Lista plana de buses con su color asignado para pintarlos en el mapa.
  List<({Bus bus, String colorHex})> get busesConColor {
    final out = <({Bus bus, String colorHex})>[];
    for (final ruta in _rutasPorId.values) {
      for (final bus in ruta.buses) {
        out.add((bus: bus, colorHex: ruta.color));
      }
    }
    return out;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _posSub?.cancel();
    super.dispose();
  }
}
