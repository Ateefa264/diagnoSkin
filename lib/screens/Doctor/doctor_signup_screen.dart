import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/auth_service.dart';
import '../../utils/phone_validation.dart';
import '../authentication/login_screen.dart';

class DoctorSignupScreen extends StatefulWidget {
  const DoctorSignupScreen({super.key});

  @override
  State<DoctorSignupScreen> createState() => _DoctorSignupScreenState();
}

class _DoctorSignupScreenState extends State<DoctorSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cnicController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedGender;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _hasSpecialization = false;
  bool _isLoading = false;

  // File upload states
  String? _medicalLicenseName;
  String? _degreeCertificateName;
  String? _cnicFileName;
  String? _specializationCertificateName;
  Uint8List? _medicalLicenseBytes;
  Uint8List? _degreeCertificateBytes;
  Uint8List? _cnicFileBytes;
  Uint8List? _specializationCertificateBytes;

  @override
  void dispose() {
    _cnicController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickFile({
    required void Function(String) onNamePicked,
    required void Function(Uint8List) onBytesPicked,
  }) async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    final file = res?.files.single;
    if (file == null) return;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not read selected file. Please try again.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    setState(() {
      onNamePicked(file.name);
      onBytesPicked(bytes);
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected: ${file.name}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    if (_medicalLicenseName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload medical license')),
      );
      return;
    }
    if (_degreeCertificateName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload degree certificate')),
      );
      return;
    }
    if (_cnicFileName == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please upload CNIC')));
      return;
    }
    if (_hasSpecialization && _specializationCertificateName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload specialization certificate'),
        ),
      );
      return;
    }
    if (_medicalLicenseBytes == null ||
        _degreeCertificateBytes == null ||
        _cnicFileBytes == null ||
        (_hasSpecialization && _specializationCertificateBytes == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please re-select required documents.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final res = await AuthService.signUpDoctor(
        email: _emailController.text,
        password: _passwordController.text,
        cnic: _cnicController.text,
        phone: _phoneController.text,
        gender: _selectedGender ?? '',
        medicalLicenseFile: _medicalLicenseName!,
        degreeCertificateFile: _degreeCertificateName!,
        cnicDocumentFile: _cnicFileName!,
        hasSpecialization: _hasSpecialization,
        specializationCertificateFile: _specializationCertificateName,
      );
      final user = res.session?.user ?? res.user;
      if (user == null) {
        throw Exception('Account created but user session is missing.');
      }

      // Upload files to Supabase Storage and persist their real paths.
      // Note: requires an authenticated session (email-confirmation flow may delay this).
      if (res.session != null) {
        final medicalPath = await AuthService.uploadDoctorDocument(
          doctorId: user.id,
          docType: 'medical_license',
          fileName: _medicalLicenseName!,
          bytes: _medicalLicenseBytes!,
        );
        final degreePath = await AuthService.uploadDoctorDocument(
          doctorId: user.id,
          docType: 'degree_certificate',
          fileName: _degreeCertificateName!,
          bytes: _degreeCertificateBytes!,
        );
        final cnicPath = await AuthService.uploadDoctorDocument(
          doctorId: user.id,
          docType: 'cnic_document',
          fileName: _cnicFileName!,
          bytes: _cnicFileBytes!,
        );
        String? specializationPath;
        if (_hasSpecialization) {
          specializationPath = await AuthService.uploadDoctorDocument(
            doctorId: user.id,
            docType: 'specialization_certificate',
            fileName: _specializationCertificateName!,
            bytes: _specializationCertificateBytes!,
          );
        }
        await AuthService.upsertDoctorVerificationRecord(
          doctorId: user.id,
          email: user.email,
          cnic: _cnicController.text.trim(),
          phone: _phoneController.text.trim(),
          gender: _selectedGender ?? '',
          medicalLicenseFile: medicalPath,
          degreeCertificateFile: degreePath,
          cnicDocumentFile: cnicPath,
          hasSpecialization: _hasSpecialization,
          specializationCertificateFile: specializationPath,
          status: 'pending',
        );
      }

      if (!mounted) return;

      if (res.session != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Account created. Check your email to confirm, then sign in as Doctor.',
            ),
            backgroundColor: Color(0xFF059669),
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'If email confirmation is required, document upload happens after first authenticated login.',
            ),
          ),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthService.mapAuthError(e)),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text('Doctor Sign Up'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFDF7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_hospital_rounded,
                        color: Color(0xFF059669),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: const Text(
                          'Create your professional account',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF065F46),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Personal Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 16),

                // CNIC
                const Text(
                  'CNIC Number',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _cnicController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'Enter your CNIC (e.g., 12345-1234567-1)',
                    prefixIcon: Icon(Icons.badge_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your CNIC';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Email
                const Text(
                  'Email',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Enter your professional email',
                    prefixIcon: Icon(Icons.email_rounded),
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
                const SizedBox(height: 20),

                // Phone Number
                const Text(
                  'Phone Number',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    hintText: 'Enter your phone number (digits only)',
                    prefixIcon: Icon(Icons.phone_rounded),
                  ),
                  validator: validatePhoneDigitsOnly,
                ),
                const SizedBox(height: 20),

                // Gender
                const Text(
                  'Gender',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: const InputDecoration(
                    hintText: 'Select your gender',
                    prefixIcon: Icon(Icons.person_outline_rounded),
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
                  validator: (value) {
                    if (value == null) {
                      return 'Please select your gender';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Password
                const Text(
                  'Password',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: 'Create a strong password',
                    prefixIcon: const Icon(Icons.lock_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (value.length < 8) {
                      return 'Password must be at least 8 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Confirm Password
                const Text(
                  'Confirm Password',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  decoration: InputDecoration(
                    hintText: 'Confirm your password',
                    prefixIcon: const Icon(Icons.lock_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // Documents Section
                const Text(
                  'Required Documents',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 16),

                // Medical License
                _buildFileUploadCard(
                  icon: Icons.medical_information_rounded,
                  title: 'Medical License Certificate',
                  subtitle: 'Upload your valid medical license',
                  fileName: _medicalLicenseName,
                  onTap: () => _pickFile(
                    onNamePicked: (name) => _medicalLicenseName = name,
                    onBytesPicked: (bytes) => _medicalLicenseBytes = bytes,
                  ),
                ),
                const SizedBox(height: 12),

                // Degree Certificate
                _buildFileUploadCard(
                  icon: Icons.school_rounded,
                  title: 'Degree Certificate',
                  subtitle: 'Upload your medical degree',
                  fileName: _degreeCertificateName,
                  onTap: () => _pickFile(
                    onNamePicked: (name) => _degreeCertificateName = name,
                    onBytesPicked: (bytes) => _degreeCertificateBytes = bytes,
                  ),
                ),
                const SizedBox(height: 12),

                // CNIC Upload
                _buildFileUploadCard(
                  icon: Icons.credit_card_rounded,
                  title: 'CNIC (Identity Proof)',
                  subtitle: 'Upload your national identity card',
                  fileName: _cnicFileName,
                  onTap: () => _pickFile(
                    onNamePicked: (name) => _cnicFileName = name,
                    onBytesPicked: (bytes) => _cnicFileBytes = bytes,
                  ),
                ),
                const SizedBox(height: 20),

                // Specialization Checkbox
                CheckboxListTile(
                  value: _hasSpecialization,
                  onChanged: (value) {
                    setState(() {
                      _hasSpecialization = value ?? false;
                      if (!_hasSpecialization) {
                        _specializationCertificateName = null;
                        _specializationCertificateBytes = null;
                      }
                    });
                  },
                  title: const Text(
                    'I have a specialization',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  activeColor: const Color(0xFF059669),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                ),

                if (_hasSpecialization) ...[
                  const SizedBox(height: 12),
                  _buildFileUploadCard(
                    icon: Icons.workspace_premium_rounded,
                    title: 'Specialization Certificate',
                    subtitle: 'Upload your specialization certificate',
                    fileName: _specializationCertificateName,
                    onTap: () => _pickFile(
                      onNamePicked: (name) =>
                          _specializationCertificateName = name,
                      onBytesPicked: (bytes) =>
                          _specializationCertificateBytes = bytes,
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                // Sign Up Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSignup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Create Doctor Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileUploadCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String? fileName,
    required VoidCallback onTap,
  }) {
    final bool hasFile = fileName != null;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: hasFile ? const Color(0xFF059669) : const Color(0xFFE2E8F0),
          width: hasFile ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hasFile
                      ? const Color(0xFFDCFDF7)
                      : const Color(0xFFF1F3F7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: hasFile
                      ? const Color(0xFF059669)
                      : const Color(0xFF718096),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasFile ? fileName : subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: hasFile
                            ? const Color(0xFF059669)
                            : const Color(0xFF718096),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                hasFile
                    ? Icons.check_circle_rounded
                    : Icons.upload_file_rounded,
                color: hasFile
                    ? const Color(0xFF059669)
                    : const Color(0xFF718096),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
