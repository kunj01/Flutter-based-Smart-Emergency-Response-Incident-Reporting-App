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

  Future<void> _confirmDelete(
      BuildContext context, IncidentProvider provider, Incident incident) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Incident',
            style: AppTheme.titleStyle.copyWith(fontSize: 17)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete:',
                style: AppTheme.subtitleStyle),
            const SizedBox(height: 8),
            Text(incident.title,
                style: AppTheme.bodyStyle
                    .copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: AppTheme.bodyStyle
                    .copyWith(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.critical,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await provider.deleteIncident(incident.id);
    }
  }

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
                final allSorted = provider.getSortedIncidents();
                final displayCount = provider.displayCount;
                final displayed = allSorted.take(displayCount).toList();

                if (allSorted.isEmpty) return _EmptyState();

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: displayed.length + (provider.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == displayed.length) {
                      // Load More button
                      return _LoadMoreButton(
                        onTap: () => provider.loadMore(),
                      );
                    }
                    final incident = displayed[index];
                    return Dismissible(
                      key: ValueKey(incident.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async {
                        await _confirmDelete(context, provider, incident);
                        return false; // We handle deletion ourselves
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.critical.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.critical.withOpacity(0.4)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.delete_outline_rounded,
                                color: AppTheme.critical, size: 26),
                            const SizedBox(height: 4),
                            Text('Delete',
                                style: AppTheme.captionStyle.copyWith(
                                    color: AppTheme.critical,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      child: IncidentCard(
                        incident: incident,
                        animationIndex: index,
                      ),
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

class _LoadMoreButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LoadMoreButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppTheme.primaryAccent.withOpacity(0.4)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.expand_more_rounded,
                  color: AppTheme.primaryAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                'Load More',
                style: AppTheme.bodyStyle.copyWith(
                  color: AppTheme.primaryAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 300.ms),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.surface, AppTheme.background],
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
                      'Incident Feed',
                      style: AppTheme.headingStyle.copyWith(fontSize: 22),
                    ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1),
                    const SizedBox(height: 4),
                    Text(
                      'Stay alert. Report fast.',
                      style:
                          AppTheme.subtitleStyle.copyWith(fontSize: 13),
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
                    border: Border.all(
                        color: Colors.white.withOpacity(0.1)),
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
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                  style: AppTheme.titleStyle
                      .copyWith(fontSize: 18, color: color),
                ),
                Text(label,
                    style:
                        AppTheme.captionStyle.copyWith(fontSize: 10)),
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
              border:
                  Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: const Icon(Icons.shield_rounded,
                color: AppTheme.textSecondary, size: 40),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1, end: 1.05, duration: 1500.ms),
          const SizedBox(height: 20),
          Text(
            'No incidents reported yet',
            style: AppTheme.titleStyle
                .copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text('Tap Report to submit an emergency',
              style: AppTheme.subtitleStyle),
        ],
      ).animate().fadeIn(duration: 500.ms),
    );
  }
}
