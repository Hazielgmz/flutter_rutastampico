import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/bus.dart';
import '../../domain/entities/ruta.dart';
import '../providers/rutas_provider.dart';
import '../widgets/bus_detail_sheet.dart';
import '../widgets/bus_marker.dart';
import '../widgets/user_location_dot.dart';

class RutaDetalleScreen extends StatefulWidget {
  final Ruta ruta;

  const RutaDetalleScreen({super.key, required this.ruta});

  @override
  State<RutaDetalleScreen> createState() => _RutaDetalleScreenState();
}

class _RutaDetalleScreenState extends State<RutaDetalleScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _moveAnim;
  RutasProvider? _observedProvider;
  int _lastTickSeen = -1;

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.read<RutasProvider>();
    if (provider != _observedProvider) {
      _observedProvider?.removeListener(_onTick);
      _observedProvider = provider;
      provider.addListener(_onTick);
    }
  }

  void _onTick() {
    final provider = _observedProvider;
    if (provider == null) return;
    if (provider.tickCount != _lastTickSeen) {
      _lastTickSeen = provider.tickCount;
      _moveAnim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _observedProvider?.removeListener(_onTick);
    _moveAnim.dispose();
    super.dispose();
  }

  void _abrirDetalleBus(Bus bus, Ruta ruta) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: false,
      backgroundColor: Colors.transparent,
      builder: (_) => BusDetailSheet(bus: bus, ruta: ruta),
    );
  }

  LatLng _centerOfRoute(Ruta ruta) {
    if (ruta.trayectoria.isEmpty) return const LatLng(22.2833, -97.8667);
    return ruta.trayectoria[ruta.trayectoria.length ~/ 2];
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Consumer<RutasProvider>(
            builder: (context, provider, _) {
              final ruta = provider.rutas.firstWhere(
                (r) => r.id == widget.ruta.id,
                orElse: () => widget.ruta,
              );
              final color = AppTheme.colorFromHex(ruta.color);
              final center = _centerOfRoute(ruta);
              final userPos = provider.ultimaPosicionUsuario;

              return FlutterMap(
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 14,
                  minZoom: 10,
                  maxZoom: 18,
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
                  if (ruta.trayectoria.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: ruta.trayectoria,
                          color: color.withValues(alpha: 0.9),
                          strokeWidth: 5,
                        ),
                      ],
                    ),
                  // User location dot
                  if (userPos != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(userPos.latitude, userPos.longitude),
                          width: 28,
                          height: 28,
                          child: const UserLocationDot(),
                        ),
                      ],
                    ),
                  AnimatedBuilder(
                    animation: _moveAnim,
                    builder: (ctx, _) {
                      final t = Curves.easeOut.transform(_moveAnim.value);
                      final markers = <Marker>[
                        for (final bus in ruta.buses)
                          Marker(
                            point: LatLng(
                              lerpDouble(bus.effectiveLastLat, bus.lat, t) ??
                                  bus.lat,
                              lerpDouble(bus.effectiveLastLng, bus.lng, t) ??
                                  bus.lng,
                            ),
                            width: 28,
                            height: 28,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _abrirDetalleBus(bus, ruta),
                              child: Center(child: BusMarker(color: color)),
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
          // Back button
          Positioned(
            top: topPad + 12,
            left: 12,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x29000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back,
                  size: 20,
                  color: AppColors.black,
                ),
              ),
            ),
          ),
          // Bottom info card
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _InfoCard(rutaId: widget.ruta.id),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final int rutaId;

  const _InfoCard({required this.rutaId});

  @override
  Widget build(BuildContext context) {
    return Consumer<RutasProvider>(
      builder: (context, provider, _) {
        final ruta = provider.rutas.firstWhere(
          (r) => r.id == rutaId,
          orElse: () => provider.rutas.first,
        );
        final color = AppTheme.colorFromHex(ruta.color);

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 16,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.hoverGray,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.directions_bus,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              ruta.nombre,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.black,
                              ),
                            ),
                            Text(
                              'Cada ${ruta.intervalo} min',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.mutedGray,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.black,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${ruta.buses.length} buses',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
