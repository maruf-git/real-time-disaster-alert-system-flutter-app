import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/alert.dart';

class AlertDetailsScreen extends StatelessWidget {
  final AppAlert alert;

  const AlertDetailsScreen({super.key, required this.alert});

  Color _severityColor() {
    switch (alert.severity.toLowerCase()) {
      case 'critical':
        return const Color(0xFFEF4444);
      case 'high':
        return const Color(0xFFF59E0B);
      case 'medium':
        return const Color(0xFFA855F7);
      case 'low':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF6366F1);
    }
  }

  IconData _icon() {
    final n = alert.disasterName.toLowerCase();
    if (n.contains('earthquake')) return LucideIcons.activity;
    if (n.contains('flood')) return LucideIcons.droplets;
    if (n.contains('fire')) return LucideIcons.flame;
    if (n.contains('cyclone') || n.contains('wind')) return LucideIcons.wind;
    if (n.contains('rain')) return LucideIcons.cloudRain;
    return LucideIcons.alertTriangle;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1117) : const Color(0xFFF1F5F9);
    final cardBg = isDark ? const Color(0xFF1A1F2E) : Colors.white;
    final color = _severityColor();
    final textPrimary = isDark
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF1E293B);
    final textSec = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          'Alert Details',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(_icon(), color: color, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert.disasterName,
                              style: TextStyle(
                                color: color,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: alert.isActive
                                    ? const Color(0xFFEF4444).withOpacity(0.15)
                                    : const Color(0xFF6B7280).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                alert.isActive ? '⬤ LIVE' : '✓ RESOLVED',
                                style: TextStyle(
                                  color: alert.isActive
                                      ? const Color(0xFFEF4444)
                                      : const Color(0xFF6B7280),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          alert.severity.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    alert.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    alert.description,
                    style: TextStyle(fontSize: 15, color: textSec, height: 1.6),
                  ),
                  const SizedBox(height: 24),
                  Divider(
                    color: isDark
                        ? const Color(0xFF252D3D)
                        : const Color(0xFFE2E8F0),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(LucideIcons.clock, size: 16, color: textSec),
                      const SizedBox(width: 8),
                      Text(
                        'Issued: ${DateFormat('MMMM d, y · h:mm a').format(alert.createdAt)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: textSec,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(LucideIcons.mapPin, size: 16, color: textSec),
                      const SizedBox(width: 8),
                      Text(
                        'Location: ${alert.locationName}',
                        style: TextStyle(
                          fontSize: 13,
                          color: textSec,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
