import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'signup_screen.dart';
import 'course_enrollment_screen.dart';
import '../services/api_service.dart';
import '../widgets/logo_triangles.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  // Updated colors to match the image more closely
  final Color _primaryBlue = const Color(0xFF3B5D7C); // Darker blue for the banner
  final Color _buttonCyan = const Color(0xFF42B7E2); // Brighter cyan for the sign-in button

  Future<void> _login() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter both username and password")),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await ApiService.login(_usernameController.text, _passwordController.text);
      
      if (result['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', result['token']);
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const CourseEnrollmentScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? "Login failed")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to connect to server")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Column(
            children: [
              // Upper Section (White Background)
              Expanded(
                flex: 4,
                child: Container(
                  color: Colors.white,
                  child: Stack(
                    children: [
                      // Slanted Blue Shape
                      Positioned(
                        right: 0,
                        top: 100,
                        bottom: 40,
                        child: ClipPath(
                          clipper: SlantedClipper(),
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.8,
                            color: _primaryBlue,
                            padding: const EdgeInsets.only(left: 60, right: 30, top: 30, bottom: 30),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "BUILD YOUR\nCAREER",
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 2.0,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "We are the best career builder in the world with 27+ yrs of IT experience",
                                  style: GoogleFonts.openSans(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Logo Section
                      const Positioned(
                        top: 60,
                        left: 30,
                        child: V4Logo(),
                      ),
                    ],
                  ),
                ),
              ),
              // Lower Section (Background Image with Form)
              Expanded(
                flex: 5,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage('https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?ixlib=rb-4.0.3&auto=format&fit=crop&w=1000&q=80'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4), // Overlay to make form readable
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 50.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Username Field
                          TextField(
                            controller: _usernameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: "Username",
                              hintStyle: TextStyle(color: Colors.white70, fontSize: 16),
                              prefixIcon: Icon(Icons.person_outline, color: Colors.white70, size: 28),
                              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30, width: 1.5)),
                              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white, width: 2)),
                              contentPadding: EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                          const SizedBox(height: 30),
                          // Password Field
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: "Password",
                              hintStyle: TextStyle(color: Colors.white70, fontSize: 16),
                              prefixIcon: Icon(Icons.lock_outline, color: Colors.white70, size: 28),
                              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30, width: 1.5)),
                              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white, width: 2)),
                              contentPadding: EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {},
                              child: const Text(
                                "Forgot Password",
                                style: TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Sign In Button
                          SizedBox(
                            width: double.infinity,
                            height: 60,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _buttonCyan,
                                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                                elevation: 0,
                              ),
                              child: _isLoading 
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text(
                                    "Sign In",
                                    style: GoogleFonts.openSans(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Bottom Text
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Don't have an account? ",
                                style: TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const SignupScreen()),
                                  );
                                },
                                child: const Text(
                                  "Sign Up",
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SlantedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    // Start at top, a bit inwards from left
    path.moveTo(size.width * 0.15, 0);
    // Line to top right
    path.lineTo(size.width, 0);
    // Line to bottom right
    path.lineTo(size.width, size.height);
    // Line to bottom inwards from left
    path.lineTo(size.width * 0.15, size.height);
    // Line to the point on the left center
    path.lineTo(0, size.height / 2);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
