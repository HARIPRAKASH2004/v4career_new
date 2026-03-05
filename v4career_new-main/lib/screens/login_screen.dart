import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'signup_screen.dart';
import 'home_screen.dart';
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

  final Color _bannerBlue = const Color(0xFF345876);
  final Color _buttonOrange = const Color(0xFFF17326);

  Future<void> _login() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter both username and password")),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await ApiService.login(
          _usernameController.text, _passwordController.text);

      if (result['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', result['token']);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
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

  // ── LEFT panel: logo (top-left) + build.png (centered below) ────────────
  Widget _buildLeftPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo pinned to the top-left
        const Padding(
          padding: EdgeInsets.only(left: 32, top: 36),
          child: V4Logo(height: 170),
        ),

        // build.png fills the remaining vertical space, centered
        Expanded(
          child: Center(
            child: Image.asset(
              'assets/build.png',
              height: 240,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }

  // ── RIGHT panel: "Sign In" heading + form (vertically centered) ──────────
  Widget _buildDesktopRightPanel() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Title ────────────────────────────────────────────────────
            Text(
              "Sign In",
              style: GoogleFonts.openSans(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Welcome back to V4Career",
              style: GoogleFonts.openSans(
                fontSize: 13,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 36),

            // ── Username ─────────────────────────────────────────────────
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                hintText: "Username",
                hintStyle: GoogleFonts.openSans(
                    color: Colors.black54, fontWeight: FontWeight.normal),
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(right: 20),
                  child: Icon(Icons.person_outline,
                      color: Colors.black54, size: 26),
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFCCCCCC), width: 1.2),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF42B7E2), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // ── Password ─────────────────────────────────────────────────
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: "Password",
                hintStyle: GoogleFonts.openSans(
                    color: Colors.black54, fontWeight: FontWeight.normal),
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(right: 20),
                  child: Icon(Icons.lock_outline,
                      color: Colors.black54, size: 26),
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFCCCCCC), width: 1.2),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF42B7E2), width: 2),
                ),
              ),
            ),

            // ── Forgot Password ───────────────────────────────────────────
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  "Forgot Password",
                  style: GoogleFonts.openSans(
                      color: Colors.black54, fontSize: 12.5),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // ── Sign In button ────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _buttonOrange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        "Sign In",
                        style: GoogleFonts.openSans(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Sign Up link ──────────────────────────────────────────────
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: GoogleFonts.openSans(
                        color: Colors.black54, fontSize: 13),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SignupScreen()),
                      );
                    },
                    child: Text(
                      "Sign Up",
                      style: GoogleFonts.openSans(
                        color: Colors.black,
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

  // ── Mobile form (stacked, original style) ─────────────────────────────────
  Widget _buildMobileForm() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 80),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            children: [
              TextField(
                controller: _usernameController,
                decoration: InputDecoration(
                  hintText: "Username",
                  hintStyle: GoogleFonts.openSans(
                      color: Colors.black, fontWeight: FontWeight.normal),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(right: 25),
                    child:
                        Icon(Icons.person_outline, color: Colors.black, size: 28),
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide:
                        BorderSide(color: Color(0xFF42B7E2), width: 1.5),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF42B7E2), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: "Password",
                  hintStyle: GoogleFonts.openSans(
                      color: Colors.black, fontWeight: FontWeight.normal),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(right: 15),
                    child:
                        Icon(Icons.lock_outline, color: Colors.black, size: 28),
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide:
                        BorderSide(color: Color(0xFF42B7E2), width: 1.5),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF42B7E2), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    "Forgot Password",
                    style: GoogleFonts.openSans(color: Colors.black, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        SizedBox(
          width: double.infinity,
          height: 65,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _login,
            style: ElevatedButton.styleFrom(
              backgroundColor: _buttonOrange,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero),
              elevation: 0,
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
                    "Sign In",
                    style: GoogleFonts.openSans(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Don't have an account? ",
                style:
                    GoogleFonts.openSans(color: Colors.black54, fontSize: 14),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SignupScreen()),
                  );
                },
                child: Text(
                  "Sign Up",
                  style: GoogleFonts.openSans(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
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
            // ── Desktop: LEFT = logo + build.png | RIGHT = Sign In form ────
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // LEFT column (50%)
                Expanded(
                  flex: 5,
                  child: _buildLeftPanel(),
                ),

                // RIGHT column (50%)
                Expanded(
                  flex: 5,
                  child: _buildDesktopRightPanel(),
                ),
              ],
            );
          }

          // ── Mobile: stacked layout ────────────────────────────────────────
          return SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [V4Logo(height: 170)],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(15, 0),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Image.asset(
                      'assets/build.png',
                      height: 200,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                _buildMobileForm(),
              ],
            ),
          );
        },
      ),
    );
  }
}
