import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../providers/rutas_provider.dart';
import '../widgets/user_location_dot.dart';
import 'trip_planning_screen.dart';

class InicioScreen extends StatefulWidget {
  final int activationCount;

  const InicioScreen({super.key, this.activationCount = 0});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  final MapController _mapCtrl = MapController();
  bool _centeredOnUser = false;

  static const _tampicoCenter = LatLng(22.2833, -97.8667);

  @override
  void didUpdateWidget(InicioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activationCount != oldWidget.activationCount) {
      _centerOnUser();
    }
  }

  void _centerOnUser() {
    final pos = context.read<RutasProvider>().ultimaPosicionUsuario;
    if (pos != null) {
      _mapCtrl.move(LatLng(pos.latitude, pos.longitude), 15);
    }
  }

  @override
  void dispose() {
    _mapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Map — clean, only user location marker
          Consumer<RutasProvider>(
            builder: (context, provider, _) {
              final pos = provider.ultimaPosicionUsuario;

              // Center on user once the first fix arrives
              if (!_centeredOnUser && pos != null) {
                _centeredOnUser = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _mapCtrl.move(LatLng(pos.latitude, pos.longitude), 15);
                  }
                });
              }

              return FlutterMap(
                mapController: _mapCtrl,
                options: const MapOptions(
                  initialCenter: _tampicoCenter,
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
                  if (pos != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(pos.latitude, pos.longitude),
                          width: 28,
                          height: 28,
                          child: const UserLocationDot(),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),

          // Error banner
          Positioned(top: topPad + 12, left: 12, child: const _ErrorBanner()),

          // Bottom search sheet
          DraggableScrollableSheet(
            initialChildSize: 0.24,
            minChildSize: 0.10,
            maxChildSize: 0.70,
            snap: true,
            snapSizes: const [0.10, 0.24, 0.70],
            builder: (ctx, ctrl) => _BottomSheet(controller: ctrl),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Bottom search sheet
// ──────────────────────────────────────────────

class _BottomSheet extends StatelessWidget {
  final ScrollController controller;

  const _BottomSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: ListView(
        controller: controller,
        padding: EdgeInsets.zero,
        children: [
          _Handle(),
          // Tappable search bar → trip planning
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TripPlanningScreen()),
            ),
            child: const _SearchBar(),
          ),
          const Divider(),
          const _SectionHeader(title: 'RECIENTES'),
          const _PlaceRow(
            icon: Icons.history,
            title: 'Tampico Centro',
            subtitle: 'Zona histórica',
          ),
          const _PlaceRow(
            icon: Icons.history,
            title: 'Plaza del Buen Hogar',
            subtitle: 'Col. Altamira',
          ),
          const _PlaceRow(
            icon: Icons.history,
            title: 'Terminal Norte',
            subtitle: 'Av. Ejército Mexicano',
          ),
          const Divider(),
          const _SectionHeader(title: 'FAVORITOS'),
          const _PlaceRow(
            icon: Icons.home_outlined,
            title: 'Casa',
            subtitle: 'Hogar',
          ),
          const _PlaceRow(
            icon: Icons.work_outline,
            title: 'Trabajo',
            subtitle: 'Oficina',
          ),
          const _AgregarButton(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.hoverGray,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.chipGray,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          children: [
            SizedBox(width: 14),
            Icon(Icons.search, color: AppColors.mutedGray, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                '¿A dónde quieres ir?',
                style: TextStyle(color: AppColors.mutedGray, fontSize: 15),
              ),
            ),
            SizedBox(width: 14),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.mutedGray,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _PlaceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TripPlanningScreen(initialDestination: title),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.chipGray,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: AppColors.bodyGray),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedGray,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.north_west, size: 14, color: AppColors.mutedGray),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Agregar favorito button + sheet
// ──────────────────────────────────────────────

class _AgregarButton extends StatelessWidget {
  const _AgregarButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: OutlinedButton.icon(
        onPressed: () => _showAgregarSheet(context),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Agregar'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.black,
          side: const BorderSide(color: AppColors.hoverGray, width: 1),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  void _showAgregarSheet(BuildContext context) {
    showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AgregarFavoritoSheet(),
    ).then((nombre) {
      if (nombre != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$nombre añadido a favoritos'),
            backgroundColor: AppColors.black,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    });
  }
}

class _AgregarFavoritoSheet extends StatefulWidget {
  const _AgregarFavoritoSheet();

  @override
  State<_AgregarFavoritoSheet> createState() => _AgregarFavoritoSheetState();
}

class _AgregarFavoritoSheetState extends State<_AgregarFavoritoSheet> {
  final _nameCtrl = TextEditingController();
  int _selectedIcon = 0;

  static const _opciones = [
    (icon: Icons.home_outlined, label: 'Casa'),
    (icon: Icons.work_outline, label: 'Trabajo'),
    (icon: Icons.favorite_border, label: 'Favorito'),
    (icon: Icons.star_border, label: 'Otro'),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                const Text(
                  'Nuevo favorito',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Nombre del lugar',
                    hintStyle: TextStyle(color: AppColors.mutedGray),
                  ),
                  style: const TextStyle(fontSize: 15, color: AppColors.black),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _opciones.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedIcon = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedIcon == i
                                    ? AppColors.black
                                    : AppColors.chipGray,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _opciones[i].icon,
                                    size: 16,
                                    color: _selectedIcon == i
                                        ? AppColors.white
                                        : AppColors.bodyGray,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _opciones[i].label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _selectedIcon == i
                                          ? AppColors.white
                                          : AppColors.bodyGray,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    final nombre = _nameCtrl.text.trim().isEmpty
                        ? _opciones[_selectedIcon].label
                        : _nameCtrl.text.trim();
                    Navigator.of(context).pop(nombre);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.black,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Guardar',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Error banner overlay
// ──────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner();

  @override
  Widget build(BuildContext context) {
    return Consumer<RutasProvider>(
      builder: (context, provider, _) {
        final msg = provider.errorMessage;
        if (msg == null) return const SizedBox.shrink();
        return Container(
          constraints: const BoxConstraints(maxWidth: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.black,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, color: AppColors.white, size: 14),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  msg,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.white, fontSize: 11),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
