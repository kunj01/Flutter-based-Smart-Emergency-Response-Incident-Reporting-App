import 'dart:async';
import '../models/incident_model.dart';

/// Singleton notification service.
/// Call [showAlert] to push an incident alert to all listeners.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _controller = StreamController<Incident>.broadcast();

  Stream<Incident> get stream => _controller.stream;

  void showAlert(Incident incident) {
    if (!_controller.isClosed) {
      _controller.add(incident);
    }
  }

  void dispose() {
    _controller.close();
  }
}
