import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/incident_model.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

/// Wraps [child] and renders a sliding in-app alert banner
/// whenever [NotificationService] pushes a new incident.
class NotificationOverlay extends StatefulWidget {
  final Widget child;
  const NotificationOverlay({super.key, required this.child});

  @override
  State<NotificationOverlay> createState() => _NotificationOverlayState();
}

class _NotificationOverlayState extends State<NotificationOverlay> {
  Incident? _alert;
  bool _visible = false;
  Timer? _dismissTimer;
  StreamSubscription<Incident>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = NotificationService.instance.stream.listen(_onAlert);
  }

  void _onAlert(Incident incident) {
    if (!mounted) return;
    _dismissTimer?.cancel();
    setState(() {
      _alert = incident;
      _visible = true;
    });
    _dismissTimer = Timer(const Duration(seconds: 4), _dismiss);
  }

  void _dismiss() {
    if (mounted) setState(() => _visible = false);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _dismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_alert != null)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
            top: _visible ? 0 : -140,
            left: 0,
            right: 0,
            child: _AlertBanner(
              incident: _alert!,
              onDismiss: _dismiss,
            ),
          ),
      ],
    );
  }
}

class _AlertBanner extends StatelessWidget {
  final Incident incident;
  final VoidCallback onDismiss;
  const _AlertBanner({required this.incident, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(incident.priority);
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onVerticalDragEnd: (d) {
          if (d.primaryVelocity != null && d.primaryVelocity! < 0) onDismiss();
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 52, 12, 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.97),
                color.withOpacity(0.82),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.45),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              // Pulsing icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(begin: 1, end: 1.15, duration: 600.ms),
              const SizedBox(width: 12),
              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '🚨 ${incident.priority} Incident Reported',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      incident.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: Colors.white70, size: 12),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            incident.location,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Dismiss
              IconButton(
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 20),
                onPressed: onDismiss,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
