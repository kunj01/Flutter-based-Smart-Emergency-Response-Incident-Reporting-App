import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/models/incident_model.dart';
import '../../../core/providers/incident_provider.dart';
import '../../../core/providers/connectivity_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/offline_banner.dart';
import '../widgets/incident_card.dart';

class IncidentListScreen extends StatelessWidget {
  const IncidentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          _Header(),
          const OfflineBanner(),
          Expanded(
            child: Consumer<IncidentProvider>(
              builder: (context, provider, _) {
                final incidents = provider.getSortedIncidents();

                if (incidents.isEmpty) {
                  return _EmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: incidents.length,
                  itemBuilder: (context, index) {
                    return IncidentCard(
                      incident: incidents[index],
                      animationIndex: index,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.surface,
            AppTheme.background,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency &\nIncident Reporting',
                      style: AppTheme.headingStyle.copyWith(fontSize: 22),
                    ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1),
                    const SizedBox(height: 4),
                    Text(
                      'Stay alert. Report fast.',
                      style: AppTheme.subtitleStyle.copyWith(fontSize: 13),
                    ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
                  ],
                ),
              ),
              Consumer<ConnectivityProvider>(
                builder: (context, connectivity, _) => Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Icon(
                    connectivity.isOnline
                        ? Icons.wifi_rounded
                        : Icons.wifi_off_rounded,
                    color: connectivity.isOnline
                        ? AppTheme.low
                        : AppTheme.medium,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Consumer<IncidentProvider>(
            builder: (context, provider, _) => Row(
              children: [
                _StatCard(
                  label: 'Total',
                  value: provider.totalIncidents,
                  color: AppTheme.primaryAccent,
                  icon: Icons.bar_chart_rounded,
                ),
                const SizedBox(width: 8),
                _StatCard(
                  label: 'Active',
                  value: provider.activeIncidents,
                  color: AppTheme.high,
                  icon: Icons.radio_button_checked_rounded,
                ),
                const SizedBox(width: 8),
                _StatCard(
                  label: 'Resolved',
                  value: provider.resolvedIncidents,
                  color: AppTheme.low,
                  icon: Icons.check_circle_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: AppTheme.titleStyle.copyWith(
                    fontSize: 18,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: AppTheme.captionStyle.copyWith(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).scaleXY(begin: 0.9, duration: 400.ms);
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: const Icon(
              Icons.shield_rounded,
              color: AppTheme.textSecondary,
              size: 40,
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1, end: 1.05, duration: 1500.ms),
          const SizedBox(height: 20),
          Text(
            'No incidents reported yet',
            style: AppTheme.titleStyle.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to report an emergency',
            style: AppTheme.subtitleStyle,
          ),
        ],
      ).animate().fadeIn(duration: 500.ms),
    );
  }
}
