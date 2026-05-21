import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/rutas_provider.dart';
import '../widgets/ruta_card.dart';
import 'map_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rutas Tampico',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Consumer<RutasProvider>(
            builder: (context, provider, _) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0x33FFFFFF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      provider.relojDisplay,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<RutasProvider>(
        builder: (context, provider, _) {
          final rutas = provider.rutas;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.directions_bus,
                        size: 16, color: Color(0xFF2563EB)),
                    label: Text(
                      '${provider.totalBuses} buses activos',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    backgroundColor: const Color(0xFFE0E7FF),
                    side: BorderSide.none,
                  ),
                  Chip(
                    avatar: const Icon(Icons.alt_route,
                        size: 16, color: Color(0xFF059669)),
                    label: Text(
                      '${rutas.length} rutas operando',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    backgroundColor: const Color(0xFFD1FAE5),
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final r in rutas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RutaCard(
                    ruta: r,
                    busesActivos: r.buses.length,
                  ),
                ),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const MapScreen()),
          );
        },
        icon: const Icon(Icons.map),
        label: const Text('Ver en mapa'),
      ),
    );
  }
}
