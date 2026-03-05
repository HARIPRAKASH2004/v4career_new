import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _viewDate = DateTime(2026, 2, 1);
  final Set<DateTime> _selectedDates = {};
  String? _selectedSlot;
  bool _isBooking = false;

  final Color _calendarBlue = const Color(0xFF5C85E5);
  final Color _backgroundBlue = const Color(0xFF345876);

  final List<String> _timeSlots = [
    "10:30 - 11:30 AM (IST)",
    "02:00 - 03:00 PM (IST)",
    "08:30 - 09:30 PM (IST)",
  ];

  final List<String> _weekDays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              _calendarBlue.withOpacity(0.3),
              _backgroundBlue,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.black54),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Column(
                      children: [
                        // Pattern Selection Chips
                        _buildPatternSelector(),
                        const SizedBox(height: 20),

                        // Calendar Card
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Header
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                decoration: BoxDecoration(
                                  color: _calendarBlue,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(25),
                                    topRight: Radius.circular(25),
                                  ),
                                ),
                                child: Text(
                                  "SELECT CLASS DATES",
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: 15),
                              
                              // Month/Year Controller
                              _buildMonthController(),
                              
                              const SizedBox(height: 15),
                              
                              // Day Labels
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"].map((day) {
                                    return SizedBox(width: 30, child: Text(day, textAlign: TextAlign.center, style: GoogleFonts.openSans(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.bold)));
                                  }).toList(),
                                ),
                              ),
                              
                              const SizedBox(height: 10),
                              
                              // Dynamic Dates Grid
                              _buildDynamicGrid(),
                              
                              const SizedBox(height: 15),
                            ],
                          ),
                        ),
                        
                        // Slot Selection Section
                        if (_selectedDates.isNotEmpty) ...[
                          const SizedBox(height: 25),
                          _buildSlotSelection(),
                        ],
                        
                        // Book Now Button
                        if (_selectedSlot != null) ...[
                          const SizedBox(height: 25),
                          _buildBookButton(),
                        ],
                        const SizedBox(height: 20),
                      ],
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

  Widget _buildPatternSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _calendarBlue.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            "Quick Select Days",
            style: GoogleFonts.montserrat(fontSize: 12, fontWeight: FontWeight.bold, color: _backgroundBlue),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _weekDays.map((day) {
                bool isFullSelected = _isDayPatternSelected(day);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(day),
                    selected: isFullSelected,
                    onSelected: (selected) => _toggleDayPattern(day, selected),
                    selectedColor: _calendarBlue,
                    checkmarkColor: Colors.white,
                    labelStyle: GoogleFonts.openSans(
                      fontSize: 12,
                      color: isFullSelected ? Colors.white : _calendarBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthController() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.grey),
          onPressed: () => setState(() => _viewDate = DateTime(_viewDate.year, _viewDate.month - 1)),
        ),
        const SizedBox(width: 20),
        Column(
          children: [
            Text(
              DateFormat('MMMM').format(_viewDate).toUpperCase(),
              style: GoogleFonts.openSans(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
            ),
            Text(
              _viewDate.year.toString(),
              style: GoogleFonts.montserrat(fontSize: 20, color: _calendarBlue, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(width: 20),
        IconButton(
          icon: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          onPressed: () => setState(() => _viewDate = DateTime(_viewDate.year, _viewDate.month + 1)),
        ),
      ],
    );
  }

  Widget _buildDynamicGrid() {
    // Current month info
    final firstDayOfMonth = DateTime(_viewDate.year, _viewDate.month, 1);
    final lastDayOfMonth = DateTime(_viewDate.year, _viewDate.month + 1, 0);
    
    // Adjust for Monday-start system (1=Mon, 7=Sun)
    int firstDayWeekday = firstDayOfMonth.weekday; // 1=Mon, 7=Sun
    int leadPadding = firstDayWeekday - 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: 42, // 6 weeks always covers everything
        itemBuilder: (context, index) {
          int dayNumber = index - leadPadding + 1;
          
          if (dayNumber < 1 || dayNumber > lastDayOfMonth.day) {
            return const SizedBox.shrink();
          }

          final date = DateTime(_viewDate.year, _viewDate.month, dayNumber);
          bool isSelected = _selectedDates.any((d) => d.year == date.year && d.month == date.month && d.day == date.day);

          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedDates.removeWhere((d) => d.year == date.year && d.month == date.month && d.day == date.day);
                } else {
                  _selectedDates.add(date);
                }
                _selectedSlot = null;
              });
            },
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? _calendarBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isSelected ? Colors.transparent : _calendarBlue.withOpacity(0.1)),
              ),
              child: Text(
                dayNumber.toString().padLeft(2, '0'),
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : _calendarBlue,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  bool _isDayPatternSelected(String dayName) {
    // Logic to check if all instances of this day in the month are selected
    final list = _getDatesForDayInMonth(dayName);
    if (list.isEmpty) return false;
    return list.every((date) => _selectedDates.any((d) => d.year == date.year && d.month == date.month && d.day == date.day));
  }

  void _toggleDayPattern(String dayName, bool select) {
    final list = _getDatesForDayInMonth(dayName);
    setState(() {
      if (select) {
        _selectedDates.addAll(list);
      } else {
        for (var date in list) {
          _selectedDates.removeWhere((d) => d.year == date.year && d.month == date.month && d.day == date.day);
        }
      }
      _selectedSlot = null;
    });
  }

  List<DateTime> _getDatesForDayInMonth(String dayName) {
    List<DateTime> dates = [];
    int targetWeekday = _weekDays.indexOf(dayName) + 1;
    if (targetWeekday == 8) targetWeekday = 1; // Not used as my chip list starts Sun

    // Re-calculating weekday index correctly for DateTime (1=Mon, 7=Sun)
    int dtWeekday;
    switch (dayName) {
      case "Mon": dtWeekday = DateTime.monday; break;
      case "Tue": dtWeekday = DateTime.tuesday; break;
      case "Wed": dtWeekday = DateTime.wednesday; break;
      case "Thu": dtWeekday = DateTime.thursday; break;
      case "Fri": dtWeekday = DateTime.friday; break;
      case "Sat": dtWeekday = DateTime.saturday; break;
      case "Sun": dtWeekday = DateTime.sunday; break;
      default: dtWeekday = 0;
    }

    final lastDay = DateTime(_viewDate.year, _viewDate.month + 1, 0).day;
    for (int i = 1; i <= lastDay; i++) {
      DateTime d = DateTime(_viewDate.year, _viewDate.month, i);
      if (d.weekday == dtWeekday) dates.add(d);
    }
    return dates;
  }

  Widget _buildSlotSelection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("SELECT TIME SLOT", style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.bold, color: _backgroundBlue)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: _calendarBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Text("${_selectedDates.length} Days Selected", style: GoogleFonts.openSans(fontSize: 10, fontWeight: FontWeight.bold, color: _calendarBlue)),
              )
            ],
          ),
          const SizedBox(height: 15),
          ..._timeSlots.map((slot) => RadioListTile<String>(
            title: Text(slot, style: GoogleFonts.openSans(fontSize: 14, fontWeight: FontWeight.w600)),
            value: slot,
            groupValue: _selectedSlot,
            activeColor: _calendarBlue,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) => setState(() => _selectedSlot = val),
          )),
        ],
      ),
    );
  }

  Widget _buildBookButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _isBooking ? null : _handleBooking,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF9800),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 5,
        ),
        child: _isBooking
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                "BOOK ${_selectedDates.length} CLASSES",
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
      ),
    );
  }

  Future<void> _handleBooking() async {
    setState(() => _isBooking = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Session expired. Please login again.")),
          );
        }
        return;
      }

      final dates = _selectedDates.map((d) => DateFormat('yyyy-MM-dd').format(d)).toList();
      final result = await ApiService.bookSchedule(token, dates, _selectedSlot!);

      if (mounted) {
        if (result['message'] == 'Schedules booked successfully') {
          _showSuccessDialog();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Booking failed')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to connect to server')),
        );
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 15),
            Text("Success!", style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          "Your slots for ${_selectedDates.length} classes have been booked successfully.",
          textAlign: TextAlign.center,
          style: GoogleFonts.openSans(),
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text("OK", style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: _calendarBlue)),
            ),
          )
        ],
      ),
    );
  }
}
