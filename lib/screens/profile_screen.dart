// ============================================================
//  Ecran Profil (tableau de bord) - sections encadrees et colorees
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/analyse.dart';
import '../widgets/nutrient_bar.dart';
import '../widgets/stat_circle.dart';
import '../widgets/notification_bell.dart';
import '../widgets/history_tile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _stats;
  List<dynamic> _recent = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  Future<void> _loadAll() async {
    if (!context.read<AuthProvider>().isLoggedIn) return;
    setState(() => _loading = true);
    try {
      final stats = await ApiService.instance.dio.get('/users/stats');
      final analyses = await ApiService.instance.dio.get('/analyses/me');
      final all = (analyses.data['analyses'] as List?) ?? [];
      // On ne garde que les plats consommes, les 5 plus recents.
      final consumed = all.where((a) => a['consumed'] == true).take(5).toList();
      if (!mounted) return;
      setState(() {
        _stats = Map<String, dynamic>.from(stats.data);
        _recent = consumed;
      });
    } catch (_) {
      // on ignore : affichage partiel
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openAnalyse(Map<String, dynamic> json) {
    final user = context.read<AuthProvider>().user;
    context.push('/bilan', extra: analyseResultFromSaved(json, user));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // --- Cas non connecte ---
    if (!auth.isLoggedIn) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_circle, size: 80, color: AppTheme.accent),
                const SizedBox(height: 16),
                const Text('Connecte-toi pour suivre tes objectifs',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.push('/auth'),
                    child: const Text('Se connecter / S\'inscrire'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final user = auth.user!;
    final stats = _stats;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAll,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // --- En-tete ---
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Salut ${user.firstName} !!',
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                        const Text('Pret pour atteindre tes objectifs',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                  const NotificationBell(),
                  IconButton(
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (user.isAdmin)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/admin'),
                      icon: const Icon(Icons.admin_panel_settings),
                      label: const Text('Espace Administrateur'),
                    ),
                  ),
                ),

              if (_loading) const LinearProgressIndicator(),
              const SizedBox(height: 8),

              // --- Cadre superieur (etat + 3 cercles) ---
              GestureDetector(
                onTap: () => context.push('/goals'),
                child: _TopCard(stats: stats),
              ),
              const SizedBox(height: 16),

              // --- Section Nutriments ---
              _Section(
                title: 'Nutriments',
                icon: Icons.eco,
                color: const Color(0xFF22C55E),
                child: (stats != null && stats['nutrientBars'] != null)
                    ? Column(
                        children: (stats['nutrientBars'] as List).map((b) {
                          final bar = NutrientBar.fromJson(b);
                          final label = nutrientLabels[bar.nutrient] ?? bar.nutrient;
                          final unit = nutrientUnits[bar.nutrient] ?? 'g';
                          final trailing = bar.mode == 'limit'
                              ? 'sur ${bar.limit.toStringAsFixed(0)}'
                              : '${bar.percent}%';
                          return NutrientBarWidget(
                            label: label,
                            value: bar.value,
                            unit: unit,
                            percent: bar.percent,
                            trailingText: trailing,
                            color: nutrientColor(bar.nutrient),
                          );
                        }).toList(),
                      )
                    : const Text('Aucune donnee. Analyse un plat et coche "Je vais consommer".',
                        style: TextStyle(color: Colors.grey)),
              ),

              // --- Section Apport calorique ---
              _Section(
                title: 'Apport calorique',
                icon: Icons.local_fire_department,
                color: const Color(0xFFF97316),
                child: Center(
                  child: StatCircle(
                    percent: (stats?['calories']?['percent'] ?? 0).toDouble(),
                    centerValue: '${stats?['calories']?['consumed'] ?? 0}',
                    centerLabel: 'kcal sur ${stats?['calories']?['limit'] ?? 0}',
                    color: const Color(0xFFF97316),
                  ),
                ),
              ),

              // --- Section 7 derniers jours ---
              _Section(
                title: 'Derniers jours',
                icon: Icons.bar_chart,
                color: AppTheme.primary,
                child: SizedBox(height: 170, child: _WeekChart(stats: stats)),
              ),

              // --- Section Historique ---
              _Section(
                title: 'Historique',
                icon: Icons.history,
                color: const Color(0xFF0EA5E9),
                onTitleTap: () => context.push('/history'),
                child: _recent.isEmpty
                    ? const Text('Aucun plat consomme pour le moment.',
                        style: TextStyle(color: Colors.grey))
                    : Column(
                        children: _recent.map((a) {
                          final json = Map<String, dynamic>.from(a);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: HistoryTile(
                              analyse: json,
                              trackingStart: user.trackingStartDate,
                              onTap: () => _openAnalyse(json),
                            ),
                          );
                        }).toList(),
                      ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// Section encadree et coloree (titre + icone + contenu)
class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;
  final VoidCallback? onTitleTap; // si defini, le titre devient cliquable

  const _Section({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
    this.onTitleTap,
  });

  @override
  Widget build(BuildContext context) {
    final header = Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(title,
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.bold, color: color)),
        if (onTitleTap != null) ...[
          const Spacer(),
          Icon(Icons.arrow_forward_ios, color: color, size: 14),
        ],
      ],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          onTitleTap != null
              ? InkWell(onTap: onTitleTap, child: header)
              : header,
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _TopCard extends StatelessWidget {
  final Map<String, dynamic>? stats;
  const _TopCard({this.stats});

  @override
  Widget build(BuildContext context) {
    final days = stats?['daysTracked'] ?? 1;
    final kcal = stats?['totalCalories'] ?? 0;
    final global = stats?['globalGoalPercent'] ?? 0;
    final state = stats?['dietState'] ?? 'A jour';
    final desc = stats?['dietDescription'] ?? 'Continue comme ca !';
    final progress = stats?['progressState'] as String?;
    final stateColor = AppTheme.stateColor(progress);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        // Degrade doux et immersif selon l'etat d'avancement
        gradient: AppTheme.stateGradient(progress),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: stateColor.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            children: [
              // Chaque rond a une couleur vive contrastee (blanc + accent)
              _MiniCircle(value: '$days', label: 'Jours', accent: AppTheme.secondary),
              const SizedBox(height: 8),
              Row(
                children: [
                  _MiniCircle(value: '$kcal', label: 'kcal', accent: AppTheme.amber),
                  const SizedBox(width: 8),
                  _MiniCircle(value: '$global%', label: 'Objectifs', accent: AppTheme.info),
                ],
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(state,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(color: Colors.black26, blurRadius: 4)])),
                const SizedBox(height: 4),
                Text(desc,
                    textAlign: TextAlign.end,
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Mes objectifs',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      Icon(Icons.chevron_right, color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCircle extends StatelessWidget {
  final String value;
  final String label;
  final Color accent;
  const _MiniCircle({required this.value, required this.label, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: accent, width: 3),
        boxShadow: [
          BoxShadow(color: accent.withValues(alpha: 0.4), blurRadius: 8),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value,
              style: TextStyle(
                  color: accent, fontWeight: FontWeight.bold, fontSize: 14)),
          Text(label, style: TextStyle(color: accent.withValues(alpha: 0.8), fontSize: 9)),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  final Map<String, dynamic>? stats;
  const _WeekChart({this.stats});

  @override
  Widget build(BuildContext context) {
    final days = (stats?['last7Days'] as List?) ?? [];
    if (days.isEmpty) {
      return const Center(child: Text('Pas encore de donnees.'));
    }

    return BarChart(
      BarChartData(
        maxY: 100,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) {
                final i = value.toInt();
                if (i < 0 || i >= days.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(days[i]['label'] ?? '',
                      style: const TextStyle(fontSize: 9)),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(days.length, (i) {
          final percent = (days[i]['percent'] ?? 0).toDouble();
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: percent,
                color: AppTheme.primary,
                width: 16,
                borderRadius: BorderRadius.circular(6),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: 100,
                  color: AppTheme.barBackground,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
