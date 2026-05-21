import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/bus.dart';
import '../../domain/entities/ruta.dart';
import '../providers/rutas_provider.dart';
import '../widgets/arrival_tooltip.dart';
import '../widgets/bus_detail_sheet.dart';
import '../widgets/bus_marker.dart';
import '../widgets/clock_display.dart';
import '../widgets/ruta_legend.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  static const _tampicoCenter = LatLng(22.2833, -97.8667);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _moveAnim;
  int _lastTickSeen = -1;

  bool _modoConsulta = false;
  String? _consultaTiempo;
  String? _consultaRutaNombre;

  @override
  void initState() {
    super.initState();
    _moveAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _moveAnim.dispose();
    super.dispose();
  }

  /// Si el provider notifico un nuevo tick, reinicia la animacion para
  /// interpolar suavemente entre la posicion previa y la nueva.
  void _maybeRestartAnimation(int tickCount) {
    if (tickCount != _lastTickSeen) {
      _lastTickSeen = tickCount;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _moveAnim.forward(from: 0);
      });
    }
  }

  void _abrirDetalleBus(Bus bus, Ruta ruta) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => BusDetailSheet(bus: bus, ruta: ruta),
    );
  }

  void _toggleModoConsulta() {
    setState(() {
      _modoConsulta = !_modoConsulta;
      if (!_modoConsulta) {
        _consultaTiempo = null;
        _consultaRutaNombre = null;
      }
    });
  }

  void _onTapMapaConsulta(LatLng punto) {
    final provider = context.read<RutasProvider>();
    final ruta = provider.rutaVisibleMasCercana(punto);
    if (ruta == null) {
      setState(() {
        _consultaTiempo = null;
        _consultaRutaNombre = 'Sin rutas visibles';
      });
      return;
    }
    final tiempo = provider.calcularTiempoLlegada(punto, ruta.id);
    setState(() {
      _consultaTiempo = tiempo ?? 'Sin buses activos';
      _consultaRutaNombre = ruta.nombre;
    });
  }

  void _cerrarTooltip() {
    setState(() {
      _consultaTiempo = null;
      _consultaRutaNombre = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Consumer<RutasProvider>(
              builder: (context, provider, _) {
                _maybeRestartAnimation(provider.tickCount);

                final polylines = <Polyline>[
                  for (final ruta in provider.rutas)
                    if (ruta.trayectoria.isNotEmpty &&
                        provider.isRutaVisible(ruta.id))
                      Polyline(
                        points: ruta.trayectoria,
                        color: AppTheme.colorFromHex(
                          ruta.color,
                        ).withValues(alpha: 0.85),
                        strokeWidth: 4,
                      ),
                ];

                final estelas = <Polyline>[
                  for (final ruta in provider.rutas)
                    if (provider.isRutaVisible(ruta.id))
                      for (final bus in ruta.buses)
                        if (bus.historial.length >= 2)
                          Polyline(
                            points: [
                              ...bus.historial,
                              LatLng(bus.lat, bus.lng),
                            ],
                            color: AppTheme.colorFromHex(
                              ruta.color,
                            ).withValues(alpha: 0.5),
                            strokeWidth: 2.5,
                          ),
                ];

                return FlutterMap(
                  options: MapOptions(
                    initialCenter: MapScreen._tampicoCenter,
                    initialZoom: 13,
                    minZoom: 10,
                    maxZoom: 18,
                    onTap: _modoConsulta
                        ? (_, point) => _onTapMapaConsulta(point)
                        : null,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.flutter_rutastampico',
                      errorTileCallback: (tile, error, stackTrace) {
                        debugPrint('Tile load error ${tile.coords}: $error');
                      },
                    ),
                    PolylineLayer(polylines: polylines),
                    PolylineLayer(polylines: estelas),
                    AnimatedBuilder(
                      animation: _moveAnim,
                      builder: (context, _) {
                        final t = Curves.easeOut.transform(_moveAnim.value);
                        final markers = <Marker>[
                          for (final ruta in provider.rutas)
                            if (provider.isRutaVisible(ruta.id))
                              for (final bus in ruta.buses)
                                Marker(
                                  point: LatLng(
                                    lerpDouble(
                                          bus.effectiveLastLat,
                                          bus.lat,
                                          t,
                                        ) ??
                                        bus.lat,
                                    lerpDouble(
                                          bus.effectiveLastLng,
                                          bus.lng,
                                          t,
                                        ) ??
                                        bus.lng,
                                  ),
                                  width: 28,
                                  height: 28,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _abrirDetalleBus(bus, ruta),
                                    child: Center(
                                      child: BusMarker(
                                        color: AppTheme.colorFromHex(
                                          ruta.color,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ];
                        return MarkerLayer(markers: markers);
                      },
                    ),
                  ],
                );
              },
            ),
            const Positioned(top: 12, right: 12, child: ClockDisplay()),
            Positioned(top: 12, left: 12, child: _ErrorBanner()),
            if (_modoConsulta)
              Positioned(
                top: 80,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC0F172A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Toca el mapa para consultar el proximo bus',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            if (_consultaTiempo != null)
              Positioned(
                top: 130,
                left: 12,
                right: 12,
                child: Center(
                  child: ArrivalTooltip(
                    tiempo: _consultaTiempo!,
                    rutaNombre: _consultaRutaNombre,
                    onClose: _cerrarTooltip,
                  ),
                ),
              ),
            const Positioned(left: 0, right: 0, bottom: 0, child: RutaLegend()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleModoConsulta,
        backgroundColor: _modoConsulta ? const Color(0xFF2563EB) : Colors.white,
        foregroundColor: _modoConsulta ? Colors.white : const Color(0xFF1E293B),
        elevation: 4,
        tooltip: _modoConsulta
            ? 'Salir de modo consulta'
            : '¿Cuando llega mi bus?',
        child: Icon(_modoConsulta ? Icons.close : Icons.access_time),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<RutasProvider>(
      builder: (context, provider, _) {
        final msg = provider.errorMessage;
        if (msg == null) return const SizedBox.shrink();
        return Container(
          constraints: const BoxConstraints(maxWidth: 240),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  msg,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
