import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';

// ─────────────────────────────────────────────────────────────────
//  SettingsScreen
// ─────────────────────────────────────────────────────────────────
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1117) : const Color(0xFFF1F5F9);
    final cardBg = isDark ? const Color(0xFF1A1F2E) : Colors.white;
    final border = isDark ? const Color(0xFF252D3D) : const Color(0xFFE2E8F0);
    final textPrimary = isDark
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF1E293B);
    final textSec = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              LucideIcons.settings,
                              color: const Color(0xFF6366F1),
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Settings',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── Appearance ──
                        _SectionLabel(label: 'Appearance', isDark: isDark),
                        const SizedBox(height: 10),
                        _SettingCard(
                          cardBg: cardBg,
                          border: border,
                          child: _SettingRow(
                            icon: isDark ? LucideIcons.moon : LucideIcons.sun,
                            iconBg: const Color(0xFF6366F1),
                            title: isDark ? 'Dark Mode' : 'Light Mode',
                            subtitle: 'Toggle app appearance',
                            textPrimary: textPrimary,
                            textSec: textSec,
                            trailing: Switch(
                              value: provider.isDarkMode,
                              onChanged: (_) => provider.toggleTheme(),
                              activeThumbColor: const Color(0xFF6366F1),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Alerts & Notifications ──
                        _SectionLabel(
                          label: 'Alerts & Notifications',
                          isDark: isDark,
                        ),
                        const SizedBox(height: 10),
                        _SettingCard(
                          cardBg: cardBg,
                          border: border,
                          child: Column(
                            children: [
                              _SettingRow(
                                icon: LucideIcons.volume2,
                                iconBg: const Color(0xFFEF4444),
                                title: 'Emergency Siren',
                                subtitle: 'Play siren on active alerts',
                                textPrimary: textPrimary,
                                textSec: textSec,
                                trailing: Switch(
                                  value: provider.sirenEnabled,
                                  onChanged: (_) => provider.toggleSiren(),
                                  activeThumbColor: const Color(0xFFEF4444),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Location ──
                        _SectionLabel(label: 'Location', isDark: isDark),
                        const SizedBox(height: 10),
                        _SettingCard(
                          cardBg: cardBg,
                          border: border,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SettingRow(
                                icon: LucideIcons.mapPin,
                                iconBg: const Color(0xFF6366F1),
                                title: 'Monitoring Location',
                                subtitle:
                                    provider.selectedLocation?.name ??
                                    'Select Location',
                                textPrimary: textPrimary,
                                textSec: textSec,
                                trailing: Icon(
                                  LucideIcons.chevronRight,
                                  color: textSec,
                                  size: 18,
                                ),
                                onTap: () => _showLocationPicker(
                                  context,
                                  isDark,
                                  provider,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Data ──
                        _SectionLabel(label: 'Data', isDark: isDark),
                        const SizedBox(height: 10),
                        _SettingCard(
                          cardBg: cardBg,
                          border: border,
                          child: Column(
                            children: [
                              _SettingRow(
                                icon: LucideIcons.clock,
                                iconBg: const Color(0xFF6366F1),
                                title: 'Auto Refresh',
                                subtitle: 'Every 30 seconds',
                                textPrimary: textPrimary,
                                textSec: textSec,
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF6366F1,
                                    ).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    '30s',
                                    style: TextStyle(
                                      color: Color(0xFF6366F1),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── About ──
                        _SectionLabel(label: 'About', isDark: isDark),
                        const SizedBox(height: 10),
                        _SettingCard(
                          cardBg: cardBg,
                          border: border,
                          child: Column(
                            children: [
                              _SettingRow(
                                icon: LucideIcons.info,
                                iconBg: const Color(0xFF6366F1),
                                title: '11th Hour Alert',
                                subtitle: 'Real-time disaster alerts',
                                textPrimary: textPrimary,
                                textSec: textSec,
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF10B981,
                                    ).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'v1.0.0',
                                    style: TextStyle(
                                      color: Color(0xFF10B981),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 110),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLocationPicker(
    BuildContext context,
    bool isDark,
    AppProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final bg = isDark ? const Color(0xFF1E2535) : Colors.white;
        final textPrimary = isDark ? Colors.white : const Color(0xFF1E293B);
        final dividerColor = isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.black.withOpacity(0.05);
        final activeColor = const Color(0xFF6366F1);

        return Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + 20,
            top: 12,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Icon(LucideIcons.mapPin, color: activeColor, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'Select Location',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...provider.locations.map((l) {
                final isSelected = provider.selectedLocation?.id == l.id;
                return Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        provider.selectLocation(l);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? activeColor.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? activeColor.withOpacity(0.3)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              l.name,
                              style: TextStyle(
                                color: isSelected ? activeColor : textPrimary,
                                fontSize: 16,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            if (isSelected)
                              Icon(
                                LucideIcons.checkCircle,
                                color: activeColor,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (l != provider.locations.last)
                      Divider(color: dividerColor, height: 16),
                  ],
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool isDark;
  const _SectionLabel({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final Widget child;
  final Color cardBg;
  final Color border;
  const _SettingCard({
    required this.child,
    required this.cardBg,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(17), child: child),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Color textPrimary;
  final Color textSec;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.textPrimary,
    required this.textSec,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconBg, size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: textSec, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}
