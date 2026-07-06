// ============================================================
//  Toast global affiche en HAUT de l'ecran (overlay)
//  Utilise notamment pour signaler l'absence de connexion internet.
// ============================================================
import 'dart:async';
import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../router/app_router.dart';

class AppToast {
  static bool _visible = false;

  /// Affiche un toast en haut de l'ecran (auto-disparait).
  static void show(String message, {IconData icon = Icons.wifi_off, Color? color}) {
    final overlay = rootNavigatorKey.currentState?.overlay;
    if (overlay == null || _visible) return;
    _visible = true;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 12,
        left: 16,
        right: 16,
        child: _ToastCard(message: message, icon: icon, color: color ?? AppTheme.bad),
      ),
    );

    overlay.insert(entry);
    Timer(const Duration(seconds: 3), () {
      entry.remove();
      _visible = false;
    });
  }

  /// Raccourci : message standard "pas de connexion internet".
  static void offline() {
    show('Connexion Internet indisponible. Veuillez vous connecter a internet.');
  }
}

class _ToastCard extends StatefulWidget {
  final String message;
  final IconData icon;
  final Color color;
  const _ToastCard({required this.message, required this.icon, required this.color});

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 300))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
    return SlideTransition(
      position: slide,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(widget.icon, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(widget.message,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
