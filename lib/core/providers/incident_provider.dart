import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/incident_model.dart';
import '../services/notification_service.dart';
import 'connectivity_provider.dart';

class IncidentProvider extends ChangeNotifier {
  final ConnectivityProvider connectivityProvider;
  List<Incident> _incidents = [];

  // Pagination
  static const int _pageSize = 10;
  int _displayCount = _pageSize;

  IncidentProvider({required this.connectivityProvider}) {
    connectivityProvider.connectionStream.listen((isOnline) {
      if (isOnline) {
        syncPendingIncidents();
      }
    });
  }

  List<Incident> get incidents => List.unmodifiable(_incidents);

  // Pagination getters
  bool get hasMore => getSortedIncidents().length > _displayCount;
  int get displayCount => _displayCount;

  void loadMore() {
    _displayCount += _pageSize;
    notifyListeners();
  }

  void resetPagination() {
    _displayCount = _pageSize;
  }

  // Dashboard Getters
  int get totalIncidents => _incidents.length;

  int get activeIncidents => _incidents
      .where((i) => i.status == 'Reported' || i.status == 'In Progress')
      .length;

  int get resolvedIncidents =>
      _incidents.where((i) => i.status == 'Resolved').length;

  int get criticalIncidents =>
      _incidents.where((i) => i.priority == 'Critical').length;

  int get inProgressIncidents =>
      _incidents.where((i) => i.status == 'In Progress').length;

  Map<String, int> get priorityDistribution {
    final map = <String, int>{
      'Critical': 0,
      'High': 0,
      'Medium': 0,
      'Low': 0,
    };
    for (final incident in _incidents) {
      if (map.containsKey(incident.priority)) {
        map[incident.priority] = map[incident.priority]! + 1;
      }
    }
    return map;
  }

  Map<String, int> get categoryDistribution {
    final map = <String, int>{};
    for (final incident in _incidents) {
      map[incident.category] = (map[incident.category] ?? 0) + 1;
    }
    return map;
  }

  // Priority weight for sorting
  int _priorityWeight(String priority) {
    switch (priority) {
      case 'Critical':
        return 4;
      case 'High':
        return 3;
      case 'Medium':
        return 2;
      case 'Low':
        return 1;
      default:
        return 0;
    }
  }

  // Generate Incident ID
  String generateIncidentId() {
    final year = DateTime.now().year;
    final suffix = const Uuid().v4().substring(0, 4).toUpperCase();
    return 'INC-$year-$suffix';
  }

  // Load incidents from Hive
  Future<void> loadIncidents() async {
    try {
      final box = Hive.box<Incident>('incidents');
      _incidents = box.values.toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Load incidents error: $e');
    }
  }

  // Add incident
  Future<void> addIncident(Incident incident) async {
    try {
      final box = Hive.box<Incident>('incidents');
      final isOnline = connectivityProvider.isOnline;
      final saved = Incident(
        id: incident.id,
        title: incident.title,
        description: incident.description,
        category: incident.category,
        priority: incident.priority,
        status: incident.status,
        location: incident.location,
        reportedAt: incident.reportedAt,
        assignedResponder: incident.assignedResponder,
        isSynced: isOnline,
        imageBase64: incident.imageBase64,
      );
      await box.put(saved.id, saved);
      _incidents.add(saved);

      // Trigger in-app notification for high-priority incidents
      if (saved.priority == 'Critical' || saved.priority == 'High') {
        NotificationService.instance.showAlert(saved);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Add incident error: $e');
      rethrow;
    }
  }

  // Update incident
  Future<void> updateIncident(Incident incident) async {
    try {
      final box = Hive.box<Incident>('incidents');
      await box.put(incident.id, incident);
      final idx = _incidents.indexWhere((i) => i.id == incident.id);
      if (idx != -1) {
        _incidents[idx] = incident;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Update incident error: $e');
      rethrow;
    }
  }

  // Delete incident
  Future<void> deleteIncident(String id) async {
    try {
      final box = Hive.box<Incident>('incidents');
      await box.delete(id);
      _incidents.removeWhere((i) => i.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Delete incident error: $e');
      rethrow;
    }
  }

  // Sync pending incidents
  Future<int> syncPendingIncidents() async {
    try {
      final box = Hive.box<Incident>('incidents');
      final pending = _incidents.where((i) => !i.isSynced).toList();
      for (final incident in pending) {
        final updated = incident.copyWith(isSynced: true);
        await box.put(updated.id, updated);
        final idx = _incidents.indexWhere((i) => i.id == updated.id);
        if (idx != -1) {
          _incidents[idx] = updated;
        }
      }
      if (pending.isNotEmpty) {
        notifyListeners();
      }
      return pending.length;
    } catch (e) {
      debugPrint('Sync error: $e');
      return 0;
    }
  }

  // Get sorted incidents: Critical > High > Medium > Low, then newest first
  List<Incident> getSortedIncidents() {
    final sorted = List<Incident>.from(_incidents);
    sorted.sort((a, b) {
      final priorityCompare =
          _priorityWeight(b.priority) - _priorityWeight(a.priority);
      if (priorityCompare != 0) return priorityCompare;
      return b.reportedAt.compareTo(a.reportedAt);
    });
    return sorted;
  }

  // Get filtered incidents
  List<Incident> getFilteredIncidents({
    String? status,
    String? priority,
    String? category,
    String? query,
  }) {
    var result = getSortedIncidents();

    if (status != null && status != 'All') {
      result = result.where((i) => i.status == status).toList();
    }

    if (priority != null && priority != 'All') {
      result = result.where((i) => i.priority == priority).toList();
    }

    if (category != null && category != 'All') {
      result = result.where((i) => i.category == category).toList();
    }

    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result
          .where((i) =>
              i.id.toLowerCase().contains(q) ||
              i.title.toLowerCase().contains(q) ||
              i.description.toLowerCase().contains(q) ||
              i.location.toLowerCase().contains(q))
          .toList();
    }

    return result;
  }

  // Seed sample data
  Future<void> seedSampleData() async {
    final now = DateTime.now();
    final samples = [
      Incident(
        id: 'INC-2024-A1B2',
        title: 'Student Collapsed in Library',
        description:
            'A student was found unconscious on the second floor of the main library. Campus first responders were alerted immediately. Student is receiving care.',
        category: 'Medical',
        priority: 'Critical',
        status: 'In Progress',
        location: 'Main Library, Floor 2',
        reportedAt: now.subtract(const Duration(minutes: 15)),
        assignedResponder: 'Dr. Mehta',
        isSynced: true,
      ),
      Incident(
        id: 'INC-2024-C3D4',
        title: 'Fire Alarm in Lab Block',
        description:
            'Fire alarm triggered in Lab Block 3 of Science department. Possible electrical fault. Evacuation in progress. Fire department contacted.',
        category: 'Fire',
        priority: 'High',
        status: 'Reported',
        location: 'Science Block, Lab 3',
        reportedAt: now.subtract(const Duration(minutes: 35)),
        assignedResponder: null,
        isSynced: true,
      ),
      Incident(
        id: 'INC-2024-E5F6',
        title: 'Suspicious Person at Gate',
        description:
            'Security guard reported an unidentified individual loitering near the main entrance for over an hour. Person did not have a valid campus ID.',
        category: 'Security',
        priority: 'High',
        status: 'Reported',
        location: 'Main Entrance Gate',
        reportedAt: now.subtract(const Duration(minutes: 50)),
        assignedResponder: null,
        isSynced: true,
      ),
      Incident(
        id: 'INC-2024-G7H8',
        title: 'Minor Slip & Fall',
        description:
            'A student slipped on a wet floor in the cafeteria and sustained minor bruising. First aid administered on-site. Student is stable and conscious.',
        category: 'Medical',
        priority: 'Medium',
        status: 'Resolved',
        location: 'Cafeteria',
        reportedAt: now.subtract(const Duration(hours: 1, minutes: 10)),
        assignedResponder: 'First Aid Team',
        isSynced: true,
      ),
      Incident(
        id: 'INC-2024-I9J0',
        title: 'Power Outage in Hostel',
        description:
            'Complete power outage reported in Hostel Block C affecting over 200 residents. Generator backup has been deployed. Maintenance team on site.',
        category: 'Other',
        priority: 'Medium',
        status: 'In Progress',
        location: 'Hostel Block C',
        reportedAt: now.subtract(const Duration(hours: 1, minutes: 30)),
        assignedResponder: 'Maintenance',
        isSynced: true,
      ),
      Incident(
        id: 'INC-2024-K1L2',
        title: 'Broken Window Reported',
        description:
            'A window pane on the ground floor of the Admin Block has been shattered. Cause unknown. Area has been cordoned off to prevent injury.',
        category: 'Security',
        priority: 'Low',
        status: 'Resolved',
        location: 'Admin Block',
        reportedAt: now.subtract(const Duration(hours: 2)),
        assignedResponder: 'Facility Team',
        isSynced: true,
      ),
    ];

    for (final sample in samples) {
      await addIncident(sample);
    }
  }
}
