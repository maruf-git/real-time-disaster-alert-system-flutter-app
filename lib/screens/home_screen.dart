import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../models/weather.dart';
import '../models/alert.dart';
import 'alert_details_screen.dart';

// ─────────────────────────────────────────────────────────────────
//  HomeScreen — Modern Weather App Dashboard
// ─────────────────────────────────────────────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final hasAlert = provider.activeAlertsForLocation.isNotEmpty;
        final w = provider.currentWeather;
        final eq = provider.currentEarthquake;

        return Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                    child: _WeatherHeroCard(
                      provider: provider,
                      weather: w,
                      isDark: isDark,
                      hasAlert: hasAlert,
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 20),

                      // ── Condition Pills ──
                      if (w != null) _ConditionPills(w: w, isDark: isDark),

                      const SizedBox(height: 20),

                      // ── Active Alerts ──
                      _SectionHeader(
                        icon: LucideIcons.alertTriangle,
                        title: 'Active Alerts',
                        iconColor: hasAlert
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF10B981),
                        trailing: Text(
                          hasAlert
                              ? '${provider.activeAlertsForLocation.length} active'
                              : 'Region clear',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: hasAlert
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF10B981),
                          ),
                        ),
                        isDark: isDark,
                      ),
                      const SizedBox(height: 12),
                      if (hasAlert)
                        ...provider.activeAlertsForLocation
                            .take(3)
                            .map(
                              (a) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _AlertCardCompact(
                                  alert: a,
                                  isDark: isDark,
                                ),
                              ),
                            )
                      else
                        _ClearRegionCard(isDark: isDark),

                      const SizedBox(height: 20),

                      // ── Seismic Activity ──
                      _SectionHeader(
                        icon: LucideIcons.activity,
                        title: 'Seismic Activity',
                        iconColor: const Color(0xFFF59E0B),
                        isDark: isDark,
                        trailing: Text(
                          'USGS Real-Time',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? const Color(0xFF64748B)
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SeismicCard(eq: eq, isDark: isDark),

                      const SizedBox(height: 100),
                    ]),
                  ),
                ),
              ],
            ),

            // ── Emergency Overlay ──
            Consumer<AppProvider>(
              builder: (_, p, __) {
                if (p.activeAlertsForLocation.isNotEmpty &&
                    !p.emergencyDismissed) {
                  return _EmergencyOverlay(
                    alerts: p.activeAlertsForLocation,
                    sirenEnabled: p.sirenEnabled,
                    isDark: isDark,
                    onDismiss: p.dismissEmergency,
                    onToggleSiren: p.toggleSiren,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Hero Weather Card
// ─────────────────────────────────────────────────────────────────
class _WeatherHeroCard extends StatelessWidget {
  final AppProvider provider;
  final AppWeather? weather;
  final bool isDark;
  final bool hasAlert;

  const _WeatherHeroCard({
    required this.provider,
    required this.weather,
    required this.isDark,
    required this.hasAlert,
  });

  @override
  Widget build(BuildContext context) {
    final loc = provider.selectedLocation;
    final now = DateTime.now();
    final w = weather;

    final gradStart = hasAlert
        ? const Color(0xFF991B1B)
        : isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFF3B82F6);
    final gradEnd = hasAlert
        ? const Color(0xFF450A0A)
        : isDark
        ? const Color(0xFF020617)
        : const Color(0xFF1E3A8A);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [gradStart, gradEnd],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top Row: Location + Theme + Actions ──
              Row(
                children: [
                  const Icon(
                    LucideIcons.mapPin,
                    color: Colors.white70,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          _showLocationPicker(context, isDark, provider),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            provider.selectedLocation?.name ??
                                'Select Location',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            LucideIcons.chevronDown,
                            size: 14,
                            color: Colors.white70,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Theme Toggle
                  GestureDetector(
                    onTap: provider.toggleTheme,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isDark ? LucideIcons.sun : LucideIcons.moon,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Refresh
                  GestureDetector(
                    onTap: provider.isLoading
                        ? null
                        : provider.fetchDashboardData,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        LucideIcons.refreshCw,
                        color: provider.isLoading
                            ? Colors.white38
                            : Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Big Temperature ──
              if (w != null) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${w.temperature.round()}°',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 90,
                            fontWeight: FontWeight.w200,
                            letterSpacing: -4,
                            height: 0.95,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          child: Text(
                            _weatherCondition(w),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          DateFormat('EEEE, MMMM d, yyyy').format(now),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _MiniStat(
                          label: 'Feels Like',
                          value: '${(w.temperature - 2).round()}°C',
                        ),
                        const SizedBox(height: 8),
                        _MiniStat(
                          label: 'AQI',
                          value: '${(w.aqi ?? 0).round()}',
                          valueColor: _aqiColor(w.aqi ?? 0),
                        ),
                        const SizedBox(height: 8),
                        _MiniStat(
                          label: 'Wind',
                          value: '${w.windSpeed.toStringAsFixed(0)} km/h',
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // ── Quick mini metrics row ──
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.15),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            const SizedBox(width: 12),
                            _HeroMetric(
                              icon: LucideIcons.droplets,
                              label: 'Humidity',
                              value: '${w.humidity.round()}%',
                            ),
                            const SizedBox(width: 12),
                            _Divider(),
                            const SizedBox(width: 12),
                            _HeroMetric(
                              icon: LucideIcons.cloudRain,
                              label: 'Rainfall',
                              value: '${w.rain.toStringAsFixed(1)}mm',
                            ),
                            const SizedBox(width: 12),
                            _Divider(),
                            const SizedBox(width: 12),
                            _HeroMetric(
                              icon: LucideIcons.eye,
                              label: 'AQI',
                              value: '${(w.aqi ?? 0).round()}',
                            ),
                            const SizedBox(width: 12),
                            _Divider(),
                            const SizedBox(width: 12),
                            _HeroMetric(
                              icon: LucideIcons.wind,
                              label: 'Wind',
                              value: '${w.windSpeed.round()}km/h',
                            ),
                            const SizedBox(width: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 32),
                const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white54,
                    strokeWidth: 2,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _weatherCondition(AppWeather w) {
    if (w.rain > 10) return 'Heavy Rain';
    if (w.rain > 2) return 'Light Rain';
    if (w.humidity > 85) return 'Very Humid';
    if (w.temperature > 35) return 'Extreme Heat';
    if (w.temperature < 10) return 'Cold';
    if (w.windSpeed > 60) return 'Stormy Winds';
    return 'Partly Cloudy';
  }

  Color _aqiColor(double aqi) {
    if (aqi > 200) return const Color(0xFF7C3AED);
    if (aqi > 150) return const Color(0xFFEF4444);
    if (aqi > 100) return const Color(0xFFF59E0B);
    if (aqi > 50) return const Color(0xFFFBBF24);
    return const Color(0xFF10B981);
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

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _MiniStat({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HeroMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 20),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: Colors.white.withOpacity(0.15),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Condition Pills (weather tags at a glance)
// ─────────────────────────────────────────────────────────────────
class _ConditionPills extends StatelessWidget {
  final AppWeather w;
  final bool isDark;

  const _ConditionPills({required this.w, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final pills = <Map<String, dynamic>>[];

    if (w.temperature > 35) {
      pills.add({
        'label': 'Extreme Heat',
        'color': const Color(0xFFEF4444),
        'icon': LucideIcons.thermometer,
      });
    }
    if (w.humidity > 80) {
      pills.add({
        'label': 'High Humidity',
        'color': const Color(0xFF06B6D4),
        'icon': LucideIcons.droplets,
      });
    }
    if (w.rain > 5) {
      pills.add({
        'label': 'Heavy Rain',
        'color': const Color(0xFF6366F1),
        'icon': LucideIcons.cloudRain,
      });
    }
    if (w.windSpeed > 50) {
      pills.add({
        'label': 'Strong Wind',
        'color': const Color(0xFFF59E0B),
        'icon': LucideIcons.wind,
      });
    }

    if (pills.isEmpty) {
      pills.add({
        'label': 'Conditions Normal',
        'color': const Color(0xFF10B981),
        'icon': LucideIcons.shieldCheck,
      });
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: pills.map((p) {
        final Color c = p['color'] as Color;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: c.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: c.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: c.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(p['icon'] as IconData, color: c, size: 14),
              const SizedBox(width: 8),
              Text(
                p['label'] as String,
                style: TextStyle(
                  color: c,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Section Header
// ─────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? iconColor;
  final bool isDark;
  final Widget? trailing;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.isDark,
    this.iconColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final Color ic = iconColor ?? const Color(0xFF6366F1);
    final textColor = isDark
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF1E293B);

    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: ic.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: ic, size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        ?trailing,
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Compact Alert Card (on Dashboard)
// ─────────────────────────────────────────────────────────────────
class _AlertCardCompact extends StatelessWidget {
  final AppAlert alert;
  final bool isDark;

  const _AlertCardCompact({required this.alert, required this.isDark});

  Color _severityColor() {
    switch (alert.severity.toLowerCase()) {
      case 'critical':
        return const Color(0xFFEF4444);
      case 'high':
        return const Color(0xFFF59E0B);
      case 'moderate':
        return const Color(0xFFA855F7);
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
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AlertDetailsScreen(alert: alert)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.15)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_icon(), color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: isDark
                                ? const Color(0xFFE2E8F0)
                                : const Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          alert.severity.toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    alert.disasterName,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    alert.description,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _ClearRegionCard extends StatelessWidget {
  final bool isDark;
  const _ClearRegionCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF1A1F2E) : Colors.white;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF10B981).withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              LucideIcons.shieldCheck,
              color: Color(0xFF10B981),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Region Clear',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: isDark
                      ? const Color(0xFFE2E8F0)
                      : const Color(0xFF1E293B),
                ),
              ),
              const Text(
                'No active alerts in your area',
                style: TextStyle(color: Color(0xFF10B981), fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Seismic Card
// ─────────────────────────────────────────────────────────────────
class _SeismicCard extends StatelessWidget {
  final AppEarthquake? eq;
  final bool isDark;

  const _SeismicCard({required this.eq, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF1A1F2E) : Colors.white;
    final isMajor = eq != null && eq!.magnitude >= 5.0;
    final color = eq == null
        ? const Color(0xFF64748B)
        : isMajor
        ? const Color(0xFFEF4444)
        : const Color(0xFFF59E0B);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Magnitude Circle
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color.withOpacity(0.25), color.withOpacity(0.06)],
              ),
              border: Border.all(color: color.withOpacity(0.5), width: 1.5),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    eq != null ? eq!.magnitude.toStringAsFixed(1) : '—',
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (eq != null)
                    const Text(
                      'MAG',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 7,
                        letterSpacing: 1,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eq == null
                      ? 'No recent seismic activity'
                      : isMajor
                      ? '⚠ Major Earthquake'
                      : 'Minor Activity Detected',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark
                        ? const Color(0xFFE2E8F0)
                        : const Color(0xFF1E293B),
                  ),
                ),
                if (eq != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    eq!.place,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
                    maxLines: 2,
                  ),
                  if (eq!.distance != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${eq!.distance!.toStringAsFixed(1)} km away',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFFF87171)
                            : const Color(0xFFDC2626),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        LucideIcons.clock,
                        size: 11,
                        color: isDark
                            ? const Color(0xFF64748B)
                            : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat.jm().format(eq!.time),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? const Color(0xFF64748B)
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                      if (eq!.distance != null) ...[
                        const SizedBox(width: 12),
                        Icon(
                          LucideIcons.mapPin,
                          size: 11,
                          color: isDark
                              ? const Color(0xFF64748B)
                              : const Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${eq!.distance!.round()}km away',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? const Color(0xFF64748B)
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ] else
                  Text(
                    'Your area is calm right now',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFF94A3B8),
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

// ─────────────────────────────────────────────────────────────────
//  Emergency Overlay
// ─────────────────────────────────────────────────────────────────
class _EmergencyOverlay extends StatelessWidget {
  final List alerts;
  final bool sirenEnabled;
  final bool isDark;
  final VoidCallback onDismiss;
  final VoidCallback onToggleSiren;

  const _EmergencyOverlay({
    required this.alerts,
    required this.sirenEnabled,
    required this.isDark,
    required this.onDismiss,
    required this.onToggleSiren,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A0A0A),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: const Color(0xFFEF4444).withOpacity(0.6),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEF4444).withOpacity(0.25),
                  blurRadius: 40,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFB91C1C), Color(0xFFEF4444)],
                      ),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          LucideIcons.alertOctagon,
                          color: Colors.white,
                          size: 28,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '⚠ EMERGENCY ALERT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          '${alerts.length} alert${alerts.length > 1 ? 's' : ''} in your region',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Alerts
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: alerts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final a = alerts[i];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withOpacity(0.08),
                            border: Border.all(
                              color: const Color(0xFFEF4444).withOpacity(0.25),
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEF4444),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      a.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      a.description,
                                      style: const TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 11,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  // Actions
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: onToggleSiren,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: sirenEnabled
                                  ? const Color(0xFFEF4444).withOpacity(0.15)
                                  : const Color(0xFF1A1F2E),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: sirenEnabled
                                    ? const Color(0xFFEF4444)
                                    : const Color(0xFF252D3D),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  sirenEnabled
                                      ? LucideIcons.volume2
                                      : LucideIcons.volumeX,
                                  color: sirenEnabled
                                      ? const Color(0xFFEF4444)
                                      : const Color(0xFF64748B),
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  sirenEnabled ? 'Siren On' : 'Muted',
                                  style: TextStyle(
                                    color: sirenEnabled
                                        ? const Color(0xFFEF4444)
                                        : const Color(0xFF64748B),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: onDismiss,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    LucideIcons.check,
                                    color: Color(0xFF1A1F2E),
                                    size: 18,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Dismiss',
                                    style: TextStyle(
                                      color: Color(0xFF1A1F2E),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
