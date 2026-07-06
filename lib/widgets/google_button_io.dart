// ============================================================
//  Bouton Google - version mobile / desktop (non web)
// ============================================================
import 'package:flutter/material.dart';

Widget googleButton(VoidCallback onMobilePressed) {
  // Un seul cadre : bouton borde bleu.
  return OutlinedButton.icon(
    onPressed: onMobilePressed,
    icon: const Icon(Icons.g_mobiledata, size: 30),
    label: const Text('Continuer avec Google'),
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF1E293B),
      side: const BorderSide(color: Color(0xFF0EA5E9), width: 2),
      padding: const EdgeInsets.symmetric(vertical: 14),
      minimumSize: const Size(double.infinity, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
