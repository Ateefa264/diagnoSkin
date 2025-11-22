import 'package:flutter/material.dart';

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
    // Sample data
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(wp(6)),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: hp(2)),

              // Profile Photo
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: wp(12),
                      backgroundColor: const Color(0xFFE6E9F4),
                      child: Icon(
                        Icons.person_rounded,
                        size: wp(12),
                        color: const Color(0xFF4A5568),
                      ),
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
                value: _selectedGender,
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

                buildLabel('Clinic Details'),
                SizedBox(height: hp(1)),
                buildTextField(
                  _clinicController,
                  'Enter clinic name',
                  prefixIcon: Icons.local_hospital_rounded,
                ),
                SizedBox(height: hp(2)),

                buildLabel('Medical License Number'),
                SizedBox(height: hp(1)),
                buildTextField(
                  _licenseController,
                  'Enter license number',
                  prefixIcon: Icons.badge_rounded,
                ),
                SizedBox(height: hp(2)),
              ],

              // Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    padding: EdgeInsets.symmetric(vertical: hp(2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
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
