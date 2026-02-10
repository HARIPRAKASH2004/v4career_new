import 'package:flutter/material.dart';

class CourseEnrollmentScreen extends StatefulWidget {
  const CourseEnrollmentScreen({super.key});

  @override
  State<CourseEnrollmentScreen> createState() => _CourseEnrollmentScreenState();
}

class _CourseEnrollmentScreenState extends State<CourseEnrollmentScreen> {
  final Color _primaryBlue = const Color(0xFF2C5E7A);
  final Color _accentOrange = const Color(0xFFF18C33);

  final List<Map<String, dynamic>> _courses = [
    {
      "title": "Full Stack Development",
      "duration": "6 Months",
      "price": "₹45,000",
      "image": "https://img.freepik.com/free-vector/full-stack-developer-concept-illustration_114360-1217.jpg",
      "description": "Master frontend and backend with placement assistance."
    },
    {
      "title": "Data Science & AI",
      "duration": "8 Months",
      "price": "₹55,000",
      "image": "https://img.freepik.com/free-vector/data-science-concept-illustration_114360-5201.jpg",
      "description": "Deep dive into data analysis, ML, and AI models."
    },
    {
      "title": "Cyber Security",
      "duration": "4 Months",
      "price": "₹40,000",
      "image": "https://img.freepik.com/free-vector/security-concept-illustration_114360-497.jpg",
      "description": "Learn network security, ethical hacking, and defense."
    },
    {
      "title": "UI/UX Design",
      "duration": "3 Months",
      "price": "₹30,000",
      "image": "https://img.freepik.com/free-vector/ui-ux-design-concept-illustration_114360-647.jpg",
      "description": "Design user-centric interfaces and enhance experiences."
    }
  ];

  void _enrollCourse(String courseTitle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enrollment Successful"),
        content: Text("You have successfully enrolled in $courseTitle. Our advisor will contact you soon!"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Awesome"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Explore Courses"),
        backgroundColor: _primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            decoration: BoxDecoration(
              color: _primaryBlue,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Choose Your Path",
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "Learn from the best career builders in the industry.",
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _courses.length,
              itemBuilder: (context, index) {
                final course = _courses[index];
                return _buildCourseCard(course);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> course) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Image.network(
              course['image'],
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      course['title'],
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      course['price'],
                      style: TextStyle(color: _accentOrange, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
                    const SizedBox(width: 5),
                    Text(course['duration'], style: const TextStyle(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  course['description'],
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () => _enrollCourse(course['title']),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue,
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Enroll Now", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
