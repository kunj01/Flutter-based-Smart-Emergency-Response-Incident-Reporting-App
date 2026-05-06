import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/models/incident_model.dart';
import '../../../core/providers/incident_provider.dart';
import '../../../core/theme/app_theme.dart';
import 'incident_details_screen.dart';

class ReportIncidentScreen extends StatefulWidget {
  const ReportIncidentScreen({super.key});

  @override
  State<ReportIncidentScreen> createState() => _ReportIncidentScreenState();
}

class _ReportIncidentScreenState extends State<ReportIncidentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  String _selectedCategory = '';
  String _selectedPriority = '';
  bool _isSubmitting = false;
  bool _validationFailed = false;
  bool _fetchingLocation = false;
  String? _imageBase64;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Medical', 'emoji': '🏥', 'icon': Icons.local_hospital_rounded},
    {'name': 'Fire', 'emoji': '🔥', 'icon': Icons.local_fire_department_rounded},
    {'name': 'Security', 'emoji': '🔒', 'icon': Icons.security_rounded},
    {'name': 'Natural Disaster', 'emoji': '🌪', 'icon': Icons.cyclone_rounded},
    {'name': 'Other', 'emoji': '⚠️', 'icon': Icons.warning_amber_rounded},
  ];

  final List<Map<String, dynamic>> _priorities = [
    {
      'name': 'Low',
      'color': AppTheme.low,
      'icon': Icons.arrow_downward_rounded,
      'description': 'Minor issue',
    },
    {
      'name': 'Medium',
      'color': AppTheme.medium,
      'icon': Icons.remove_rounded,
      'description': 'Moderate concern',
    },
    {
      'name': 'High',
      'color': AppTheme.high,
      'icon': Icons.priority_high_rounded,
      'description': 'Urgent attention',
    },
    {
      'name': 'Critical',
      'color': AppTheme.critical,
      'icon': Icons.local_fire_department_rounded,
      'description': 'Immediate response',
    },
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ── GPS ──────────────────────────────────────────────────────────────────

  Future<void> _getLocation() async {
    setState(() => _fetchingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        if (mounted) {
          _showSnack('Location permission denied. Enter location manually.',
              AppTheme.medium);
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      if (mounted) {
        _locationController.text =
            'Lat: ${pos.latitude.toStringAsFixed(5)}, '
            'Lng: ${pos.longitude.toStringAsFixed(5)}';
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Could not get location: $e', AppTheme.critical);
      }
    } finally {
      if (mounted) setState(() => _fetchingLocation = false);
    }
  }

  // ── Image Picker ─────────────────────────────────────────────────────────

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 75,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) {
        setState(() => _imageBase64 = base64Encode(bytes));
      }
    } catch (e) {
      if (mounted) _showSnack('Could not pick image: $e', AppTheme.critical);
    }
  }

  void _removeImage() => setState(() => _imageBase64 = null);

  // ── Submit ───────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    final isValid = _formKey.currentState!.validate() &&
        _selectedCategory.isNotEmpty &&
        _selectedPriority.isNotEmpty;

    if (!isValid) {
      setState(() => _validationFailed = true);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _validationFailed = false);
      });
      if (_selectedCategory.isEmpty || _selectedPriority.isEmpty) {
        _showSnack('Please select a category and priority level',
            AppTheme.critical);
      }
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final provider = context.read<IncidentProvider>();
      final id = provider.generateIncidentId();
      final incident = Incident(
        id: id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        priority: _selectedPriority,
        status: 'Reported',
        location: _locationController.text.trim(),
        reportedAt: DateTime.now(),
        isSynced: false,
        imageBase64: _imageBase64,
      );

      await provider.addIncident(incident);

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showSuccessSheet(incident);
      _resetForm();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showSnack('Error: $e', AppTheme.critical);
    }
  }

  void _resetForm() {
    _titleController.clear();
    _descriptionController.clear();
    _locationController.clear();
    setState(() {
      _selectedCategory = '';
      _selectedPriority = '';
      _imageBase64 = null;
    });
  }

  void _showSuccessSheet(Incident incident) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SuccessBottomSheet(incident: incident),
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
          style: AppTheme.bodyStyle.copyWith(color: Colors.white)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Form(
        key: _formKey,
        child: _validationFailed
            ? _buildFormContent()
                .animate()
                .shakeX(amount: 4, hz: 4, duration: 400.ms)
            : _buildFormContent(),
      ),
    );
  }

  Widget _buildFormContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionHeader(title: 'Incident Details', index: 0),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _titleController,
          label: 'Incident Title',
          hint: 'e.g. Fire in Lab Block',
          icon: Icons.title_rounded,
          validator: (val) {
            if (val == null || val.trim().isEmpty) return 'Title is required';
            if (val.trim().length < 3)
              return 'Title must be at least 3 characters';
            return null;
          },
          animationIndex: 1,
        ),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _descriptionController,
          label: 'Description',
          hint: 'Describe the incident in detail...',
          icon: Icons.description_rounded,
          maxLines: 4,
          validator: (val) {
            if (val == null || val.trim().isEmpty)
              return 'Description is required';
            if (val.trim().length < 10)
              return 'Description must be at least 10 characters';
            return null;
          },
          animationIndex: 2,
        ),

        const SizedBox(height: 24),
        _SectionHeader(title: 'Classification', index: 1),
        const SizedBox(height: 12),

        Text('Category', style: AppTheme.labelStyle)
            .animate(delay: 200.ms)
            .fadeIn(duration: 300.ms),
        const SizedBox(height: 8),
        _buildCategorySelector(),
        const SizedBox(height: 16),

        Text('Priority Level', style: AppTheme.labelStyle)
            .animate(delay: 250.ms)
            .fadeIn(duration: 300.ms),
        const SizedBox(height: 8),
        _buildPrioritySelector(),

        const SizedBox(height: 24),
        _SectionHeader(title: 'Location', index: 2),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _locationController,
          label: 'Location',
          hint: 'e.g. Building A, Room 203',
          icon: Icons.location_on_rounded,
          validator: (val) {
            if (val == null || val.trim().isEmpty)
              return 'Location is required';
            return null;
          },
          animationIndex: 5,
        ),
        const SizedBox(height: 8),
        _buildLocationButton(),

        const SizedBox(height: 24),
        _SectionHeader(title: 'Attachment', index: 3),
        const SizedBox(height: 12),
        _buildImageSection(),

        const SizedBox(height: 32),
        _buildSubmitButton(),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
    int animationIndex = 0,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: AppTheme.bodyStyle,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.textSecondary, size: 18),
      ),
    )
        .animate(
            delay: Duration(milliseconds: 100 + animationIndex * 50))
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.1, duration: 300.ms);
  }

  Widget _buildLocationButton() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _fetchingLocation ? null : _getLocation,
            icon: _fetchingLocation
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppTheme.primaryAccent),
                  )
                : const Icon(Icons.gps_fixed_rounded, size: 16),
            label: Text(
              _fetchingLocation ? 'Getting location...' : 'Use My GPS Location',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryAccent,
              side: BorderSide(
                  color: AppTheme.primaryAccent.withOpacity(0.5)),
              textStyle: AppTheme.captionStyle.copyWith(
                color: AppTheme.primaryAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ).animate(delay: 300.ms).fadeIn(duration: 300.ms);
  }

  Widget _buildImageSection() {
    if (_imageBase64 != null) {
      // Preview
      return Container(
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: AppTheme.primaryAccent.withOpacity(0.4)),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.memory(
                base64Decode(_imageBase64!),
                width: double.infinity,
                height: 160,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: _removeImage,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms).scaleXY(begin: 0.95);
    }

    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.12),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_rounded,
                color: AppTheme.textSecondary, size: 32),
            const SizedBox(height: 8),
            Text('Tap to attach a photo (optional)',
                style: AppTheme.captionStyle),
          ],
        ),
      ),
    ).animate(delay: 350.ms).fadeIn(duration: 300.ms);
  }

  Widget _buildCategorySelector() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat['name'];

          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat['name']),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color:
                    isSelected ? AppTheme.primaryAccent : AppTheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primaryAccent
                      : Colors.white.withOpacity(0.12),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(cat['emoji'],
                      style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    cat['name'],
                    style: AppTheme.captionStyle.copyWith(
                      color: isSelected
                          ? Colors.white
                          : AppTheme.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ).animate(target: isSelected ? 1 : 0).scaleXY(
                  begin: 1,
                  end: 1.05,
                  duration: 150.ms,
                  curve: Curves.easeOut,
                ),
          );
        },
      ),
    ).animate(delay: 150.ms).fadeIn(duration: 300.ms);
  }

  Widget _buildPrioritySelector() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.8,
      ),
      itemCount: _priorities.length,
      itemBuilder: (context, index) {
        final prio = _priorities[index];
        final isSelected = _selectedPriority == prio['name'];
        final color = prio['color'] as Color;

        return GestureDetector(
          onTap: () =>
              setState(() => _selectedPriority = prio['name']),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withOpacity(0.15)
                  : AppTheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? color
                    : Colors.white.withOpacity(0.1),
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.2),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:
                        Icon(prio['icon'], color: color, size: 15),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prio['name'],
                          style: AppTheme.labelStyle.copyWith(
                            color: isSelected
                                ? color
                                : AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          prio['description'],
                          style: AppTheme.captionStyle
                              .copyWith(fontSize: 10),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
            .animate(
                delay: Duration(milliseconds: 200 + index * 40))
            .fadeIn(duration: 300.ms)
            .scaleXY(begin: 0.95, duration: 250.ms);
      },
    );
  }

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: _isSubmitting ? null : _submit,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isSubmitting
                ? [Colors.grey.shade700, Colors.grey.shade600]
                : [
                    const Color(0xFF2563EB),
                    AppTheme.primaryAccent,
                    const Color(0xFF6366F1),
                  ],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryAccent.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: _isSubmitting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.send_rounded,
                        color: Colors.white, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      'Submit Emergency Report',
                      style: AppTheme.bodyStyle.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ).animate(delay: 350.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }
}

// ── Shared sub-widgets ──────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final int index;
  const _SectionHeader({required this.title, required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppTheme.primaryAccent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(title,
            style: AppTheme.titleStyle.copyWith(fontSize: 15)),
      ],
    )
        .animate(delay: Duration(milliseconds: index * 80))
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.05, duration: 300.ms);
  }
}

class _SuccessBottomSheet extends StatelessWidget {
  final Incident incident;
  const _SuccessBottomSheet({required this.incident});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.low.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.low, width: 2),
            ),
            child: const Icon(Icons.check_rounded,
                color: AppTheme.low, size: 36),
          )
              .animate()
              .scaleXY(
                  begin: 0,
                  end: 1,
                  duration: 400.ms,
                  curve: Curves.elasticOut)
              .fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          Text('Report Submitted!',
                  style: AppTheme.titleStyle.copyWith(fontSize: 20))
              .animate(delay: 200.ms)
              .fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.primaryAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: AppTheme.primaryAccent.withOpacity(0.3)),
            ),
            child: Text(
              incident.id,
              style: AppTheme.labelStyle.copyWith(
                color: AppTheme.primaryAccent,
                fontSize: 16,
                letterSpacing: 1.5,
              ),
            ),
          ).animate(delay: 300.ms).fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          Text(
            'Your incident has been recorded and emergency\nresponders have been notified.',
            style: AppTheme.subtitleStyle,
            textAlign: TextAlign.center,
          ).animate(delay: 350.ms).fadeIn(duration: 300.ms),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: BorderSide(
                        color: Colors.white.withOpacity(0.2)),
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    'Report Another',
                    style: AppTheme.bodyStyle
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          IncidentDetailsScreen(incident: incident),
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryAccent,
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    'View Incident',
                    style: AppTheme.bodyStyle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ).animate(delay: 400.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
