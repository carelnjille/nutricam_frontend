// ============================================================
//  Ecran de verification de l'email par code (6 chiffres)
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;
  final String? devCode; // code affiche en mode test (sans email reel)
  const VerifyEmailScreen({super.key, required this.email, this.devCode});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  String? _devCode;

  @override
  void initState() {
    super.initState();
    _devCode = widget.devCode;
    if (_devCode != null) _code.text = _devCode!;
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.trim().length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entre le code recu par email.')));
      return;
    }
    setState(() => _loading = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await context.read<AuthProvider>().verifyEmail(widget.email, _code.text.trim());
      messenger.showSnackBar(
          const SnackBar(content: Text('Email verifie avec succes !')));
      router.go('/profile');
    } catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text(ApiService.parseError(e)), backgroundColor: AppTheme.bad));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final code = await context.read<AuthProvider>().resendCode(widget.email);
      setState(() => _devCode = code);
      if (code != null) _code.text = code;
      messenger.showSnackBar(SnackBar(
          content: Text(code != null
              ? 'Nouveau code genere (mode test).'
              : 'Un nouveau code a ete envoye a ${widget.email}.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ApiService.parseError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
            onPressed: () => context.canPop() ? context.pop() : context.go('/home')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.mark_email_read_outlined, size: 64, color: AppTheme.primary),
              const SizedBox(height: 16),
              const Text('Verifie ton email',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                'Un code a 6 chiffres a ete envoye a\n${widget.email}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              // Bandeau mode test (affiche le code si pas d'email configure)
              if (_devCode != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppTheme.amber),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Mode test (aucun email configure). Ton code : $_devCode',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              TextField(
                controller: _code,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 8),
                maxLength: 6,
                decoration: const InputDecoration(
                  hintText: '••••••',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _verify,
                child: _loading
                    ? const SizedBox(
                        height: 22, width: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Verifier'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _resend,
                child: const Text('Je n\'ai pas recu de code - Renvoyer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
