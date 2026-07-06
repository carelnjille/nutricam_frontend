// ============================================================
//  Ecran Parametres
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';
import '../widgets/password_field.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Parametres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(
            context,
            icon: Icons.person_outline,
            title: 'Modifier mes informations',
            onTap: () => _showEditInfo(context),
          ),
          _tile(
            context,
            icon: Icons.language,
            title: 'Langues',
            onTap: () => _showLanguages(context),
          ),
          // Theme
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined, color: AppTheme.primary),
            title: const Text('Theme sombre'),
            value: themeProvider.isDark,
            onChanged: (v) => themeProvider.toggle(v),
          ),
          _tile(
            context,
            icon: Icons.badge_outlined,
            title: 'Demande de statut${user?.statusRequest == 'pending' ? ' (en attente)' : ''}',
            onTap: () => _showStatusRequest(context),
          ),
          _tile(
            context,
            icon: Icons.help_outline,
            title: 'Aide',
            onTap: () => _showHelp(context),
          ),
          const Divider(height: 32),
          _tile(
            context,
            icon: Icons.logout,
            title: 'Deconnexion',
            color: AppTheme.bad,
            onTap: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) context.go('/home');
            },
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context,
      {required IconData icon,
      required String title,
      required VoidCallback onTap,
      Color? color}) {
    return Card(
      elevation: 0,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(icon, color: color ?? AppTheme.primary),
        title: Text(title, style: TextStyle(color: color)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _showLanguages(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: const Text('Francais'), onTap: () => Navigator.pop(context)),
            ListTile(title: const Text('Anglais'), onTap: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Aide'),
        content: const Text(
            'CalSanta t\'aide a suivre ton alimentation au restaurant Santa Lucia.\n\n'
            '1. Parcours les plats sur l\'accueil.\n'
            '2. Analyse une photo avec le bouton +.\n'
            '3. Suis tes objectifs depuis ton profil.\n\n'
            'Contact : support@santalucia.cm'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('Compris')),
        ],
      ),
    );
  }

  void _showStatusRequest(BuildContext context) {
    String selected = 'personnel';
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Demande de statut'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioGroup<String>(
                groupValue: selected,
                onChanged: (v) => setState(() => selected = v!),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<String>(
                      value: 'personnel',
                      title: Text('Personnel'),
                    ),
                    RadioListTile<String>(
                      value: 'admin',
                      title: Text('Administrateur'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Bouton ample : le texte tient bien dedans.
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.send),
                  label: const Text('Soumettre'),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(dialogContext);
                    Navigator.pop(dialogContext);
                    try {
                      await ApiService.instance.dio.post('/users/status-request',
                          data: {'requestedStatus': selected});
                      messenger.showSnackBar(
                          const SnackBar(content: Text('Demande envoyee')));
                    } catch (e) {
                      messenger.showSnackBar(
                          SnackBar(content: Text(ApiService.parseError(e))));
                    }
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Annuler')),
          ],
        ),
      ),
    );
  }

  void _showEditInfo(BuildContext context) {
    final auth = context.read<AuthProvider>();
    // Si l'utilisateur n'est pas connecte, on l'envoie vers la connexion.
    if (auth.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connecte-toi d\'abord pour modifier tes informations.')),
      );
      context.push('/auth');
      return;
    }
    final user = auth.user!;
    final firstName = TextEditingController(text: user.firstName);
    final lastName = TextEditingController(text: user.lastName);
    final email = TextEditingController(text: user.email);
    final password = TextEditingController();
    final age = TextEditingController(text: user.age?.toString() ?? '');
    final height = TextEditingController(text: user.height?.toStringAsFixed(0) ?? '');
    final weight = TextEditingController(text: user.weight?.toStringAsFixed(0) ?? '');
    String gender = user.gender ?? 'male';
    String activity = user.activityLevel ?? 'moderate';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: Text('Modifier mes informations',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 16),

                // ---- Section 1 : Informations personnelles ----
                _sectionHeader('Informations personnelles', Icons.person_outline, AppTheme.primary),
                const SizedBox(height: 10),
                TextField(controller: firstName, decoration: const InputDecoration(labelText: 'Prenom')),
                const SizedBox(height: 10),
                TextField(controller: lastName, decoration: const InputDecoration(labelText: 'Nom')),
                const SizedBox(height: 10),
                TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 10),
                PasswordField(controller: password, label: 'Nouveau mot de passe (optionnel)'),

                const SizedBox(height: 20),
                // ---- Section 2 : Donnees physiologiques ----
                _sectionHeader('Donnees physiologiques', Icons.monitor_heart_outlined, AppTheme.info),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: age,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: height,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Taille (cm)'),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                TextField(
                  controller: weight,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Poids (kg)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: gender,
                  decoration: const InputDecoration(labelText: 'Sexe'),
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('Homme')),
                    DropdownMenuItem(value: 'female', child: Text('Femme')),
                    DropdownMenuItem(value: 'other', child: Text('Autre')),
                  ],
                  onChanged: (v) => setSheet(() => gender = v!),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: activity,
                  decoration: const InputDecoration(labelText: 'Niveau d\'activite'),
                  items: const [
                    DropdownMenuItem(value: 'sedentary', child: Text('Sedentaire')),
                    DropdownMenuItem(value: 'light', child: Text('Leger')),
                    DropdownMenuItem(value: 'moderate', child: Text('Modere')),
                    DropdownMenuItem(value: 'intense', child: Text('Intense')),
                  ],
                  onChanged: (v) => setSheet(() => activity = v!),
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(sheetContext);
                      final navigator = Navigator.of(sheetContext);
                      try {
                        final res = await ApiService.instance.dio.put('/users/profile', data: {
                          'firstName': firstName.text.trim(),
                          'lastName': lastName.text.trim(),
                          'email': email.text.trim(),
                          if (password.text.isNotEmpty) 'password': password.text,
                          if (age.text.isNotEmpty) 'age': int.tryParse(age.text),
                          if (height.text.isNotEmpty) 'height': double.tryParse(height.text),
                          if (weight.text.isNotEmpty) 'weight': double.tryParse(weight.text),
                          'gender': gender,
                          'activityLevel': activity,
                        });
                        await auth.setUser(res.data['user']);
                        navigator.pop();
                        messenger.showSnackBar(
                            const SnackBar(content: Text('Informations mises a jour')));
                      } catch (e) {
                        messenger.showSnackBar(
                            SnackBar(content: Text(ApiService.parseError(e))));
                      }
                    },
                    child: const Text('Enregistrer'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // En-tete de section colore
  Widget _sectionHeader(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }
}
