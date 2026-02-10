import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'enquiry_form_screen.dart';
import '../services/api_service.dart';
import '../widgets/logo_triangles.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isOtpSent = false;
  
  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _rePasswordController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  final Color _primaryBlue = const Color(0xFF3B5D7C);
  final Color _accentCyan = const Color(0xFF42B7E2);

  Future<void> _getOtp() async {
    if (_formKey.currentState!.validate()) {
      try {
        final result = await ApiService.signupInitial(
          _nameController.text,
          _emailController.text,
          _phoneController.text,
          _passwordController.text,
        );
        
        if (result['message'] == 'OTP sent successfully') {
          setState(() {
            _isOtpSent = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("OTP Sent to your email")),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? "Error sending OTP")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to connect to server")),
        );
      }
    }
  }

  Future<void> _verifyAndSignup() async {
    try {
      final result = await ApiService.verifyOtp(_phoneController.text, _otpController.text);
      
      if (result['message'] == 'Signup successful') {
        final prefs = await SharedPreferences.getInstance();
        if (result['token'] != null) {
          await prefs.setString('token', result['token']);
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const EnquiryFormScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? "Invalid OTP")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verification failed")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 60.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const V4Logo(),
              const SizedBox(height: 50),
              Text(
                _isOtpSent ? "Verify OTP" : "Join V4Career",
                style: GoogleFonts.montserrat(
                    fontSize: 28, 
                    fontWeight: FontWeight.bold, 
                    color: _primaryBlue
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Build your career with 27+ yrs of IT experience",
                style: GoogleFonts.openSans(color: Colors.grey[600], fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (!_isOtpSent) ...[
                      _buildTextField(_nameController, "Full Name", Icons.person_outline),
                      const SizedBox(height: 20),
                      _buildTextField(_emailController, "Email ID", Icons.email_outlined),
                      const SizedBox(height: 20),
                      _buildTextField(_phoneController, "Phone Number", Icons.phone_android_outlined, keyboardType: TextInputType.phone),
                      const SizedBox(height: 20),
                      _buildTextField(_passwordController, "Password", Icons.lock_outline, isPassword: true),
                      const SizedBox(height: 20),
                      _buildTextField(_rePasswordController, "Re-enter Password", Icons.lock_clock_outlined, isPassword: true),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _getOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryBlue,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            elevation: 0,
                          ),
                          child: Text("Get OTP", style: GoogleFonts.openSans(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ] else ...[
                      _buildTextField(_otpController, "Enter OTP", Icons.security_outlined, keyboardType: TextInputType.number),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _verifyAndSignup,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _accentCyan,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            elevation: 0,
                          ),
                          child: Text("Signup", style: GoogleFonts.openSans(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _isOtpSent = false),
                        child: Text("Edit Details", style: TextStyle(color: _primaryBlue)),
                      )
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account? ", style: TextStyle(color: Colors.grey)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      "Sign In",
                      style: TextStyle(color: _accentCyan, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isPassword = false, TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      style: GoogleFonts.openSans(fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: _primaryBlue),
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: _primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return "Field required";
        if (label == "Re-enter Password" && value != _passwordController.text) return "Passwords do not match";
        return null;
      },
    );
  }
}

// Placeholder for CourseEnrollmentScreen if context needed or just keep navigation as is for now

