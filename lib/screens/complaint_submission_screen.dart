import 'package:flutter/material.dart';
import '../utils/responsive.dart';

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
  String? _selectedFile;

  final List<String> _categories = [
    'Doctor behavior',
    'Wrong diagnosis',
    'App issue',
    'Payment issue',
    'Other',
  ];

  // Mock doctor list - replace with actual data
  final List<String> _doctors = [
    'Dr. Sarah Johnson',
    'Dr. Michael Chen',
    'Dr. Emily Rodriguez',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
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

      // Show success message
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

  void _pickFile() {
    // Simulated file picker - In production, use file_picker package
    setState(() {
      _selectedFile = 'screenshot_${DateTime.now().millisecondsSinceEpoch}.png';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('File selected successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'File a Complaint',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(rw(24)),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: rh(20)),
              Container(
                padding: EdgeInsets.all(rw(12)),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(rs(12)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: rs(20),
                      color: const Color(0xFFEF4444),
                    ),
                    SizedBox(width: rw(12)),
                    Expanded(
                      child: Text(
                        'Please provide accurate information to help us resolve your issue quickly.',
                        style: TextStyle(
                          fontSize: rs(13),
                          color: const Color(0xFF991B1B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: rh(24)),

              // Category
              Text(
                'Category *',
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(8)),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  hintText: 'Select complaint category',
                  prefixIcon: Icon(Icons.category_rounded, size: rs(20)),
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
              SizedBox(height: rh(20)),

              // Doctor Selection (Optional)
              if (_selectedCategory == 'Doctor behavior' ||
                  _selectedCategory == 'Wrong diagnosis') ...[
                Text(
                  'Doctor (Optional)',
                  style: TextStyle(
                    fontSize: rs(14),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2C3E50),
                  ),
                ),
                SizedBox(height: rh(8)),
                DropdownButtonFormField<String>(
                  value: _selectedDoctor,
                  decoration: InputDecoration(
                    hintText: 'Select doctor (if applicable)',
                    prefixIcon: Icon(
                      Icons.local_hospital_rounded,
                      size: rs(20),
                    ),
                  ),
                  items: _doctors.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedDoctor = newValue;
                    });
                  },
                ),
                SizedBox(height: rh(20)),
              ],

              // Description
              Text(
                'Complaint Description *',
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(8)),
              TextFormField(
                controller: _descriptionController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'Please describe your complaint in detail...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: rh(120)),
                    child: Icon(Icons.description_rounded, size: rs(20)),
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
              SizedBox(height: rh(20)),

              // File Upload (Optional)
              Text(
                'Screenshot/Photo (Optional)',
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(8)),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(rs(12)),
                  side: BorderSide(
                    color: _selectedFile != null
                        ? const Color(0xFF059669)
                        : const Color(0xFFE2E8F0),
                    width: _selectedFile != null ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: _pickFile,
                  borderRadius: BorderRadius.circular(rs(12)),
                  child: Padding(
                    padding: EdgeInsets.all(rw(16)),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(rw(12)),
                          decoration: BoxDecoration(
                            color: _selectedFile != null
                                ? const Color(0xFFDCFDF7)
                                : const Color(0xFFF1F3F7),
                            borderRadius: BorderRadius.circular(rs(8)),
                          ),
                          child: Icon(
                            Icons.image_rounded,
                            size: rs(24),
                            color: _selectedFile != null
                                ? const Color(0xFF059669)
                                : const Color(0xFF718096),
                          ),
                        ),
                        SizedBox(width: rw(16)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedFile ?? 'Upload screenshot or photo',
                                style: TextStyle(
                                  fontSize: rs(14),
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF2C3E50),
                                ),
                              ),
                              if (_selectedFile != null) ...[
                                SizedBox(height: rh(4)),
                                Text(
                                  _selectedFile!,
                                  style: TextStyle(
                                    fontSize: rs(12),
                                    color: const Color(0xFF059669),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(
                          _selectedFile != null
                              ? Icons.check_circle_rounded
                              : Icons.upload_file_rounded,
                          color: _selectedFile != null
                              ? const Color(0xFF059669)
                              : const Color(0xFF718096),
                          size: rs(20),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: rh(32)),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    padding: EdgeInsets.symmetric(vertical: rh(16)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(rs(12)),
                    ),
                  ),
                  child: Text(
                    'Submit Complaint',
                    style: TextStyle(
                      fontSize: rs(16),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: rh(12)),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: rh(16)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(rs(12)),
                    ),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: rs(16),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF4A5568),
                    ),
                  ),
                ),
              ),
              SizedBox(height: rh(20)),
            ],
          ),
        ),
      ),
    );
  }
}
