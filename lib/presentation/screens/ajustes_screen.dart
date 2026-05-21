import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class AjustesScreen extends StatelessWidget {
  const AjustesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Text(
                'Ajustes',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: AppColors.black,
                ),
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: const [
                  _SettingRow(icon: Icons.person_outline, title: 'Cuenta'),
                  Divider(indent: 56, endIndent: 0),
                  _SettingRow(
                      icon: Icons.notifications_outlined,
                      title: 'Notificaciones'),
                  Divider(indent: 56, endIndent: 0),
                  _SettingRow(icon: Icons.lock_outline, title: 'Privacidad'),
                  Divider(),
                  _SettingRow(icon: Icons.help_outline, title: 'Ayuda'),
                  Divider(indent: 56, endIndent: 0),
                  _SettingRow(icon: Icons.info_outline, title: 'Acerca de'),
                  Divider(),
                  _AppVersion(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SettingRow({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Icon(icon, size: 22, color: AppColors.black),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.mutedGray, size: 20),
          ],
        ),
      ),
    );
  }
}

class _AppVersion extends StatelessWidget {
  const _AppVersion();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        'Tampico Movilidad v0.1.0',
        style: TextStyle(fontSize: 12, color: AppColors.mutedGray),
      ),
    );
  }
}
