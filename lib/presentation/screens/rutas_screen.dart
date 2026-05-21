import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/ruta.dart';
import '../providers/rutas_provider.dart';
import 'ruta_detalle_screen.dart';

class RutasScreen extends StatefulWidget {
  const RutasScreen({super.key});

  @override
  State<RutasScreen> createState() => _RutasScreenState();
}

class _RutasScreenState extends State<RutasScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: const Text(
                'Rutas',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: AppColors.black,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: TextField(
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
                decoration: const InputDecoration(
                  hintText: 'Buscar ruta...',
                  prefixIcon:
                      Icon(Icons.search, color: AppColors.mutedGray, size: 20),
                  hintStyle:
                      TextStyle(color: AppColors.mutedGray, fontSize: 14),
                ),
                style: const TextStyle(fontSize: 14, color: AppColors.black),
              ),
            ),
            const Divider(),
            Expanded(
              child: Consumer<RutasProvider>(
                builder: (context, provider, _) {
                  final rutas = provider.rutas
                      .where((r) =>
                          _query.isEmpty ||
                          r.nombre.toLowerCase().contains(_query))
                      .toList();

                  if (rutas.isEmpty) {
                    return const Center(
                      child: Text(
                        'Sin resultados',
                        style: TextStyle(
                            color: AppColors.mutedGray, fontSize: 14),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: rutas.length,
                    separatorBuilder: (_, _) =>
                        const Divider(indent: 72, endIndent: 0),
                    itemBuilder: (_, i) => _RutaRow(
                      ruta: rutas[i],
                      busCount: rutas[i].buses.length,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RutaRow extends StatelessWidget {
  final Ruta ruta;
  final int busCount;

  const _RutaRow({required this.ruta, required this.busCount});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.colorFromHex(ruta.color);

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => RutaDetalleScreen(ruta: ruta)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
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
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ruta.nombre,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Cada ${ruta.intervalo} min  ·  $busCount buses',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedGray,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.mutedGray,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
