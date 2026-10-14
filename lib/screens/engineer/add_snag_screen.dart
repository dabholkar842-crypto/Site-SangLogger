import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/snag_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/priority_badge.dart';

class AddSnagScreen extends StatefulWidget {
  final AppUser engineer;

  const AddSnagScreen({super.key, required this.engineer});

  @override
  State<AddSnagScreen> createState() => _AddSnagScreenState();
}

class _AddSnagScreenState extends State<AddSnagScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _floorController = TextEditingController();
  final _roomController = TextEditingController();
  final _locationController = TextEditingController();

  String _selectedPriority = SnagPriority.medium;
  String? _selectedWorkerUid;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  bool _isSubmitting = false;
  String _uploadStatusMessage = '';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _floorController.dispose();
    _roomController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to select image: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Capture Defect Photograph',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFF1E40AF)),
                title: const Text('Capture with Camera'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF1E40AF)),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A before-photograph is required to log a snag.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _uploadStatusMessage = 'Uploading before-photo to Firebase Storage...';
    });

    try {
      // 1. Generate temp ID for storage folder
      final tempSnagId = 'snag_${DateTime.now().millisecondsSinceEpoch}';

      // 2. Upload photo to Firebase Storage
      final photoUrl = await StorageService.instance.uploadBeforePhoto(
        snagId: tempSnagId,
        imageFile: _selectedImage!,
      );

      setState(() {
        _uploadStatusMessage = 'Saving snag record to Firestore...';
      });

      // 3. Save snag to Firestore
      final createdSnagId = await FirestoreService.instance.createSnag(
        title: _titleController.text,
        description: _descriptionController.text,
        beforePhotoUrl: photoUrl,
        floor: _floorController.text,
        room: _roomController.text,
        location: _locationController.text,
        priority: _selectedPriority,
        reportedBy: widget.engineer.uid,
        assignedTo: _selectedWorkerUid ?? '',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Snag #$createdSnagId created successfully!'),
            backgroundColor: const Color(0xFF059669),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Submission failed: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _uploadStatusMessage = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E40AF);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Add New Snag'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo Capture Container
              const Text(
                'Before Photograph *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _isSubmitting ? null : _showImageSourceDialog,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedImage == null
                          ? Colors.grey.shade300
                          : primaryBlue,
                      width: _selectedImage == null ? 1 : 2,
                    ),
                  ),
                  child: _selectedImage != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.cached,
                                        size: 14, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text(
                                      'Change Photo',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined,
                                size: 44, color: Colors.grey.shade500),
                            const SizedBox(height: 10),
                            const Text(
                              'Tap to capture or select defect photo',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Required for verification evidence',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              _buildLabel('Defect Title *'),
              TextFormField(
                controller: _titleController,
                enabled: !_isSubmitting,
                decoration: _inputDecoration(
                  hint: 'e.g. Wall plaster cracked near entrance lintel',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Defect title is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              _buildLabel('Defect Description *'),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                enabled: !_isSubmitting,
                decoration: _inputDecoration(
                  hint: 'Detailed observations, defect nature, or instructions',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Description is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Floor & Room
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Floor *'),
                        TextFormField(
                          controller: _floorController,
                          enabled: !_isSubmitting,
                          decoration: _inputDecoration(hint: 'e.g. 1st Floor'),
                          validator: (val) =>
                              val == null || val.trim().isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Room / Area *'),
                        TextFormField(
                          controller: _roomController,
                          enabled: !_isSubmitting,
                          decoration: _inputDecoration(hint: 'e.g. Room 102'),
                          validator: (val) =>
                              val == null || val.trim().isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Specific Location
              _buildLabel('Exact Location *'),
              TextFormField(
                controller: _locationController,
                enabled: !_isSubmitting,
                decoration: _inputDecoration(
                  hint: 'e.g. North partition wall, upper right corner',
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Location is required' : null,
              ),
              const SizedBox(height: 16),

              // Priority Selector
              _buildLabel('Priority Level *'),
              Row(
                children: SnagPriority.all.map((priority) {
                  final isSelected = _selectedPriority == priority;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: _isSubmitting
                            ? null
                            : () => setState(() => _selectedPriority = priority),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryBlue.withValues(alpha: 0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? primaryBlue : Colors.grey.shade300,
                              width: isSelected ? 1.6 : 1,
                            ),
                          ),
                          child: Center(
                            child: PriorityBadge(priority: priority),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Assign Worker
              _buildLabel('Assign Worker'),
              StreamBuilder<List<AppUser>>(
                stream: FirestoreService.instance.streamEligibleWorkers(),
                builder: (context, snapshot) {
                  final workers = snapshot.data ?? [];

                  return DropdownButtonFormField<String>(
                    initialValue: _selectedWorkerUid,
                    isExpanded: true,
                    decoration: _inputDecoration(hint: 'Select eligible worker'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text(
                          'Unassigned (Assign later)',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      ...workers.map((w) {
                        return DropdownMenuItem<String>(
                          value: w.uid,
                          child: Text(
                            '${w.roleDisplayLabel} (${w.email})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }),
                    ],
                    onChanged: _isSubmitting
                        ? null
                        : (val) {
                            setState(() => _selectedWorkerUid = val);
                          },
                  );
                },
              ),
              const SizedBox(height: 28),

              // Upload status indicator
              if (_uploadStatusMessage.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _uploadStatusMessage,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Submit Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const Text(
                        'Processing...',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      )
                    : const Text(
                        'Create Snag & Upload Photo',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      fillColor: Colors.white,
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }
}
