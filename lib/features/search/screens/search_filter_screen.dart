import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/models/incident_model.dart';
import '../../../core/providers/incident_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../incident/widgets/incident_card.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});
  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _statusFilter = 'All';
  String _priorityFilter = 'All';
  String _categoryFilter = 'All';

  final _statuses = ['All', 'Reported', 'In Progress', 'Resolved'];
  final _priorities = ['All', 'Low', 'Medium', 'High', 'Critical'];
  final _categories = ['All', 'Medical', 'Fire', 'Security', 'Natural Disaster', 'Other'];

  bool get _hasFilters =>
      _statusFilter != 'All' || _priorityFilter != 'All' || _categoryFilter != 'All' || _query.isNotEmpty;

  void _clearAll() {
    setState(() {
      _query = '';
      _searchCtrl.clear();
      _statusFilter = 'All';
      _priorityFilter = 'All';
      _categoryFilter = 'All';
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: Text('Search & Filter', style: AppTheme.titleStyle),
        actions: [
          if (_hasFilters)
            TextButton(
              onPressed: _clearAll,
              child: Text('Clear All', style: AppTheme.captionStyle.copyWith(color: AppTheme.primaryAccent, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      body: Column(children: [
        _buildSearchBar(),
        _buildActiveFilterChips(),
        _buildFilterPanel(),
        Expanded(child: _buildResults()),
      ]),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: _searchCtrl,
        style: AppTheme.bodyStyle,
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: 'Search by ID, title, description, location...',
          prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textSecondary, size: 20),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: AppTheme.textSecondary, size: 18),
                  onPressed: () => setState(() { _query = ''; _searchCtrl.clear(); }),
                )
              : null,
        ),
      ).animate().fadeIn(duration: 300.ms),
    );
  }

  Widget _buildActiveFilterChips() {
    final active = <String>[];
    if (_statusFilter != 'All') active.add('Status: $_statusFilter');
    if (_priorityFilter != 'All') active.add('Priority: $_priorityFilter');
    if (_categoryFilter != 'All') active.add('Category: $_categoryFilter');

    if (active.isEmpty) return const SizedBox(height: 8);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: active.map((label) {
            return Container(
              margin: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(label, style: AppTheme.captionStyle.copyWith(color: AppTheme.primaryAccent, fontSize: 11)),
                deleteIcon: const Icon(Icons.close_rounded, size: 14, color: AppTheme.primaryAccent),
                backgroundColor: AppTheme.primaryAccent.withOpacity(0.1),
                side: BorderSide(color: AppTheme.primaryAccent.withOpacity(0.3)),
                onDeleted: () {
                  setState(() {
                    if (label.startsWith('Status')) _statusFilter = 'All';
                    else if (label.startsWith('Priority')) _priorityFilter = 'All';
                    else _categoryFilter = 'All';
                  });
                },
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
            );
          }).toList(),
        ),
      ).animate().fadeIn(duration: 200.ms),
    );
  }

  Widget _buildFilterPanel() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.glassDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _FilterRow(
          label: 'Status',
          options: _statuses,
          selected: _statusFilter,
          getColor: (s) => s == 'All' ? AppTheme.primaryAccent : AppTheme.statusColor(s),
          onSelect: (v) => setState(() => _statusFilter = v),
        ),
        const SizedBox(height: 10),
        _FilterRow(
          label: 'Priority',
          options: _priorities,
          selected: _priorityFilter,
          getColor: (p) => p == 'All' ? AppTheme.primaryAccent : AppTheme.priorityColor(p),
          onSelect: (v) => setState(() => _priorityFilter = v),
        ),
        const SizedBox(height: 10),
        _FilterRow(
          label: 'Category',
          options: _categories,
          selected: _categoryFilter,
          getColor: (_) => AppTheme.primaryAccent,
          onSelect: (v) => setState(() => _categoryFilter = v),
        ),
      ]),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.05);
  }

  Widget _buildResults() {
    return Consumer<IncidentProvider>(
      builder: (context, provider, _) {
        final results = provider.getFilteredIncidents(
          status: _statusFilter,
          priority: _priorityFilter,
          category: _categoryFilter,
          query: _query,
        );

        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(children: [
              Text(
                'Showing ${results.length} result${results.length == 1 ? '' : 's'}',
                style: AppTheme.subtitleStyle.copyWith(fontWeight: FontWeight.w600),
              ),
            ]),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.search_off_rounded, color: AppTheme.textSecondary, size: 48),
                      const SizedBox(height: 12),
                      Text('No incidents match your search', style: AppTheme.subtitleStyle),
                    ]).animate().fadeIn(duration: 300.ms),
                  )
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: ListView.builder(
                      key: ValueKey('$_query$_statusFilter$_priorityFilter$_categoryFilter'),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                      itemCount: results.length,
                      itemBuilder: (context, index) => IncidentCard(
                        incident: results[index],
                        animationIndex: index,
                      ),
                    ),
                  ),
          ),
        ]);
      },
    );
  }
}

class _FilterRow extends StatelessWidget {
  final String label;
  final List<String> options;
  final String selected;
  final Color Function(String) getColor;
  final ValueChanged<String> onSelect;

  const _FilterRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.getColor,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTheme.captionStyle.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      SizedBox(
        height: 32,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: options.map((opt) {
            final isSelected = opt == selected;
            final color = getColor(opt);
            return GestureDetector(
              onTap: () => onSelect(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? color : Colors.white.withOpacity(0.15)),
                ),
                child: Text(opt, style: AppTheme.captionStyle.copyWith(
                  color: isSelected ? color : AppTheme.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  fontSize: 11,
                )),
              ),
            );
          }).toList(),
        ),
      ),
    ]);
  }
}
