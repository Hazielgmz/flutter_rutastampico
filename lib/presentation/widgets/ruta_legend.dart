import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../providers/rutas_provider.dart';

class RutaLegend extends StatelessWidget {
  const RutaLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<RutasProvider>(
      builder: (context, provider, _) {
        final rutas = provider.rutas;
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            boxShadow: [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 12,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: rutas.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final r = rutas[i];
                final visible = provider.isRutaVisible(r.id);
                return GestureDetector(
                  onTap: () => provider.toggleRuta(r.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: visible ? AppColors.black : AppColors.chipGray,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: visible
                                ? AppColors.white
                                : AppTheme.colorFromHex(r.color),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          r.nombre,
                          style: TextStyle(
                            color:
                                visible ? AppColors.white : AppColors.bodyGray,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
