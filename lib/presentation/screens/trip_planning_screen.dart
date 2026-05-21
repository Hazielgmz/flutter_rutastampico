import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'route_selection_screen.dart';

class TripPlanningScreen extends StatefulWidget {
  final String? initialDestination;

  const TripPlanningScreen({super.key, this.initialDestination});

  @override
  State<TripPlanningScreen> createState() => _TripPlanningScreenState();
}

class _TripPlanningScreenState extends State<TripPlanningScreen> {
  late final TextEditingController _destCtrl;
  final FocusNode _destFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _destCtrl =
        TextEditingController(text: widget.initialDestination ?? '');
    _destCtrl.addListener(() => setState(() {}));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialDestination != null) {
        _buscar();
      } else {
        _destFocus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _destCtrl.dispose();
    _destFocus.dispose();
    super.dispose();
  }

  void _buscar() {
    final dest = _destCtrl.text.trim();
    if (dest.isEmpty) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => RouteSelectionScreen(destination: dest)),
    );
  }

  void _selectSuggestion(String dest) {
    _destCtrl.text = dest;
    _buscar();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Black header ──────────────────────────────
          Container(
            color: AppColors.black,
            padding: EdgeInsets.fromLTRB(16, topPad + 16, 16, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: AppColors.white,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Planifica tu viaje',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),

          // ── White content area — overlaps header by 24 px ──
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                color: AppColors.white,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Location inputs card
                        _LocationInputCard(
                          destCtrl: _destCtrl,
                          destFocus: _destFocus,
                          onSearch: _buscar,
                        ),
                        const SizedBox(height: 16),

                        // Saved places button
                        _SavedPlacesButton(
                          onTap: () => _selectSuggestion('Casa'),
                        ),
                        const SizedBox(height: 16),

                        // Recientes
                        _RecentesSection(
                          onSelect: _selectSuggestion,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Location inputs card
// ──────────────────────────────────────────────

class _LocationInputCard extends StatelessWidget {
  final TextEditingController destCtrl;
  final FocusNode destFocus;
  final VoidCallback onSearch;

  const _LocationInputCard({
    required this.destCtrl,
    required this.destFocus,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Connector column ──
            SizedBox(
              width: 20,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Origin dot (circle)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: const Color(0xFFCFC4C5), width: 2),
                    ),
                  ),
                  // Connector line
                  Expanded(
                    child: Container(
                      width: 2,
                      margin:
                          const EdgeInsets.symmetric(vertical: 4),
                      color: const Color(0xFFCFC4C5),
                    ),
                  ),
                  // Destination dot (square)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // ── Input fields ──
            Expanded(
              child: Column(
                children: [
                  // Origin (read-only)
                  Container(
                    height: 48,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F3F3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.centerLeft,
                    child: const Text(
                      'Mi ubicación actual',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.bodyGray,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Destination (editable)
                  Container(
                    height: 48,
                    padding: const EdgeInsets.only(left: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEEEE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: destCtrl,
                            focusNode: destFocus,
                            onSubmitted: (_) => onSearch(),
                            textInputAction: TextInputAction.search,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.black,
                            ),
                            decoration: const InputDecoration(
                              hintText: '¿A dónde quieres ir?',
                              hintStyle: TextStyle(
                                color: AppColors.mutedGray,
                                fontSize: 15,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (destCtrl.text.isNotEmpty)
                          GestureDetector(
                            onTap: destCtrl.clear,
                            child: const Padding(
                              padding:
                                  EdgeInsets.symmetric(horizontal: 12),
                              child: Icon(
                                Icons.close,
                                size: 18,
                                color: AppColors.mutedGray,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Saved places button
// ──────────────────────────────────────────────

class _SavedPlacesButton extends StatelessWidget {
  final VoidCallback onTap;

  const _SavedPlacesButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.chipGray,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.star,
                  color: AppColors.black,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Lugares guardados',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Recientes section
// ──────────────────────────────────────────────

class _RecentesSection extends StatelessWidget {
  final ValueChanged<String> onSelect;

  const _RecentesSection({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'RECIENTES',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.mutedGray,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _RecentRow(
                title: 'Altama City Center',
                subtitle: 'Av. Ejército Mexicano 706',
                distance: '3.2 km',
                isFirst: true,
                isLast: false,
                onTap: () => onSelect('Altama City Center'),
              ),
              const Divider(height: 1, indent: 72),
              _RecentRow(
                title: 'Laguna del Carpintero',
                subtitle: 'Bulevar Fidel Velázquez',
                distance: '1.5 km',
                isFirst: false,
                isLast: false,
                onTap: () => onSelect('Laguna del Carpintero'),
              ),
              const Divider(height: 1, indent: 72),
              _RecentRow(
                title: 'Terminal Norte',
                subtitle: 'Av. Ejército Mexicano',
                distance: '4.1 km',
                isFirst: false,
                isLast: true,
                onTap: () => onSelect('Terminal Norte'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecentRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String distance;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  const _RecentRow({
    required this.title,
    required this.subtitle,
    required this.distance,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(8) : Radius.zero,
      bottom: isLast ? const Radius.circular(8) : Radius.zero,
    );

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.chipGray,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.history,
                  color: AppColors.bodyGray,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedGray,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                distance,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
