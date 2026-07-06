// ============================================================
//  Ecran Connexion / Inscription
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/google_button.dart';
import '../widgets/password_field.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  final _formKey = GlobalKey<FormState>();

  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  String _gender = 'male';
  String _activity = 'moderate';

  // Connexion Google (clientId web fourni via le meta tag de web/index.html)
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: const ['email', 'profile']);

  @override
  void initState() {
    super.initState();
    // On ecoute les changements de connexion Google.
    _googleSignIn.onCurrentUserChanged.listen(_onGoogleUser);
    // Tentative de reconnexion silencieuse (et affichage du bouton web).
    _googleSignIn.signInSilently();
  }

  Future<void> _onGoogleUser(GoogleSignInAccount? account) async {
    if (account == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final auth = context.read<AuthProvider>();
    try {
      final googleAuth = await account.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        messenger.showSnackBar(const SnackBar(
            content: Text('Connexion Google : jeton introuvable.')));
        return;
      }
      await auth.googleLogin(idToken);
      router.go('/profile');
    } catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text(ApiService.parseError(e)), backgroundColor: AppTheme.bad));
    }
  }

  // Declenche la connexion Google sur mobile (le web utilise son propre bouton).
  Future<void> _googleMobileSignIn() async {
    try {
      await _googleSignIn.signIn();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ApiService.parseError(e))));
      }
    }
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final router = GoRouter.of(context);
    try {
      if (_isLogin) {
        await auth.login(_email.text.trim(), _password.text);
        if (mounted) router.go('/profile');
      } else {
        final res = await auth.register({
          'firstName': _firstName.text.trim(),
          'lastName': _lastName.text.trim(),
          'email': _email.text.trim(),
          'password': _password.text,
          if (_age.text.isNotEmpty) 'age': int.tryParse(_age.text),
          if (_height.text.isNotEmpty) 'height': double.tryParse(_height.text),
          if (_weight.text.isNotEmpty) 'weight': double.tryParse(_weight.text),
          'gender': _gender,
          'activityLevel': _activity,
        });
        // Apres inscription : ecran de verification de l'email par code.
        if (mounted) {
          router.go('/verify-email', extra: {
            'email': _email.text.trim(),
            'devCode': res['devCode']?.toString(),
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ApiService.parseError(e)), backgroundColor: AppTheme.bad),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
            onPressed: () => context.canPop() ? context.pop() : context.go('/home')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.restaurant_menu, size: 56, color: AppTheme.primary),
                const SizedBox(height: 8),
                Text(
                  _isLogin ? 'Bon retour !' : 'Bienvenue sur CalSanta',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                // --- Bouton Google (officiel sur web, classique sur mobile) ---
                Center(child: googleButton(_googleMobileSignIn)),
                const SizedBox(height: 16),
                const Row(children: [
                  Expanded(child: Divider()),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('ou')),
                  Expanded(child: Divider()),
                ]),
                const SizedBox(height: 16),

                // --- Champs inscription uniquement ---
                if (!_isLogin) ...[
                  _field(_firstName, 'Prenom', requis: true),
                  _field(_lastName, 'Nom', requis: true),
                ],
                _field(_email, 'Email',
                    requis: true, keyboard: TextInputType.emailAddress),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PasswordField(controller: _password, requis: true),
                ),

                if (!_isLogin) ...[
                  Row(children: [
                    Expanded(child: _field(_age, 'Age', keyboard: TextInputType.number)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _field(_height, 'Taille (cm)',
                            keyboard: TextInputType.number)),
                  ]),
                  _field(_weight, 'Poids (kg)', keyboard: TextInputType.number),
                  _dropdown('Sexe', _gender, {
                    'male': 'Homme',
                    'female': 'Femme',
                    'other': 'Autre',
                  }, (v) => setState(() => _gender = v!)),
                  _dropdown('Niveau d\'activite', _activity, {
                    'sedentary': 'Sedentaire',
                    'light': 'Leger',
                    'moderate': 'Modere',
                    'intense': 'Intense',
                  }, (v) => setState(() => _activity = v!)),
                ],

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: auth.loading ? null : _submit,
                  child: auth.loading
                      ? const SizedBox(
                          height: 22, width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(_isLogin ? 'Se connecter' : 'Creer mon compte'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => _isLogin = !_isLogin),
                  child: Text(_isLogin
                      ? "Pas encore de compte ? S'inscrire"
                      : 'Deja un compte ? Se connecter'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    bool requis = false,
    bool obscure = false,
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        obscureText: obscure,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label),
        validator: requis
            ? (v) => (v == null || v.isEmpty) ? 'Champ requis' : null
            : null,
      ),
    );
  }

  Widget _dropdown(
    String label,
    String value,
    Map<String, String> options,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: options.entries
            .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
