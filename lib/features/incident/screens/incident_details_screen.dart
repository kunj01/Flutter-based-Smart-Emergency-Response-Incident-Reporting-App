import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/models/incident_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/incident_provider.dart';
import '../../../core/theme/app_theme.dart';

class IncidentDetailsScreen extends StatefulWidget {
  final Incident incident;

  const IncidentDetailsScreen({super.key, required this.incident});

  @override
  State<IncidentDetailsScreen> createState() => _IncidentDetailsScreenState();
}

class _IncidentDetailsScreenState extends State<IncidentDetailsScreen> {
  late Incident _incident;
  bool _isAdmin = false;
  bool _isSaving = false;
  String _selectedStatus = '';
  String _selectedPriority = '';
  final _responderController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _incident = widget.incident;
    _selectedStatus = _incident.status;
    _selectedPriority = _incident.priority;
    _responderController.text = _incident.assignedResponder ?? '';
  }

  @override
  void dispose() {
    _responderController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);
    try {
      final provider = context.read<IncidentProvider>();
      final updated = _incident.copyWith(
        status: _selectedStatus,
        priority: _selectedPriority,
        assignedResponder: _responderController.text.trim().isEmpty
            ? null
            : _responderController.text.trim(),
        isSynced: false,
      );
      await provider.updateIncident(updated);
      if (!mounted) return;
      setState(() {
        _incident = updated;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: Colors.white, size: 18),
              const SizedBox(width: 8),
              const Text('Incident updated successfully'),
            ],
          ),
          backgroundColor: AppTheme.low,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving: $e'),
          backgroundColor: AppTheme.critical,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = AppTheme.priorityColor(_incident.priority);
    _isAdmin = context.watch<AuthProvider>().isAdmin;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(priorityColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCards(),
                  const SizedBox(height: 16),
                  _buildDescriptionCard(),
                  if (_incident.imageBase64 != null) ...[
                    const SizedBox(height: 16),
                    _buildImageCard(),
                  ],
                  const SizedBox(height: 16),
                  _buildTimeline(),
                  const SizedBox(height: 16),
                  _buildSyncIndicator(),
                  if (_isAdmin) ...[
                    const SizedBox(height: 20),
                    _buildAdminSection(),
                    const SizedBox(height: 16),
                    _buildDeleteButton(context),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(Color priorityColor) {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: AppTheme.surface,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded,
            color: Colors.white, size: 18),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                priorityColor.withOpacity(0.3),
                AppTheme.surface,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: priorityColor.withOpacity(0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppTheme.priorityIcon(_incident.priority),
                            color: priorityColor,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _incident.priority,
                            style: AppTheme.captionStyle.copyWith(
                              color: priorityColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.statusColor(_incident.status)
                            .withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.statusColor(_incident.status)
                              .withOpacity(0.4),
                        ),
                      ),
                      child: Text(
                        _incident.status,
                        style: AppTheme.captionStyle.copyWith(
                          color: AppTheme.statusColor(_incident.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _incident.title,
                  style:
                      AppTheme.titleStyle.copyWith(fontSize: 18, height: 1.3),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCards() {
    final formattedDate =
        DateFormat('dd MMM yyyy, hh:mm a').format(_incident.reportedAt);
    final infoItems = [
      {
        'icon': Icons.tag_rounded,
        'label': 'Incident ID',
        'value': _incident.id
      },
      {
        'icon': AppTheme.categoryIcon(_incident.category),
        'label': 'Category',
        'value': _incident.category
      },
      {
        'icon': Icons.location_on_rounded,
        'label': 'Location',
        'value': _incident.location
      },
      {
        'icon': Icons.access_time_rounded,
        'label': 'Reported At',
        'value': formattedDate
      },
      {
        'icon': Icons.person_rounded,
        'label': 'Assigned Responder',
        'value': _incident.assignedResponder ?? 'Unassigned'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Incident Details', style: AppTheme.labelStyle.copyWith(fontSize: 13))
            .animate()
            .fadeIn(duration: 300.ms),
        const SizedBox(height: 10),
        Container(
          decoration: AppTheme.glassDecoration(),
          child: Column(
            children: List.generate(infoItems.length, (index) {
              final item = infoItems[index];
              final isLast = index == infoItems.length - 1;
              final isUnassigned = item['value'] == 'Unassigned';
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            color: AppTheme.primaryAccent,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['label'] as String,
                                  style: AppTheme.captionStyle),
                              const SizedBox(height: 2),
                              Text(
                                item['value'] as String,
                                style: AppTheme.bodyStyle.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isUnassigned
                                      ? AppTheme.textSecondary
                                      : AppTheme.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(
                        height: 1,
                        color: Colors.white.withOpacity(0.06)),
                ],
              ).animate(delay: Duration(milliseconds: index * 50))
                  .fadeIn(duration: 300.ms)
                  .slideX(begin: -0.03, duration: 300.ms);
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Description', style: AppTheme.labelStyle.copyWith(fontSize: 13)),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.glassDecoration(),
          child: Text(
            _incident.description,
            style: AppTheme.bodyStyle.copyWith(height: 1.6),
          ),
        ).animate(delay: 200.ms).fadeIn(duration: 300.ms),
      ],
    );
  }

  Widget _buildTimeline() {
    final statuses = ['Reported', 'In Progress', 'Resolved'];
    final currentIdx = statuses.indexOf(_incident.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Status Timeline',
            style: AppTheme.labelStyle.copyWith(fontSize: 13)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.glassDecoration(),
          child: Row(
            children: List.generate(statuses.length * 2 - 1, (i) {
              if (i.isOdd) {
                // Connector line
                final isCompleted = i ~/ 2 < currentIdx;
                return Expanded(
                  child: Container(
                    height: 2,
                    color: isCompleted
                        ? AppTheme.primaryAccent
                        : Colors.white.withOpacity(0.1),
                  ),
                );
              }
              final statusIdx = i ~/ 2;
              final status = statuses[statusIdx];
              final isDone = statusIdx < currentIdx;
              final isCurrent = statusIdx == currentIdx;
              final color = isCurrent
                  ? AppTheme.statusColor(_incident.status)
                  : isDone
                      ? AppTheme.low
                      : AppTheme.textSecondary.withOpacity(0.3);

              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: isCurrent ? 28 : 22,
                    height: isCurrent ? 28 : 22,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: isCurrent ? 2 : 1),
                    ),
                    child: Icon(
                      isDone || isCurrent
                          ? Icons.check_rounded
                          : Icons.circle_outlined,
                      color: color,
                      size: isCurrent ? 14 : 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    status == 'In Progress' ? 'In\nProgress' : status,
                    style: AppTheme.captionStyle.copyWith(
                      fontSize: 10,
                      color: isCurrent ? color : AppTheme.textSecondary,
                      fontWeight:
                          isCurrent ? FontWeight.w600 : FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            }),
          ),
        ).animate(delay: 250.ms).fadeIn(duration: 300.ms),
      ],
    );
  }

  Widget _buildSyncIndicator() {
    final isSynced = _incident.isSynced;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSynced
                ? AppTheme.low.withOpacity(0.1)
                : AppTheme.medium.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSynced
                  ? AppTheme.low.withOpacity(0.3)
                  : AppTheme.medium.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSynced ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                color: isSynced ? AppTheme.low : AppTheme.medium,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                isSynced ? '✓ Synced' : '⏳ Pending Sync',
                style: AppTheme.captionStyle.copyWith(
                  color: isSynced ? AppTheme.low : AppTheme.medium,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate(delay: 300.ms).fadeIn(duration: 300.ms);
  }

  Widget _buildAdminSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.admin_panel_settings_rounded,
                  color: AppTheme.primaryAccent, size: 18),
              const SizedBox(width: 8),
              Text(
                'Admin Actions',
                style: AppTheme.titleStyle.copyWith(
                    fontSize: 15, color: AppTheme.primaryAccent),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Status dropdown
          Text('Change Status', style: AppTheme.labelStyle),
          const SizedBox(height: 8),
          _buildDropdown<String>(
            value: _selectedStatus,
            items: ['Reported', 'In Progress', 'Resolved'],
            onChanged: (val) => setState(() => _selectedStatus = val!),
          ),

          const SizedBox(height: 14),

          // Priority dropdown
          Text('Change Priority', style: AppTheme.labelStyle),
          const SizedBox(height: 8),
          _buildDropdown<String>(
            value: _selectedPriority,
            items: ['Low', 'Medium', 'High', 'Critical'],
            onChanged: (val) => setState(() => _selectedPriority = val!),
          ),

          const SizedBox(height: 14),

          // Assign responder
          Text('Assign Responder', style: AppTheme.labelStyle),
          const SizedBox(height: 8),
          TextFormField(
            controller: _responderController,
            style: AppTheme.bodyStyle,
            decoration: InputDecoration(
              hintText: 'Enter responder name',
              prefixIcon: const Icon(Icons.person_rounded,
                  color: AppTheme.textSecondary, size: 18),
            ),
          ),

          const SizedBox(height: 18),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveChanges,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Save Changes'),
            ),
          ),
        ],
      ).animate(delay: 350.ms).fadeIn(duration: 300.ms).slideY(begin: 0.05),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        dropdownColor: AppTheme.surface,
        underline: const SizedBox.shrink(),
        style: AppTheme.bodyStyle,
        items: items
            .map((item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text('$item'),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

extension _DetailsExtensions on _IncidentDetailsScreenState {
  Widget _buildImageCard() {
    final bytes = base64Decode(_incident.imageBase64!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Attached Photo',
            style: AppTheme.labelStyle.copyWith(fontSize: 13)),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            bytes,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 80,
              color: AppTheme.surface,
              child: Center(
                child: Text('Image unavailable',
                    style: AppTheme.captionStyle),
              ),
            ),
          ),
        ),
      ],
    ).animate(delay: 230.ms).fadeIn(duration: 300.ms);
  }

  Widget _buildDeleteButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.delete_forever_rounded,
            color: AppTheme.critical, size: 18),
        label: Text(
          'Delete Incident',
          style: AppTheme.bodyStyle.copyWith(
            color: AppTheme.critical,
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: () => _confirmAndDelete(context),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: BorderSide(color: AppTheme.critical.withOpacity(0.6)),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ).animate(delay: 400.ms).fadeIn(duration: 300.ms);
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Incident',
            style: AppTheme.titleStyle
                .copyWith(fontSize: 17, color: AppTheme.critical)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This action cannot be undone.',
                style: AppTheme.subtitleStyle),
            const SizedBox(height: 8),
            Text(_incident.title,
                style:
                    AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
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
    if (confirmed == true && context.mounted) {
      await context.read<IncidentProvider>().deleteIncident(_incident.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

