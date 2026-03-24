import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/doctor_data_service.dart';
import '../../services/patient_data_service.dart';
import '../../services/profile_avatar_service.dart';

class EditProfileScreen extends StatefulWidget {
  final bool isDoctor;

  const EditProfileScreen({super.key, this.isDoctor = false});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _specializationController = TextEditingController();
  final _yearsOfPracticeController = TextEditingController();
  String? _selectedGender;
  String? _avatarUrl;
  Uint8List? _pickedImageBytes;
  String? _pickedImageName;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _specializationController.dispose();
    _yearsOfPracticeController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = widget.isDoctor
          ? await DoctorDataService.fetchDoctorProfile()
          : await PatientDataService.fetchPatientProfile();
      if (!mounted) return;
      _nameController.text = (profile?['full_name'] ?? '').toString();
      _emailController.text = (profile?['email'] ?? '').toString();
      _phoneController.text = (profile?['phone'] ?? '').toString();
      _addressController.text = (profile?['address'] ?? '').toString();
      _selectedGender = profile?['gender']?.toString();
      _avatarUrl = profile?['avatar_url']?.toString();
      if (widget.isDoctor) {
        _specializationController.text =
            (profile?['specialization'] ?? '').toString();
        final yp = profile?['years_of_practice'];
        if (yp != null) {
          _yearsOfPracticeController.text = yp.toString();
        }
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load profile data.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickProfilePhoto() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 88,
    );
    if (xfile == null || !mounted) return;
    final bytes = await xfile.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedImageBytes = bytes;
      _pickedImageName = xfile.name;
    });
  }

  Future<void> _handleSave() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      String? avatarUrl = _avatarUrl;
      if (_pickedImageBytes != null) {
        avatarUrl = await ProfileAvatarService.uploadProfilePhoto(
          _pickedImageBytes!,
          originalFileName: _pickedImageName,
        );
      }

      if (widget.isDoctor) {
        final yStr = _yearsOfPracticeController.text.trim();
        int? yearsOfPractice;
        if (yStr.isNotEmpty) {
          yearsOfPractice = int.tryParse(yStr);
          if (yearsOfPractice == null) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Years of practice must be a whole number.'),
                backgroundColor: Color(0xFFEF4444),
              ),
            );
            setState(() => _isSaving = false);
            return;
          }
        }
        await DoctorDataService.upsertDoctorProfile({
          'full_name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'address': _addressController.text.trim(),
          'gender': _selectedGender,
          'specialization': _specializationController.text.trim(),
          if (yearsOfPractice != null) 'years_of_practice': yearsOfPractice,
          if (avatarUrl != null && avatarUrl.isNotEmpty) 'avatar_url': avatarUrl,
        });
      } else {
        await PatientDataService.upsertPatientProfile({
          'full_name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'address': _addressController.text.trim(),
          'gender': _selectedGender,
          'role': 'patient',
          if (avatarUrl != null && avatarUrl.isNotEmpty) 'avatar_url': avatarUrl,
        });
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: Color(0xFF059669),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final raw = e.toString();
      final isBucketMissing = raw.contains('Bucket not found') ||
          raw.contains('statusCode: 404') && raw.contains('Storage');
      final message = isBucketMissing
          ? 'Storage bucket "${ProfileAvatarService.bucket}" is missing. '
              'Create it in Supabase (Storage → New bucket, public) or run '
              'docs/SUPABASE_AVATARS_STORAGE.sql in the SQL Editor.'
          : raw;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    double wp(double percentage) => width * percentage / 100;
    double hp(double percentage) => height * percentage / 100;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(wp(6)),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: hp(2)),

              // Profile Photo
              Center(
                child: GestureDetector(
                  onTap: _isSaving ? null : _pickProfilePhoto,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: wp(12),
                        backgroundColor: const Color(0xFFE6E9F4),
                        backgroundImage: _pickedImageBytes != null
                            ? MemoryImage(_pickedImageBytes!)
                            : (_avatarUrl != null &&
                                    _avatarUrl!.trim().isNotEmpty)
                                ? NetworkImage(_avatarUrl!.trim())
                                : null,
                        child: _pickedImageBytes == null &&
                                (_avatarUrl == null ||
                                    _avatarUrl!.trim().isEmpty)
                            ? Icon(
                                Icons.person_rounded,
                                size: wp(12),
                                color: const Color(0xFF4A5568),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.all(wp(1.5)),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(
                            Icons.camera_alt_rounded,
                            size: wp(4),
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: hp(1)),
              Center(
                child: TextButton(
                  onPressed: _isSaving ? null : _pickProfilePhoto,
                  child: const Text('Change photo'),
                ),
              ),
              SizedBox(height: hp(4)),

              // Text Fields
              buildLabel('Full Name'),
              SizedBox(height: hp(1)),
              buildTextField(
                _nameController,
                'Enter your full name',
                prefixIcon: Icons.person_rounded,
              ),
              SizedBox(height: hp(2)),

              buildLabel('Email'),
              SizedBox(height: hp(1)),
              buildTextField(
                _emailController,
                'Enter your email',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_rounded,
              ),
              SizedBox(height: hp(2)),

              buildLabel('Phone Number'),
              SizedBox(height: hp(1)),
              buildTextField(
                _phoneController,
                'Enter your phone number',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone,
              ),
              SizedBox(height: hp(2)),

              buildLabel('Gender (Optional)'),
              SizedBox(height: hp(1)),
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedGender ?? ''),
                initialValue: _selectedGender,
                decoration: InputDecoration(
                  hintText: 'Select your gender',
                  prefixIcon: Icon(Icons.person_outline_rounded, size: wp(5)),
                ),
                items: ['Male', 'Female', 'Other'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedGender = newValue;
                  });
                },
              ),
              SizedBox(height: hp(2)),

              buildLabel('Address'),
              SizedBox(height: hp(1)),
              buildTextField(
                _addressController,
                'Enter your address',
                maxLines: 2,
                prefixIcon: Icons.location_on_rounded,
                optional: true,
              ),
              SizedBox(height: hp(2)),

              if (widget.isDoctor) ...[
                buildLabel('Specialization'),
                SizedBox(height: hp(1)),
                buildTextField(
                  _specializationController,
                  'Enter your specialization',
                  prefixIcon: Icons.medical_services_rounded,
                ),
                SizedBox(height: hp(2)),
                buildLabel('Years of practice (optional)'),
                SizedBox(height: hp(1)),
                TextFormField(
                  controller: _yearsOfPracticeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'e.g. 5',
                    prefixIcon: const Icon(Icons.timelapse_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return null;
                    final n = int.tryParse(v);
                    if (n == null || n < 0) {
                      return 'Enter a valid number of years';
                    }
                    return null;
                  },
                ),
                SizedBox(height: hp(2)),
                Text(
                  'Clinic and license are kept from your verification records.',
                  style: TextStyle(
                    fontSize: wp(3),
                    color: const Color(0xFF718096),
                  ),
                ),
                SizedBox(height: hp(2)),
              ],

              // Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    padding: EdgeInsets.symmetric(vertical: hp(2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Save Changes',
                          style: TextStyle(
                            fontSize: wp(4),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              SizedBox(height: hp(1)),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: hp(2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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

  Widget buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w500,
        color: Color(0xFF2C3E50),
      ),
    );
  }

  Widget buildTextField(
    TextEditingController controller,
    String hintText, {
    TextInputType keyboardType = TextInputType.text,
    IconData? prefixIcon,
    int maxLines = 1,
    bool optional = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
      ),
      validator: (value) {
        if (optional && (value == null || value.trim().isEmpty)) {
          return null;
        }
        if (value == null || value.isEmpty) {
          return 'Please enter ${hintText.toLowerCase()}';
        }
        if (keyboardType == TextInputType.emailAddress &&
            !value.contains('@')) {
          return 'Please enter a valid email';
        }
        return null;
      },
    );
  }
}
