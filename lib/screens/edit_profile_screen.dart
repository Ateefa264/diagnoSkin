import 'package:flutter/material.dart';
import '../utils/responsive.dart';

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
  final _clinicController = TextEditingController();
  final _licenseController = TextEditingController();

  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    // Load existing profile data - replace with actual data
    _nameController.text = widget.isDoctor ? 'Dr. Michael Chen' : 'John Doe';
    _emailController.text = widget.isDoctor
        ? 'dr.chen@diagnoskin.com'
        : 'john.doe@example.com';
    _phoneController.text = '+1 (555) 123-4567';
    _addressController.text = '123 Main St, New York, NY 10001';
    if (widget.isDoctor) {
      _specializationController.text = 'Dermatologist';
      _clinicController.text = 'New York Dermatology Center';
      _licenseController.text = 'DRM-45892-NY';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _specializationController.dispose();
    _clinicController.dispose();
    _licenseController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: Color(0xFF059669),
        ),
      );
      Navigator.pop(context);
    }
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
          'Edit Profile',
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
              // Profile Photo
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: rs(50),
                      backgroundColor: const Color(0xFFE6E9F4),
                      child: Icon(
                        Icons.person_rounded,
                        size: rs(50),
                        color: const Color(0xFF4A5568),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.all(rw(6)),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          size: rs(16),
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: rh(32)),

              // Full Name
              Text(
                'Full Name',
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(8)),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Enter your full name',
                  prefixIcon: Icon(Icons.person_rounded, size: rs(20)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              SizedBox(height: rh(20)),

              // Email
              Text(
                'Email',
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(8)),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Enter your email',
                  prefixIcon: Icon(Icons.email_rounded, size: rs(20)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              SizedBox(height: rh(20)),

              // Phone Number
              Text(
                'Phone Number',
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(8)),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Enter your phone number',
                  prefixIcon: Icon(Icons.phone_rounded, size: rs(20)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  return null;
                },
              ),
              SizedBox(height: rh(20)),

              // Gender (Optional)
              Text(
                'Gender (Optional)',
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(8)),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: InputDecoration(
                  hintText: 'Select your gender',
                  prefixIcon: Icon(Icons.person_outline_rounded, size: rs(20)),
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
              SizedBox(height: rh(20)),

              // Address
              Text(
                'Address',
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(8)),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Enter your address',
                  prefixIcon: Icon(Icons.location_on_rounded, size: rs(20)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your address';
                  }
                  return null;
                },
              ),
              SizedBox(height: rh(20)),

              // Doctor-specific fields
              if (widget.isDoctor) ...[
                Text(
                  'Specialization',
                  style: TextStyle(
                    fontSize: rs(14),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2C3E50),
                  ),
                ),
                SizedBox(height: rh(8)),
                TextFormField(
                  controller: _specializationController,
                  decoration: InputDecoration(
                    hintText: 'Enter your specialization',
                    prefixIcon: Icon(
                      Icons.medical_services_rounded,
                      size: rs(20),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your specialization';
                    }
                    return null;
                  },
                ),
                SizedBox(height: rh(20)),
                Text(
                  'Clinic Details',
                  style: TextStyle(
                    fontSize: rs(14),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2C3E50),
                  ),
                ),
                SizedBox(height: rh(8)),
                TextFormField(
                  controller: _clinicController,
                  decoration: InputDecoration(
                    hintText: 'Enter clinic name',
                    prefixIcon: Icon(
                      Icons.local_hospital_rounded,
                      size: rs(20),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter clinic details';
                    }
                    return null;
                  },
                ),
                SizedBox(height: rh(20)),
                Text(
                  'Medical License Number',
                  style: TextStyle(
                    fontSize: rs(14),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2C3E50),
                  ),
                ),
                SizedBox(height: rh(8)),
                TextFormField(
                  controller: _licenseController,
                  decoration: InputDecoration(
                    hintText: 'Enter license number',
                    prefixIcon: Icon(Icons.badge_rounded, size: rs(20)),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter license number';
                    }
                    return null;
                  },
                ),
                SizedBox(height: rh(20)),
              ],

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    padding: EdgeInsets.symmetric(vertical: rh(16)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(rs(12)),
                    ),
                  ),
                  child: Text(
                    'Save Changes',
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
