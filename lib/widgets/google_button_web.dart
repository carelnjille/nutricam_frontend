// ============================================================
//  Bouton Google - version web (bouton officiel rendu par Google)
// ============================================================
import 'package:flutter/material.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

// Sur le web, Google impose l'affichage de son propre bouton.
// Le clic est gere par Google ; onMobilePressed n'est pas utilise ici.
// On arrondit les bords en enveloppant le bouton dans un ClipRRect.
Widget googleButton(VoidCallback onMobilePressed) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: web.renderButton(),
  );
}
