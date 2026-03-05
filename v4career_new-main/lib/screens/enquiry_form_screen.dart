import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'course_enrollment_screen.dart';
import '../widgets/logo_triangles.dart';


class EnquiryFormScreen extends StatefulWidget {
  const EnquiryFormScreen({super.key});

  @override
  State<EnquiryFormScreen> createState() => _EnquiryFormScreenState();
}

class _EnquiryFormScreenState extends State<EnquiryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _instController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _expController = TextEditingController();

  String? _selectedQualification;
  String? _selectedCourse;
  String? _selectedGender;
  String _userName = "Student";
  bool _isLoadingUser = true;

  final List<String> _qualifications = ["Graduate", "Post Graduate", "Diploma", "Other"];
  final List<String> _courses = ["Full Stack Development", "Data Science", "Cyber Security", "UI/UX Design"];

  final Color _primaryBlue = const Color(0xFF2C5E7A);
  final Color _accentOrange = const Color(0xFFF18C33);

  @override
  void initState() {
    super.initState();
    _fetchUserInfo();
  }

  Future<void> _fetchUserInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token != null) {
        final profile = await ApiService.getProfile(token);
        if (profile['name'] != null) {
          setState(() {
            _userName = profile['name'];
            _isLoadingUser = false;
          });
        }
      }
    } catch (e) {
      setState(() => _isLoadingUser = false);
    }
  }

  Future<void> _submitEnquiry() async {
    if (_formKey.currentState!.validate()) {
      final data = {
        "fullName": _userName,
        "dob": "1995-01-01", 
        "gender": _selectedGender,
        "highestQualification": _selectedQualification,
        "institution": _instController.text,
        "yearOfPassing": int.tryParse(_yearController.text),
        "interestedCourse": _selectedCourse,
        "experienceYears": int.tryParse(_expController.text),
        "preferredLocation": "TBD"
      };

      try {
        final prefs = await SharedPreferences.getInstance();
        final String? token = prefs.getString('token');

        if (token == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Session error. Please sign up again.")),
          );
          return;
        }

        final result = await ApiService.submitEnquiry(token, data);
        
        if (result['message'] == 'Enquiry details stored successfully') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CourseEnrollmentScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? "Failed to save details")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Connection failed. Check server/IP.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Enquiry Details"),
        backgroundColor: _primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: V4Logo(height: 120)),
              const SizedBox(height: 20),
              _buildSectionTitle("Personal Details"),
              const SizedBox(height: 10),
              _buildDropdown("Gender", ["Male", "Female", "Other"], (val) => setState(() => _selectedGender = val)),
              const SizedBox(height: 16),
              
              _buildSectionTitle("Education Details"),
              const SizedBox(height: 10),
              _buildDropdown("Highest Qualification", _qualifications, (val) => setState(() => _selectedQualification = val)),
              const SizedBox(height: 16),
              _buildTextField(_instController, "Institution Name", Icons.school),
              const SizedBox(height: 16),
              _buildTextField(_yearController, "Year of Passing", Icons.calendar_today, keyboardType: TextInputType.number),
              const SizedBox(height: 16),

              _buildSectionTitle("Career Details"),
              const SizedBox(height: 10),
              _buildDropdown("Interested Course", _courses, (val) => setState(() => _selectedCourse = val)),
              const SizedBox(height: 16),
              _buildTextField(_expController, "Experience (Years)", Icons.work, keyboardType: TextInputType.number),
              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: _submitEnquiry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlue,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Save & Continue", style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _accentOrange),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: _primaryBlue),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) => (value == null || value.isEmpty) ? "Required" : null,
    );
  }

  Widget _buildDropdown(String label, List<String> items, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(Icons.list, color: _primaryBlue),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      validator: (value) => (value == null) ? "Select one" : null,
    );
  }
}

// Final part of the file - removing the old placeholder class

