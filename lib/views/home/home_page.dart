import 'dart:io';
import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../database/database.dart';
import 'add_button.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

Set<DateTime> _loggedDates = {};
Map<String, dynamic>? _userData; // <-- Store user data
List<DateTime> weightDates = [];
List<int> weights =[];


class _MyHomePageState extends State<MyHomePage> {
  String? _userImagePath;
  int _selectedIndex = 0;


  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<int> getLoggedInUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('loggedInUserId') ?? 0;
  }


  Future<void> _loadUserData() async {
    try {
      int userId = await getLoggedInUserId();

      // Load user image
      String? imagePath = await DBHelper.getUserImagePath(userId);

      // Load user info
      final allData = await DBHelper.getUserById(userId);

      // Load all logged dates
      final dates = await DBHelper.getLoggedDates(userId);

      // Load latest daily log (today or most recent)
      final latestLog = await DBHelper.getLatestDailyLog(userId);

      // Merge latest log into _userData fields
      final mergedData = {
        ...(allData ?? {}),
        ...(latestLog ?? {}),
      };

      // Load weight logs for chart
      final weightLogs = await DBHelper.getWeightLogs(userId);
      weightDates = weightLogs.map((e) => e['date'] as DateTime).toList();
      weights = weightLogs.map((e) => e['weight'] as int).toList();

      if (mounted) {
        setState(() {
          _userImagePath = imagePath;
          _userData = mergedData;
          _loggedDates = dates.map((d) => DateTime(d.year, d.month, d.day)).toSet();
        });
      }
    } catch (e) {
      print("Error loading user data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    double screenHeight = MediaQuery
        .of(context)
        .size
        .height;

    if (_userData == null) {
      return const Center(child: CircularProgressIndicator()); // loading
    }

    // Extract values from _userData
    final int weight = _userData!['weight'] ?? 0;
    final int height = _userData!['height'] ?? 0;
    final int steps = _userData!['steps'] ?? 0;
    final int exerciseMinutes = _userData!['exerciseMinutes'] ?? 0;
    final int caloriesFood = _userData!['caloriesFood'] ?? 0;
    final int caloriesExercise = _userData!['caloriesExercise'] ?? 0;
    final int goalCalories = _userData!['goalCalories'] ?? 0;
    final int goalWeight = _userData!['goalWeight'] ?? 0;
    final String goal = _userData!['goal'] ?? "";
    final String gender = _userData!['gender'] ?? "Male";
    final int age = _userData!['age'] ?? 25;
    final int remainingCalories = max(
        0, goalCalories - (caloriesFood - caloriesExercise));
    final int hours = exerciseMinutes ~/ 60; // integer division
    final int minutes = exerciseMinutes % 60; // remainder

// Format as 2-digit strings (optional, for leading zeros)
    final String formattedTime = '${hours.toString().padLeft(
        2, '0')} h : ${minutes.toString().padLeft(2, '0')} m';

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: EdgeInsets.all(screenWidth * 0.02),
          child: CircleAvatar(
            backgroundColor: Colors.transparent,
            child: _userImagePath != null && _userImagePath!.isNotEmpty
                ? ClipOval(
              child: Image.file(
                File(_userImagePath!),
                fit: BoxFit.cover,
                width: screenWidth * 0.1,
                height: screenWidth * 0.1,
              ),
            )
                : Icon(
              CupertinoIcons.person,
              color: Colors.blueGrey,
              size: screenWidth * 0.06,
            ),
          ),
        ),
        title: Padding(
          padding: EdgeInsets.all(screenWidth * 0.02),
          child: Text(
            "Fitness Tracker",
            style: GoogleFonts.dancingScript(
              color: Colors.pink,
              fontSize: screenWidth * 0.08,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(CupertinoIcons.bell_solid, color: Colors.blueGrey,
                size: screenWidth * 0.06),
            onPressed: () {
              print("Notifications clicked");
            },
          ),
        ],
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2a1d3a), Color(0xFF3e1957)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          width: screenWidth,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2a1d3a), Color(0xFF3e1957)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Today',
                  style: GoogleFonts.openSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: screenWidth * 0.065,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                _calorieCard(
                    screenWidth, remainingCalories, goalCalories, caloriesFood,
                    caloriesExercise),
                SizedBox(height: screenHeight * 0.015),
                _weeklyHabits(screenWidth),
                SizedBox(height: screenHeight * 0.015),
                Row(
                  children: [
                    Expanded(child: _stepsWidget(screenWidth, steps)),
                    SizedBox(width: screenWidth * 0.02),
                    Expanded(child: _exerciseWidget(
                        screenWidth, caloriesExercise, formattedTime)),
                  ],
                ),
                SizedBox(height: screenHeight * 0.015),
                SizedBox(height: screenHeight * 0.35,
                    child: _weightWidget(screenWidth)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2a1d3a), Color(0xFF3e1957)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.02),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              if (index == 2) {
                // The "+" button
                showAddLogBottomSheet(context);
              } else {
                setState(() {
                  _selectedIndex = index;
                });
              }
            },
            elevation: 0,
            backgroundColor: Colors.transparent,
            selectedItemColor: Colors.pink,
            unselectedItemColor: Colors.blueGrey,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                  label: 'Dashboard', icon: Icon(Icons.dashboard)),
              BottomNavigationBarItem(
                  label: 'Diary', icon: Icon(CupertinoIcons.book_fill)),
              BottomNavigationBarItem(label: '',
                  icon: Icon(CupertinoIcons.add_circled_solid, size: 30)),
              BottomNavigationBarItem(label: 'Progress',
                  icon: Icon(CupertinoIcons.graph_square_fill)),
              BottomNavigationBarItem(
                  label: 'More', icon: Icon(CupertinoIcons.ellipsis)),
            ],
          ),
        ),
      ),
    );
  }


  Future<void> showAddLogBottomSheet(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Color(0xFF2a1d3a),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: SingleChildScrollView(
                controller: scrollController,
                child: AddDailyLogForm(),
              ),
            );
          },
        );
      },
    );
    if (result == true) {
      // data changed, reload dashboard
      await _loadUserData();
    }
  }
}
// --------- Widgets with responsive improvements ---------- //

  Widget _calorieCard(double screenWidth, int remainingCalories,
      int goalCalories, int foodCalories, int exerciseCalories) {
    return Card(
      color: Color(0x672f243c),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.03),
            child: Text(
              'Calories',
              style: GoogleFonts.openSans(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: screenWidth * 0.055,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.02),
                child: CircularPercentIndicator(
                  radius: screenWidth * 0.18,
                  lineWidth: screenWidth * 0.02,
                  percent: 0.7,
                  center: Text(
                    "$remainingCalories \nRemaining",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: screenWidth * 0.045,
                    ),
                  ),
                  progressColor: Colors.lightGreen,
                  backgroundColor: Colors.grey.shade800,
                  circularStrokeCap: CircularStrokeCap.round,
                ),
              ),
              SizedBox(width: screenWidth * 0.07),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _calorieCardRow2(
                      'assets/images/finish.png', "Goal", goalCalories,
                      screenWidth),
                  SizedBox(height: screenWidth * 0.02),
                  _calorieCardRow2(
                      'assets/images/cutlery.png', "Food", foodCalories,
                      screenWidth),
                  SizedBox(height: screenWidth * 0.02),
                  _calorieCardRow2('assets/images/exercise.png', "Exercise",
                      exerciseCalories, screenWidth),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _calorieCardRow2(String image, String title, int calories,
      double screenWidth) {
    return Row(
      children: [
        Image.asset(
            image, height: screenWidth * 0.07, width: screenWidth * 0.07),
        SizedBox(width: screenWidth * 0.03),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.normal,
                fontSize: screenWidth * 0.04,
              ),
            ),
            Text(
              '$calories',
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: screenWidth * 0.038,
              ),
            ),
          ],
        ),
      ],
    );
  }

// ---------------- WEEKLY HABITS ---------------- //

  Widget _weeklyHabits(double screenWidth) {
    return Card(
      color: Color(0x672f243c),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.03),
            child: Text(
              'Weekly Habits',
              style: GoogleFonts.openSans(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: screenWidth * 0.055,
              ),
            ),
          ),
          SizedBox(height: screenWidth * 0.015),
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.02),
            child: _dateTiles(screenWidth),
          ),
        ],
      ),
    );
  }

  Widget _dateTiles(double screenWidth) {
    final DateTime today = DateTime.now();

    return SizedBox(
      height: screenWidth * 0.18,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 10000,
        // large number to allow scrolling
        controller: ScrollController(
            initialScrollOffset: 5000 * (screenWidth * 0.15)),
        // start in the middle
        itemBuilder: (context, index) {
          int centerIndex = 5000; // arbitrary large number to allow left and right scrolling
          int offset = index - centerIndex;
          DateTime date = today.add(Duration(days: offset));

          String day = DateFormat('E').format(date).substring(0, 1);
          int dateNum = date.day;

          // check if this date is in the logged dates
          bool isLogged = _loggedDates.contains(
            DateTime(date.year, date.month, date.day),
          );

          return Container(
            width: screenWidth * 0.12,
            margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.015),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isLogged ? Colors.green : Colors.blueGrey,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                    fontSize: screenWidth * 0.035,
                  ),
                ),
                SizedBox(height: screenWidth * 0.01),
                Text(
                  "$dateNum",
                  style: TextStyle(
                    fontSize: screenWidth * 0.035,
                    fontWeight: FontWeight.bold,
                    color: isLogged ? Colors.amber : Colors.blueGrey,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }


// ---------------- EXERCISE WIDGET ---------------- //

  Widget _exerciseWidget(double screenWidth, int exerciseCalories,
      String exerciseMinutes) {
    return Card(
      color: Color(0x672f243c),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.03),
            child: Text(
              'Exercise',
              style: GoogleFonts.openSans(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: screenWidth * 0.055,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                screenWidth * 0.032, screenWidth * 0.02, 0, screenWidth * 0.02),
            child: Row(
              children: [
                Image.asset(
                    'assets/images/exercise.png', height: screenWidth * 0.07,
                    width: screenWidth * 0.07),
                SizedBox(width: screenWidth * 0.042),
                Text(
                  '$exerciseCalories',
                  style: GoogleFonts.dmSans(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.normal,
                    fontSize: screenWidth * 0.045,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                screenWidth * 0.003, screenWidth * 0.02, 0, screenWidth * 0.02),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.timelapse_rounded, size: screenWidth * 0.07,
                      color: Colors.blue),
                ),
                SizedBox(width: screenWidth * 0.01),
                Text(
                  "$exerciseMinutes",
                  style: GoogleFonts.dmSans(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.normal,
                    fontSize: screenWidth * 0.045,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: screenWidth * 0.035),
        ],
      ),
    );
  }

// ---------------- STEPS WIDGET ---------------- //

  Widget _stepsWidget(double screenWidth, int steps) {
    double percentageSteps = steps / 10000;
    double progressValue = percentageSteps.clamp(0.0, 1.0);
    return Card(
      color: Color(0x672f243c),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.03),
            child: Text(
              'Steps',
              style: GoogleFonts.openSans(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: screenWidth * 0.055,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                screenWidth * 0.04, screenWidth * 0.02, screenWidth * 0.02,
                screenWidth * 0.02),
            child: Row(
              children: [
                Image.asset(
                    'assets/images/footstep.png', height: screenWidth * 0.07,
                    width: screenWidth * 0.07),
                SizedBox(width: screenWidth * 0.035),
                Text(
                  "$steps",
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: screenWidth * 0.045,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                screenWidth * 0.04, 0, screenWidth * 0.02, 0),
            child: Text(
              "Goal : 10,000 steps",
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.normal,
                fontSize: screenWidth * 0.045,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                screenWidth * 0.04, screenWidth * 0.02, screenWidth * 0.04,
                screenWidth * 0.02),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: LinearProgressIndicator(
                value: progressValue,
                backgroundColor: Colors.blueGrey,
                color: Colors.orange,
                minHeight: screenWidth * 0.02,
              ),
            ),
          ),
        ],
      ),
    );
  }

// ---------------- WEIGHT WIDGET ---------------- //

  Widget _weightWidget(double screenWidth) {
    return SizedBox(

      child: Card(
        color: Color(0x672f243c),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.03),
              child: Text(
                'Weight',
                style: GoogleFonts.openSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: screenWidth * 0.055,
                ),
              ),
            ),
            SizedBox(height: screenWidth * 0.015),
            Expanded(child: _weightChart(screenWidth, weightDates, weights)),
          ],
        ),
      ),
    );
  }

// ---------------- WEIGHT CHART ---------------- //

  Widget _weightChart(double screenWidth, List<DateTime> weightDates,
      List<int> weights) {
    if (weightDates.isEmpty || weights.isEmpty) {
      return Center(
        child: Text(
          "No weight data",
          style: TextStyle(color: Colors.white, fontSize: screenWidth * 0.04),
        ),
      );
    }

    // Convert weights to FlSpot list
    List<FlSpot> spots = [];
    for (int i = 0; i < weights.length; i++) {
      spots.add(FlSpot(i.toDouble(), weights[i].toDouble()));
    }

    // Format dates for bottom axis
    List<String> formattedDates =
    weightDates.map((d) => DateFormat("dd/MM").format(d)).toList();

    return SizedBox(
      height: screenWidth * 0.6,
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.02),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(show: true),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: screenWidth * 0.1,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: TextStyle(color: Colors.blueGrey,
                          fontSize: screenWidth * 0.035),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: screenWidth * 0.12,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    int index = value.toInt();
                    if (index < 0 || index >= formattedDates.length)
                      return const SizedBox();
                    return Text(
                      formattedDates[index],
                      style: TextStyle(
                        color: index == formattedDates.length - 1
                            ? Colors.amber
                            : Colors.blueGrey,
                        fontSize: screenWidth * 0.035,
                        fontWeight: index == formattedDates.length - 1
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    );
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: true),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: false,
                color: Colors.greenAccent,
                barWidth: screenWidth * 0.012,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(
                        radius: screenWidth * 0.02,
                        color: Colors.greenAccent,
                        strokeWidth: 0,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

