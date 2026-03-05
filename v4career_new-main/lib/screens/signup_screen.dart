import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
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

  // Signup controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _rePasswordController = TextEditingController();

  // 6-box OTP controllers + focus nodes
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes =
      List.generate(6, (_) => FocusNode());

  final Color _buttonOrange = const Color(0xFFF17326);
  final Color _accentCyan = const Color(0xFF42B7E2);

  String get _otpValue => _otpControllers.map((c) => c.text).join();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _rePasswordController.dispose();
    for (final c in _otpControllers) c.dispose();
    for (final f in _otpFocusNodes) f.dispose();
    super.dispose();
  }

  Future<void> _getOtp() async {
    if (_formKey.currentState!.validate()) {
      try {
        final fullName = "${_firstNameController.text} ${_lastNameController.text}";
        final result = await ApiService.signupInitial(
          fullName,
          _emailController.text,
          _phoneController.text,
          _passwordController.text,
        );

        if (result['message'] == 'OTP sent successfully') {
          setState(() => _isOtpSent = true);
          Future.delayed(const Duration(milliseconds: 100), () {
            _otpFocusNodes[0].requestFocus();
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
          SnackBar(content: Text("Connection failed: $e")),
        );
      }
    }
  }

  Future<void> _verifyAndSignup() async {
    final otp = _otpValue;
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter all 6 digits")),
      );
      return;
    }
    try {
      final result =
          await ApiService.verifyOtp(_phoneController.text, otp);

      if (result['message'] == 'Signup successful') {
        final prefs = await SharedPreferences.getInstance();
        if (result['token'] != null) {
          await prefs.setString('token', result['token']);
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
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

  // ── Desktop LEFT panel: logo + tagline, vertically centered ─────────────
  Widget _buildDesktopLeftPanel() {
    return Center(
      child: const V4Logo(
        height: 180,
        crossAxisAlignment: CrossAxisAlignment.center,
      ),
    );
  }

  // ── Underline-style text field ────────────────────────────────────────────
  Widget _buildUnderlineField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      style: GoogleFonts.openSans(fontSize: 15, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.openSans(color: Colors.black45, fontSize: 15),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Icon(icon, color: Colors.black45, size: 22),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFCCCCCC), width: 1.2),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF42B7E2), width: 2),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent, width: 1.2),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
      validator: validator ??
          (value) {
            if (value == null || value.isEmpty) return "Field required";
            return null;
          },
    );
  }

  // ── 6-digit OTP boxes ─────────────────────────────────────────────────────
  Widget _buildOtpBoxes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Enter the 6-digit OTP sent to your email",
          style: GoogleFonts.openSans(
            fontSize: 14,
            color: const Color(0xFF345876),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, (index) {
            return Container(
              width: 48,
              height: 56,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: _otpFocusNodes[index].hasFocus
                      ? _accentCyan
                      : Colors.grey[300]!,
                  width: _otpFocusNodes[index].hasFocus ? 2 : 1.5,
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _otpControllers[index],
                focusNode: _otpFocusNodes[index],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                style: GoogleFonts.openSans(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF345876),
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  setState(() {});
                  if (value.isNotEmpty && index < 5) {
                    _otpFocusNodes[index + 1].requestFocus();
                  }
                  if (value.isEmpty && index > 0) {
                    _otpFocusNodes[index - 1].requestFocus();
                  }
                },
                onTap: () => setState(() {}),
              ),
            );
          }),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  // ── Desktop RIGHT panel ───────────────────────────────────────────────────
  Widget _buildDesktopRightPanel() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              "Join V4Career",
              style: GoogleFonts.openSans(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            // Subtitle
            Text(
              "Build your career with 27+ yrs of IT experience. Access world-class courses and placement support.",
              style: GoogleFonts.openSans(
                fontSize: 13,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            // Form
            Form(
              key: _formKey,
              child: _isOtpSent
                  ? _buildOtpBoxes()
                  : Column(
                      children: [
                        _buildUnderlineField(
                          _firstNameController,
                          "First Name",
                          Icons.person_outline,
                        ),
                        const SizedBox(height: 20),
                        _buildUnderlineField(
                          _lastNameController,
                          "Last Name",
                          Icons.person_outline,
                        ),
                        const SizedBox(height: 20),
                        _buildUnderlineField(
                          _emailController,
                          "Email ID",
                          Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) return "Field required";
                            if (!v.contains('@')) return "Enter valid email";
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        _buildUnderlineField(
                          _phoneController,
                          "Phone Number",
                          Icons.phone_android_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 20),
                        _buildUnderlineField(
                          _passwordController,
                          "Password",
                          Icons.lock_outline,
                          isPassword: true,
                        ),
                        const SizedBox(height: 20),
                        _buildUnderlineField(
                          _rePasswordController,
                          "Re-enter Password",
                          Icons.lock_clock_outlined,
                          isPassword: true,
                          validator: (v) {
                            if (v == null || v.isEmpty) return "Field required";
                            if (v != _passwordController.text) {
                              return "Passwords do not match";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
            ),

            // Button
            if (!_isOtpSent)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _getOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _buttonOrange,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4)),
                    elevation: 0,
                  ),
                  child: Text(
                    "Get OTP",
                    style: GoogleFonts.openSans(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              )
            else ...[
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _verifyAndSignup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _buttonOrange,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4)),
                    elevation: 0,
                  ),
                  child: Text(
                    "Signup",
                    style: GoogleFonts.openSans(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () {
                    for (final c in _otpControllers) c.clear();
                    setState(() => _isOtpSent = false);
                  },
                  child: const Text("Edit Details",
                      style: TextStyle(color: Color(0xFF345876))),
                ),
              ),
            ],

            const SizedBox(height: 20),
            // Already have an account
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Already have an account? ",
                    style: GoogleFonts.openSans(
                        color: Colors.black54, fontSize: 13),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      "Sign In",
                      style: GoogleFonts.openSans(
                        color: _buttonOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Mobile: original stacked layout ─────────────────────────────────────
  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const V4Logo(
                    height: 180, crossAxisAlignment: CrossAxisAlignment.center),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: _isOtpSent
                      ? _buildOtpBoxes()
                      : Column(
                          children: [
                            _buildUnderlineField(_firstNameController,
                                "First Name", Icons.person_outline),
                            const SizedBox(height: 16),
                            _buildUnderlineField(_lastNameController,
                                "Last Name", Icons.person_outline),
                            const SizedBox(height: 16),
                            _buildUnderlineField(
                              _emailController,
                              "Email ID",
                              Icons.mail_outline,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),
                            _buildUnderlineField(
                              _phoneController,
                              "Phone Number",
                              Icons.phone_android_outlined,
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 16),
                            _buildUnderlineField(_passwordController,
                                "Password", Icons.lock_outline,
                                isPassword: true),
                            const SizedBox(height: 16),
                            _buildUnderlineField(
                              _rePasswordController,
                              "Re-enter Password",
                              Icons.lock_clock_outlined,
                              isPassword: true,
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return "Field required";
                                }
                                if (v != _passwordController.text) {
                                  return "Passwords do not match";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                ),
              ],
            ),
          ),
          if (!_isOtpSent)
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _getOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _buttonOrange,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero),
                  elevation: 0,
                ),
                child: Text("Get OTP",
                    style: GoogleFonts.openSans(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
              ),
            )
          else ...[
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _verifyAndSignup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _buttonOrange,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero),
                  elevation: 0,
                ),
                child: Text("Signup",
                    style: GoogleFonts.openSans(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
              ),
            ),
            TextButton(
              onPressed: () {
                for (final c in _otpControllers) c.clear();
                setState(() => _isOtpSent = false);
              },
              child: const Text("Edit Details",
                  style: TextStyle(color: Color(0xFF345876))),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Already have an account? ",
                  style:
                      GoogleFonts.openSans(color: Colors.black54, fontSize: 14)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text("Sign In",
                    style: GoogleFonts.openSans(
                        color: _buttonOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 800;

          if (isDesktop) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // LEFT: logo + tagline, vertically centered
                Expanded(
                  flex: 5,
                  child: _buildDesktopLeftPanel(),
                ),
                // RIGHT: Join V4Career form
                Expanded(
                  flex: 5,
                  child: _buildDesktopRightPanel(),
                ),
              ],
            );
          }

          return _buildMobileLayout();
        },
      ),
    );
  }
}
