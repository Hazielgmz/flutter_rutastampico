import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/bus.dart';
import '../../domain/entities/ruta.dart';

class BusDetailSheet extends StatelessWidget {
  final Bus bus;
  final Ruta ruta;

  const BusDetailSheet({super.key, required this.bus, required this.ruta});

  static const double _velocidadMs = 50000 / 3600;
  static const double _separacionPromedioM = 30;

  String get _tiempoEstimado {
    final puntos = ruta.trayectoria.length;
    if (puntos == 0) return '--';
    final longitudTotalM = puntos * _separacionPromedioM;
    final restanteM = longitudTotalM * (1 - bus.progreso / 100);
    final segundos = restanteM / _velocidadMs;
    if (segundos >= 60) return '~${(segundos / 60).round()} min';
    return '~${segundos.round()}s';
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.colorFromHex(ruta.color);
    final esIda = bus.direccion.toLowerCase() == 'ida';

    return Container(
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
              // Header
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.directions_bus,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ruta.nombre,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.black,
                          ),
                        ),
                        Text(
                          'Bus #${bus.id}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.mutedGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (bus.progreso / 100).clamp(0.0, 1.0),
                  backgroundColor: AppColors.chipGray,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${bus.progreso}% del recorrido completado',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.mutedGray),
              ),
              const SizedBox(height: 16),
              // Data cells
              Row(
                children: [
                  Expanded(
                    child: _DataCell(
                      icon: esIda ? Icons.arrow_forward : Icons.arrow_back,
                      label: 'Dirección',
                      value: bus.direccion,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DataCell(
                      icon: Icons.timer_outlined,
                      label: 'Llegada estimada',
                      value: _tiempoEstimado,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DataCell({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.chipGray,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.bodyGray),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.mutedGray,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
