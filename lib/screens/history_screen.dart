// ============================================================
//  Ecran Historique : tous les plats consommes depuis le debut
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import '../models/analyse.dart';
import '../widgets/history_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> _analyses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.instance.dio.get('/analyses/me');
      setState(() {
        _analyses = (res.data['analyses'] as List?) ?? [];
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  void _openAnalyse(Map<String, dynamic> json) {
    final user = context.read<AuthProvider>().user;
    final result = analyseResultFromSaved(json, user);
    context.push('/bilan', extra: result);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(title: const Text('Historique des plats')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _analyses.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Aucun plat analyse pour le moment.\nFais ta premiere analyse depuis le bouton central.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _analyses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final a = Map<String, dynamic>.from(_analyses[i]);
                    return HistoryTile(
                      analyse: a,
                      trackingStart: user?.trackingStartDate,
                      onTap: () => _openAnalyse(a),
                    );
                  },
                ),
    );
  }
}
