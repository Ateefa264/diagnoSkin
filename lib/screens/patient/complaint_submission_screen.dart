import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../services/complaint_attachment_service.dart';
import '../../services/patient_data_service.dart';
import '../../utils/complaint_attachment_pick.dart';

class ComplaintSubmissionScreen extends StatefulWidget {
  const ComplaintSubmissionScreen({super.key});

  @override
  State<ComplaintSubmissionScreen> createState() =>
      _ComplaintSubmissionScreenState();
}

class _ComplaintSubmissionScreenState extends State<ComplaintSubmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  String? _selectedCategory;
  String? _selectedDoctor;
  /// Picked locally; uploaded to Storage only when the user taps Submit.
  Uint8List? _pendingAttachmentBytes;
  String? _pendingAttachmentName;

  final List<String> _categories = [
    'Doctor behavior',
    'Wrong diagnosis',
    'App issue',
    'Payment issue',
    'Other',
  ];

  final List<Map<String, dynamic>> _doctors = [];
  bool _loadingDoctors = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    try {
      final data = await PatientDataService.fetchDoctors();
      if (!mounted) return;
      setState(() {
        _doctors
          ..clear()
          ..addAll(data);
      });
    } finally {
      if (mounted) setState(() => _loadingDoctors = false);
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a category'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
        return;
      }

      setState(() => _submitting = true);
      try {
        String? attachmentUrl;
        if (_pendingAttachmentBytes != null) {
          try {
            attachmentUrl = await ComplaintAttachmentService.upload(
              _pendingAttachmentBytes!,
              originalFileName: _pendingAttachmentName,
            );
          } catch (e) {
            if (mounted) {
              final msg = e.toString();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    msg.contains('Bucket') || msg.contains('bucket')
                        ? 'Storage not set up. Run docs/SUPABASE_COMPLAINT_ATTACHMENTS_STORAGE.sql in Supabase.'
                        : 'Could not upload attachment: $e',
                  ),
                  backgroundColor: const Color(0xFFEF4444),
                ),
              );
            }
            return;
          }
        }

        final selectedDoctor = _doctors.firstWhere(
          (d) => d['full_name'] == _selectedDoctor,
          orElse: () => {},
        );
        await PatientDataService.submitComplaint(
          category: _selectedCategory!,
          description: _descriptionController.text.trim(),
          doctorId: selectedDoctor['id']?.toString(),
          attachmentPath: attachmentUrl,
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not submit complaint: $e'),
              backgroundColor: const Color(0xFFEF4444),
            ),
          );
        }
        return;
      } finally {
        if (mounted) setState(() => _submitting = false);
      }

      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFDF7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF059669),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Complaint Submitted',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          content: const Text(
            'Your complaint has been submitted successfully. We will review it and get back to you soon.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _pickAttachment() async {
    final picked = await pickComplaintImageBytes(context);
    if (picked == null || !mounted) return;
    setState(() {
      _pendingAttachmentBytes = picked.bytes;
      _pendingAttachmentName = picked.name;
    });
  }

  void _clearAttachment() {
    setState(() {
      _pendingAttachmentBytes = null;
      _pendingAttachmentName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    double wp(double percent) => width * percent / 100;
    double hp(double percent) => height * percent / 100;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'File a Complaint',
          style: TextStyle(fontSize: wp(4.5), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(wp(6)),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: hp(2)),

              // Info box
              Container(
                padding: EdgeInsets.all(wp(4)),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(wp(3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: wp(5),
                      color: const Color(0xFFEF4444),
                    ),
                    SizedBox(width: wp(4)),
                    Expanded(
                      child: Text(
                        'Please provide accurate information to help us resolve your issue quickly.',
                        style: TextStyle(
                          fontSize: wp(3.5),
                          color: const Color(0xFF991B1B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: hp(3)),

              // Category
              Text(
                'Category *',
                style: TextStyle(
                  fontSize: wp(3.8),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: hp(1)),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  hintText: 'Select complaint category',
                  prefixIcon: Icon(Icons.category_rounded, size: wp(5)),
                ),
                items: _categories.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a category';
                  }
                  return null;
                },
              ),
              SizedBox(height: hp(2)),

              // Doctor Selection
              if (_selectedCategory == 'Doctor behavior' ||
                  _selectedCategory == 'Wrong diagnosis') ...[
                if (_loadingDoctors)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                Text(
                  'Doctor (Optional)',
                  style: TextStyle(
                    fontSize: wp(3.8),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2C3E50),
                  ),
                ),
                SizedBox(height: hp(1)),
                DropdownButtonFormField<String>(
                  value: _selectedDoctor,
                  decoration: InputDecoration(
                    hintText: 'Select doctor (if applicable)',
                    prefixIcon: Icon(Icons.local_hospital_rounded, size: wp(5)),
                  ),
                  items: _doctors.map((value) {
                    return DropdownMenuItem<String>(
                      value: value['full_name']?.toString() ?? '',
                      child: Text(value['full_name']?.toString() ?? ''),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedDoctor = newValue;
                    });
                  },
                ),
                SizedBox(height: hp(2)),
              ],

              // Description
              Text(
                'Complaint Description *',
                style: TextStyle(
                  fontSize: wp(3.8),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: hp(1)),
              TextFormField(
                controller: _descriptionController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'Please describe your complaint in detail...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: hp(10)),
                    child: Icon(Icons.description_rounded, size: wp(5)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter complaint description';
                  }
                  if (value.length < 20) {
                    return 'Description must be at least 20 characters';
                  }
                  return null;
                },
              ),
              SizedBox(height: hp(2)),

              // File Upload
              Text(
                'Screenshot/Photo (Optional)',
                style: TextStyle(
                  fontSize: wp(3.8),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: hp(1)),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(wp(3)),
                  side: BorderSide(
                    color: _pendingAttachmentBytes != null
                        ? const Color(0xFF059669)
                        : const Color(0xFFE2E8F0),
                    width: _pendingAttachmentBytes != null ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: _submitting ? null : _pickAttachment,
                  borderRadius: BorderRadius.circular(wp(3)),
                  child: Padding(
                    padding: EdgeInsets.all(wp(4)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_pendingAttachmentBytes != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(wp(2)),
                            child: Image.memory(
                              _pendingAttachmentBytes!,
                              width: wp(14),
                              height: wp(14),
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Container(
                            padding: EdgeInsets.all(wp(3)),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F3F7),
                              borderRadius: BorderRadius.circular(wp(2)),
                            ),
                            child: Icon(
                              Icons.image_rounded,
                              size: wp(6),
                              color: const Color(0xFF718096),
                            ),
                          ),
                        SizedBox(width: wp(4)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _pendingAttachmentBytes == null
                                    ? 'Tap to choose screenshot or photo'
                                    : 'Photo selected (uploads when you submit)',
                                style: TextStyle(
                                  fontSize: wp(3.8),
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF2C3E50),
                                ),
                              ),
                              if (_pendingAttachmentName != null) ...[
                                SizedBox(height: hp(0.5)),
                                Text(
                                  _pendingAttachmentName!,
                                  style: TextStyle(
                                    fontSize: wp(3),
                                    color: const Color(0xFF059669),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (_pendingAttachmentBytes != null)
                          IconButton(
                            tooltip: 'Remove',
                            icon: const Icon(Icons.close_rounded),
                            color: const Color(0xFF718096),
                            onPressed: _submitting ? null : _clearAttachment,
                          )
                        else
                          Icon(
                            Icons.upload_file_rounded,
                            color: const Color(0xFF718096),
                            size: wp(5),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: hp(4)),

              // Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    padding: EdgeInsets.symmetric(vertical: hp(2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(wp(3)),
                    ),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Submit Complaint',
                          style: TextStyle(
                            fontSize: wp(4),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              SizedBox(height: hp(1.5)),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: hp(2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(wp(3)),
                    ),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: wp(4),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF4A5568),
                    ),
                  ),
                ),
              ),
              SizedBox(height: hp(3)),
            ],
          ),
        ),
      ),
    );
  }
}
