// ============================================================
//  Champ mot de passe avec bouton oeil (afficher / masquer)
// ============================================================
import 'package:flutter/material.dart';

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onSubmitted;
  final bool requis; // ajoute une validation "champ requis" (formulaire)

  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Mot de passe',
    this.onSubmitted,
    this.requis = false,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      onFieldSubmitted: widget.onSubmitted,
      validator: widget.requis
          ? (v) => (v == null || v.isEmpty) ? 'Champ requis' : null
          : null,
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _obscure = !_obscure),
          tooltip: _obscure ? 'Afficher' : 'Masquer',
        ),
      ),
    );
  }
}
