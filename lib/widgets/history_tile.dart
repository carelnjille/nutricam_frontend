// ============================================================
//  Ligne d'historique : badge "Jour X" + mini photo + nom + decision
// ============================================================
import 'package:flutter/material.dart';
import '../config/theme.dart';

class HistoryTile extends StatelessWidget {
  final Map<String, dynamic> analyse;
  final DateTime? trackingStart;
  final VoidCallback onTap;

  const HistoryTile({
    super.key,
    required this.analyse,
    required this.trackingStart,
    required this.onTap,
  });

  // Numero du jour du programme pour cette analyse.
  int _dayNumber() {
    if (trackingStart == null) return 1;
    final created = DateTime.tryParse(analyse['createdAt']?.toString() ?? '');
    if (created == null) return 1;
    final start = DateTime(trackingStart!.year, trackingStart!.month, trackingStart!.day);
    final day = DateTime(created.year, created.month, created.day);
    return day.difference(start).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
    final name = (analyse['detectedName'] ?? '').toString().isNotEmpty
        ? analyse['detectedName']
        : (analyse['platId'] is Map ? analyse['platId']['name'] : 'Plat analyse');
    final imageUrl = (analyse['imageUrl'] ?? '').toString();
    final isGood = (analyse['decision'] ?? 'good') == 'good';
    final cal = (analyse['nutritionalValues']?['calories'] ?? 0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.barBackground),
        ),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            // Badge Jour X (petit rond)
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('J',
                      style: TextStyle(color: Colors.white70, fontSize: 7, height: 1)),
                  Text('${_dayNumber()}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, height: 1)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Mini photo rectangulaire arrondie
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 56,
                height: 56,
                child: imageUrl.isNotEmpty
                    ? Image.network(imageUrl, fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _ph())
                    : _ph(),
              ),
            ),
            const SizedBox(width: 12),
            // Nom + calories
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text('${cal.round()} kcal',
                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            // Pastille de decision
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isGood ? AppTheme.good : AppTheme.bad,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _ph() => Container(
        color: AppTheme.barBackground,
        child: const Icon(Icons.restaurant, color: AppTheme.accent),
      );
}
