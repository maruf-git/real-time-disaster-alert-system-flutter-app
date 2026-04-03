import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../models/alert.dart';
import 'alert_details_screen.dart';

// ─────────────────────────────────────────────────────────────────
//  AlertsScreen — Alert History Tab
// ─────────────────────────────────────────────────────────────────
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';
  String _severity = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? const Color(0xFF0F1117) : const Color(0xFFF1F5F9);
    final cardBg = isDark ? const Color(0xFF1A1F2E) : Colors.white;

    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final locId = provider.selectedLocation?.id;
        final all = provider.allAlerts
            .where((a) => locId == null || a.locationId == locId)
            .toList();
        final active = all.where((a) => a.isActive).toList();
        final archived = all.where((a) => !a.isActive).toList();
        final history = all;

        List<AppAlert> filter(List<AppAlert> list) {
          return list.where((a) {
            final matchSearch =
                _search.isEmpty ||
                a.disasterName.toLowerCase().contains(_search.toLowerCase()) ||
                a.description.toLowerCase().contains(_search.toLowerCase()) ||
                a.title.toLowerCase().contains(_search.toLowerCase());
            final matchSev =
                _severity == 'all' || a.severity.toLowerCase() == _severity;
            return matchSearch && matchSev;
          }).toList();
        }

        final activeFiltered = filter(active);
        final archivedFiltered = filter(archived);
        final historyFiltered = filter(history);

        final disasterCounts = <String, int>{};
        for (var a in historyFiltered) {
          disasterCounts[a.disasterName] =
              (disasterCounts[a.disasterName] ?? 0) + 1;
        }

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // ── App Bar ──
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  color: bg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.history,
                            color: const Color(0xFF6366F1),
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Alert History',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFFE2E8F0)
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: provider.fetchDashboardData,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1A1F2E)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isDark
                                      ? const Color(0xFF252D3D)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Icon(
                                LucideIcons.refreshCw,
                                size: 16,
                                color: isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // ── Disaster Breakdown ──
                      if (disasterCounts.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: disasterCounts.entries.map((e) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: _StatPill(
                                    label: e.key,
                                    count: e.value,
                                    color: const Color(0xFF6366F1),
                                    isDark: isDark,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),

                      // ── Search Bar ──
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF252D3D)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: TextField(
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFE2E8F0)
                                : const Color(0xFF1E293B),
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search alerts…',
                            hintStyle: TextStyle(
                              color: isDark
                                  ? const Color(0xFF4B5563)
                                  : const Color(0xFF94A3B8),
                            ),
                            prefixIcon: Icon(
                              LucideIcons.search,
                              size: 16,
                              color: isDark
                                  ? const Color(0xFF4B5563)
                                  : const Color(0xFF94A3B8),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                          ),
                          onChanged: (v) => setState(() => _search = v),
                        ),
                      ),

                      // updated search
                      const SizedBox(height: 12),

                      // ── Severity chips ──
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _SeverityChip(
                              label: 'All',
                              value: 'all',
                              selected: _severity,
                              color: const Color(0xFF6366F1),
                              isDark: isDark,
                              onTap: (v) => setState(() => _severity = v),
                            ),
                            const SizedBox(width: 8),
                            _SeverityChip(
                              label: '🔺 Critical',
                              value: 'critical',
                              selected: _severity,
                              color: const Color(0xFFEF4444),
                              isDark: isDark,
                              onTap: (v) => setState(() => _severity = v),
                            ),
                            const SizedBox(width: 8),
                            _SeverityChip(
                              label: '▲ High',
                              value: 'high',
                              selected: _severity,
                              color: const Color(0xFFF59E0B),
                              isDark: isDark,
                              onTap: (v) => setState(() => _severity = v),
                            ),
                            const SizedBox(width: 8),
                            _SeverityChip(
                              label: '● Medium',
                              value: 'medium',
                              selected: _severity,
                              color: const Color(0xFFA855F7),
                              isDark: isDark,
                              onTap: (v) => setState(() => _severity = v),
                            ),
                            const SizedBox(width: 8),
                            _SeverityChip(
                              label: 'Low',
                              value: 'low',
                              selected: _severity,
                              color: const Color(0xFF3B82F6),
                              isDark: isDark,
                              onTap: (v) => setState(() => _severity = v),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ── Tabs ──
                      Container(
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF252D3D)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(
                            color: const Color(0xFF6366F1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor: isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF64748B),
                          labelStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          dividerColor: Colors.transparent,
                          tabs: [
                            Tab(
                              height: 48,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('Active'),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${activeFiltered.length}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: activeFiltered.isNotEmpty
                                          ? const Color(0xFFEF4444)
                                          : (isDark
                                                ? const Color(0xFF94A3B8)
                                                : const Color(0xFFE2E8F0)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Tab(
                              height: 48,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('Archived'),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${archivedFiltered.length}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? const Color(0xFF94A3B8)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Tab(
                              height: 48,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('History'),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${historyFiltered.length}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? const Color(0xFF94A3B8)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),

                // ── Tab Views ──
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _AlertList(
                        alerts: activeFiltered,
                        isDark: isDark,
                        empty: 'No active alerts',
                        emptyIcon: LucideIcons.shieldCheck,
                        emptyColor: const Color(0xFF10B981),
                      ),
                      _AlertList(
                        alerts: archivedFiltered,
                        isDark: isDark,
                        empty: 'No archived alerts',
                        emptyIcon: LucideIcons.archive,
                        emptyColor: const Color(0xFF94A3B8),
                      ),
                      _AlertList(
                        alerts: historyFiltered,
                        isDark: isDark,
                        empty: 'No alert history',
                        emptyIcon: LucideIcons.history,
                        emptyColor: const Color(0xFF6366F1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Stat pill
// ─────────────────────────────────────────────────────────────────
class _StatPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final bool isDark;

  const _StatPill({
    required this.label,
    required this.count,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Severity Chip
// ─────────────────────────────────────────────────────────────────
class _SeverityChip extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final Color color;
  final bool isDark;
  final ValueChanged<String> onTap;

  const _SeverityChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = selected == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? color
                : (isDark ? const Color(0xFF252D3D) : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive
                ? Colors.white
                : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Alert List
// ─────────────────────────────────────────────────────────────────
class _AlertList extends StatelessWidget {
  final List<AppAlert> alerts;
  final bool isDark;
  final String empty;
  final IconData emptyIcon;
  final Color emptyColor;

  const _AlertList({
    required this.alerts,
    required this.isDark,
    required this.empty,
    required this.emptyIcon,
    required this.emptyColor,
  });

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: emptyColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(emptyIcon, color: emptyColor, size: 34),
            ),
            const SizedBox(height: 16),
            Text(
              empty,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
      itemCount: alerts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _AlertCard(alert: alerts[i], isDark: isDark),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Full Alert Card
// ─────────────────────────────────────────────────────────────────
class _AlertCard extends StatelessWidget {
  final AppAlert alert;
  final bool isDark;

  const _AlertCard({required this.alert, required this.isDark});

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
    final cardBg = isDark ? const Color(0xFF1A1F2E) : Colors.white;
    final color = _severityColor();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AlertDetailsScreen(alert: alert)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_icon(), color: color, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      alert.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: isDark
                            ? const Color(0xFFE2E8F0)
                            : const Color(0xFF1E293B),
                      ),
                      maxLines: 2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          alert.severity.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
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
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Body
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          alert.disasterName,
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    alert.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        LucideIcons.clock,
                        size: 12,
                        color: isDark
                            ? const Color(0xFF64748B)
                            : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('MMM d, h:mm a').format(alert.createdAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? const Color(0xFF64748B)
                              : const Color(0xFF94A3B8),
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
