// ============================================================
//  Bouton Google adaptatif (web vs mobile) via import conditionnel.
//  - Web   : affiche le bouton officiel rendu par Google (GIS).
//  - Mobile: affiche un bouton classique qui declenche signIn().
// ============================================================
import 'package:flutter/material.dart';
import 'google_button_io.dart'
    if (dart.library.html) 'google_button_web.dart' as impl;

/// Bouton Google (un seul cadre) pour se connecter OU s'inscrire.
/// [onMobilePressed] n'est utilise que sur mobile (le web gere son propre clic).
Widget googleButton(VoidCallback onMobilePressed) {
  return Center(child: impl.googleButton(onMobilePressed));
}
