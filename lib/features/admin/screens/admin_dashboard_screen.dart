import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';

import '../../../core/models/incident_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/incident_provider.dart';
import '../../../core/theme/app_theme.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _clearResolved(
      BuildContext context, IncidentProvider provider) async {
    final resolved = provider.incidents
        .where((i) => i.status == 'Resolved')
        .toList();
    if (resolved.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('No resolved incidents to clear.',
            style: AppTheme.bodyStyle.copyWith(color: Colors.white)),
        backgroundColor: AppTheme.medium,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Clear Resolved',
            style: AppTheme.titleStyle.copyWith(fontSize: 17)),
        content: Text(
          'Delete all ${resolved.length} resolved incident(s)? This cannot be undone.',
          style: AppTheme.subtitleStyle,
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
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 10),
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      for (final inc in resolved) {
        await provider.deleteIncident(inc.id);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${resolved.length} resolved incidents cleared.',
              style: AppTheme.bodyStyle.copyWith(color: Colors.white)),
          backgroundColor: AppTheme.low,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: Row(children: [
          const Icon(Icons.admin_panel_settings_rounded,
              color: AppTheme.primaryAccent, size: 20),
          const SizedBox(width: 8),
          Text('Admin Dashboard', style: AppTheme.titleStyle),
        ]),
        actions: [
          if (isAdmin)
            Consumer<IncidentProvider>(
              builder: (context, provider, _) => IconButton(
                icon: const Icon(Icons.playlist_remove_rounded,
                    color: AppTheme.medium),
                tooltip: 'Clear All Resolved',
                onPressed: () => _clearResolved(context, provider),
              ),
            ),
        ],
      ),
      body: Consumer<IncidentProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SummaryCards(provider: provider),
              const SizedBox(height: 20),
              _PriorityChart(provider: provider),
              const SizedBox(height: 20),
              _CategoryBars(provider: provider),
              const SizedBox(height: 20),
              _CriticalSection(provider: provider, isAdmin: isAdmin),
              const SizedBox(height: 20),
              _AllIncidentsTable(provider: provider, isAdmin: isAdmin),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  final IncidentProvider provider;
  const _SummaryCards({required this.provider});

  @override
  Widget build(BuildContext context) {
    final cards = [
      {'label': 'Total', 'value': provider.totalIncidents, 'color': AppTheme.primaryAccent, 'icon': Icons.summarize_rounded},
      {'label': 'Critical', 'value': provider.criticalIncidents, 'color': AppTheme.critical, 'icon': Icons.local_fire_department_rounded},
      {'label': 'In Progress', 'value': provider.inProgressIncidents, 'color': AppTheme.high, 'icon': Icons.pending_rounded},
      {'label': 'Resolved', 'value': provider.resolvedIncidents, 'color': AppTheme.low, 'icon': Icons.check_circle_rounded},
    ];
    return SizedBox(
      height: 105,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final c = cards[i];
          final color = c['color'] as Color;
          final isCritical = c['label'] == 'Critical';
          Widget card = Container(
            width: 110,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.25)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(c['icon'] as IconData, color: color, size: 16),
                if (isCritical) ...[
                  const SizedBox(width: 4),
                  _PulsingDot(color: color),
                ],
              ]),
              const Spacer(),
              Text('${c['value']}', style: AppTheme.headingStyle.copyWith(color: color, fontSize: 26)),
              Text(c['label'] as String, style: AppTheme.captionStyle.copyWith(fontSize: 11)),
            ]),
          );
          return card.animate(delay: Duration(milliseconds: i * 80)).fadeIn(duration: 400.ms).scaleXY(begin: 0.9, duration: 350.ms);
        },
      ),
    );
  }
}

class _PulsingDot extends StatelessWidget {
  final Color color;
  const _PulsingDot({required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle))
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(begin: 1, end: 1.6, duration: 700.ms)
        .fadeIn(begin: 0.5);
  }
}

class _PriorityChart extends StatelessWidget {
  final IncidentProvider provider;
  const _PriorityChart({required this.provider});

  @override
  Widget build(BuildContext context) {
    final dist = provider.priorityDistribution;
    final priorities = ['Critical', 'High', 'Medium', 'Low'];
    final colors = [AppTheme.critical, AppTheme.high, AppTheme.medium, AppTheme.low];
    final total = dist.values.fold(0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Priority Overview', style: AppTheme.titleStyle.copyWith(fontSize: 15)),
        const SizedBox(height: 16),
        if (total == 0)
          Center(child: Text('No data', style: AppTheme.subtitleStyle))
        else
          SizedBox(
            height: 160,
            child: BarChart(BarChartData(
              backgroundColor: Colors.transparent,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 24,
                  getTitlesWidget: (v, _) => Text('${v.toInt()}', style: AppTheme.captionStyle.copyWith(fontSize: 10)))),
                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
                  getTitlesWidget: (v, _) {
                    final labels = ['Crit', 'High', 'Med', 'Low'];
                    if (v.toInt() < labels.length) return Padding(padding: const EdgeInsets.only(top: 6), child: Text(labels[v.toInt()], style: AppTheme.captionStyle.copyWith(fontSize: 10)));
                    return const SizedBox.shrink();
                  })),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              barGroups: List.generate(priorities.length, (i) => BarChartGroupData(x: i, barRods: [
                BarChartRodData(
                  toY: (dist[priorities[i]] ?? 0).toDouble(),
                  color: colors[i],
                  width: 28,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  backDrawRodData: BackgroundBarChartRodData(show: true, toY: (total > 0 ? total : 1).toDouble(), color: colors[i].withOpacity(0.08)),
                ),
              ])),
            )),
          ),
      ]),
    ).animate(delay: 100.ms).fadeIn(duration: 400.ms);
  }
}

class _CategoryBars extends StatelessWidget {
  final IncidentProvider provider;
  const _CategoryBars({required this.provider});

  @override
  Widget build(BuildContext context) {
    final dist = provider.categoryDistribution;
    final total = dist.values.fold(0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Category Distribution', style: AppTheme.titleStyle.copyWith(fontSize: 15)),
        const SizedBox(height: 14),
        if (dist.isEmpty)
          Center(child: Text('No data', style: AppTheme.subtitleStyle))
        else
          ...dist.entries.toList().asMap().entries.map((e) {
            final i = e.key;
            final entry = e.value;
            final pct = total > 0 ? entry.value / total : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [
                    Icon(AppTheme.categoryIcon(entry.key), size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Text(entry.key, style: AppTheme.captionStyle),
                  ]),
                  Text('${entry.value} (${(pct * 100).toStringAsFixed(0)}%)', style: AppTheme.captionStyle.copyWith(fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 6,
                    backgroundColor: Colors.white.withOpacity(0.08),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryAccent),
                  ),
                ),
              ]).animate(delay: Duration(milliseconds: 150 + i * 60)).fadeIn(duration: 300.ms).slideX(begin: -0.05),
            );
          }),
      ]),
    ).animate(delay: 150.ms).fadeIn(duration: 400.ms);
  }
}

class _CriticalSection extends StatefulWidget {
  final IncidentProvider provider;
  final bool isAdmin;
  const _CriticalSection({required this.provider, required this.isAdmin});
  @override
  State<_CriticalSection> createState() => _CriticalSectionState();
}

class _CriticalSectionState extends State<_CriticalSection> {
  void _showAssignDialog(Incident incident) {
    final ctrl = TextEditingController(text: incident.assignedResponder ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text('Assign Responder', style: AppTheme.titleStyle.copyWith(fontSize: 16)),
        content: TextField(
          controller: ctrl,
          style: AppTheme.bodyStyle,
          decoration: const InputDecoration(hintText: 'Responder name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: AppTheme.bodyStyle.copyWith(color: AppTheme.textSecondary))),
          ElevatedButton(
            onPressed: () async {
              final updated = incident.copyWith(assignedResponder: ctrl.text.trim().isEmpty ? null : ctrl.text.trim());
              await widget.provider.updateIncident(updated);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showStatusSheet(Incident incident) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Update Status', style: AppTheme.titleStyle.copyWith(fontSize: 16)),
          const SizedBox(height: 16),
          ...['Reported', 'In Progress', 'Resolved'].map((s) => ListTile(
            leading: Icon(Icons.circle, color: AppTheme.statusColor(s), size: 14),
            title: Text(s, style: AppTheme.bodyStyle),
            selected: incident.status == s,
            selectedTileColor: AppTheme.statusColor(s).withOpacity(0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            onTap: () async {
              final updated = incident.copyWith(status: s);
              await widget.provider.updateIncident(updated);
              if (ctx.mounted) Navigator.pop(ctx);
            },
          )),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final criticals = widget.provider.getFilteredIncidents(priority: 'High').where((i) => i.priority == 'Critical' || i.priority == 'High').toList()
      ..sort((a, b) => a.priority == 'Critical' ? -1 : 1);
    if (criticals.isEmpty) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('🚨 Critical & High Priority', style: AppTheme.titleStyle.copyWith(fontSize: 15)),
      const SizedBox(height: 10),
      ...criticals.asMap().entries.map((e) {
        final incident = e.value;
        final color = AppTheme.priorityColor(incident.priority);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(incident.title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis)),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(20)), child: Text(incident.priority, style: AppTheme.captionStyle.copyWith(color: color, fontWeight: FontWeight.w700, fontSize: 10))),
            ]),
            const SizedBox(height: 6),
            Text(incident.location, style: AppTheme.captionStyle),
            if (widget.isAdmin) ...[
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  icon: const Icon(Icons.person_add_rounded, size: 14),
                  label: const Text('Assign'),
                  onPressed: () => _showAssignDialog(incident),
                  style: OutlinedButton.styleFrom(foregroundColor: color, side: BorderSide(color: color.withOpacity(0.4)), padding: const EdgeInsets.symmetric(vertical: 8)),
                )),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton.icon(
                  icon: const Icon(Icons.update_rounded, size: 14),
                  label: const Text('Status'),
                  onPressed: () => _showStatusSheet(incident),
                  style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 8)),
                )),
              ]),
            ],
          ]),
        ).animate(delay: Duration(milliseconds: e.key * 60)).fadeIn(duration: 300.ms);
      }),
    ]);
  }
}

class _AllIncidentsTable extends StatelessWidget {
  final IncidentProvider provider;
  final bool isAdmin;
  const _AllIncidentsTable({required this.provider, required this.isAdmin});

  void _showActionsSheet(BuildContext context, Incident incident) {
    final respCtrl = TextEditingController(text: incident.assignedResponder ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Manage: ${incident.id}', style: AppTheme.titleStyle.copyWith(fontSize: 15)),
          const SizedBox(height: 16),
          Text('Change Status', style: AppTheme.labelStyle),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: ['Reported', 'In Progress', 'Resolved'].map((s) => ActionChip(
            label: Text(s, style: AppTheme.captionStyle.copyWith(color: AppTheme.statusColor(s))),
            backgroundColor: AppTheme.statusColor(s).withOpacity(0.1),
            side: BorderSide(color: AppTheme.statusColor(s).withOpacity(0.4)),
            onPressed: () async {
              await provider.updateIncident(incident.copyWith(status: s));
              if (ctx.mounted) Navigator.pop(ctx);
            },
          )).toList()),
          const SizedBox(height: 14),
          Text('Change Priority', style: AppTheme.labelStyle),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: ['Low', 'Medium', 'High', 'Critical'].map((p) => ActionChip(
            label: Text(p, style: AppTheme.captionStyle.copyWith(color: AppTheme.priorityColor(p))),
            backgroundColor: AppTheme.priorityColor(p).withOpacity(0.1),
            side: BorderSide(color: AppTheme.priorityColor(p).withOpacity(0.4)),
            onPressed: () async {
              await provider.updateIncident(incident.copyWith(priority: p));
              if (ctx.mounted) Navigator.pop(ctx);
            },
          )).toList()),
          const SizedBox(height: 14),
          Text('Assign Responder', style: AppTheme.labelStyle),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextFormField(controller: respCtrl, style: AppTheme.bodyStyle, decoration: const InputDecoration(hintText: 'Responder name'))),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () async {
                await provider.updateIncident(incident.copyWith(assignedResponder: respCtrl.text.trim().isEmpty ? null : respCtrl.text.trim()));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final incidents = provider.getSortedIncidents();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('All Incidents', style: AppTheme.titleStyle.copyWith(fontSize: 15)),
      const SizedBox(height: 10),
      Container(
        decoration: AppTheme.glassDecoration(),
        child: Column(children: incidents.asMap().entries.map((e) {
          final incident = e.value;
          final priColor = AppTheme.priorityColor(incident.priority);
          final isLast = e.key == incidents.length - 1;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Container(width: 3, height: 36, decoration: BoxDecoration(color: priColor, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(incident.id, style: AppTheme.captionStyle.copyWith(fontSize: 10, color: AppTheme.primaryAccent, fontWeight: FontWeight.w600)),
                  Text(incident.title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                ])),
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  _MiniChip(label: incident.priority, color: priColor),
                  const SizedBox(height: 4),
                  _MiniChip(label: incident.status, color: AppTheme.statusColor(incident.status)),
                ]),
                if (isAdmin) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.more_vert_rounded, color: AppTheme.textSecondary, size: 18),
                    onPressed: () => _showActionsSheet(context, incident),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ]),
            ).animate(delay: Duration(milliseconds: e.key * 40)).fadeIn(duration: 250.ms),
            if (!isLast) Divider(height: 1, color: Colors.white.withOpacity(0.05)),
          ]);
        }).toList()),
      ),
    ]);
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final Color color;
  const _MiniChip({required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.4))),
      child: Text(label, style: AppTheme.captionStyle.copyWith(color: color, fontSize: 9, fontWeight: FontWeight.w700)),
    );
  }
}
