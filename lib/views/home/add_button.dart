import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../database/database.dart';

class AddDailyLogForm extends StatefulWidget {
  @override
  _AddDailyLogFormState createState() => _AddDailyLogFormState();
}

class _AddDailyLogFormState extends State<AddDailyLogForm> {
  Future<int> getLoggedInUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('loggedInUserId');
    if (userId == null) {
      throw Exception("No logged-in user found");
    }
    return userId;
  }
  String gender = "Male"; // default gender
  int age = 25;
  int weight = 50;
  int height = 160;
  int steps = 5000;
  int exerciseMinutes = 30;
  int caloriesFood = 1200;
  int caloriesExercise = 200;
  int goalCalories = 2000;
  String goal = "";
  int goalWeight = 50;

  void calculateGoalCalories() {
    if (gender == "Male") {
      goalCalories = (10 * goalWeight + 6.25 * height - 5 * age + 5).toInt();
    } else {
      goalCalories = (10 * goalWeight + 6.25 * height - 5 * age - 161).toInt();
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              margin: EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          Text(
            "Add Daily Log",
            style: GoogleFonts.openSans(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),

          // Gender Selector
          Text("Gender",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.bold)),
          SizedBox(height: 5),
          Row(
            children: [
              _genderButton("Male", screenWidth),
              SizedBox(width: 10),
              _genderButton("Female", screenWidth),
            ],
          ),
          SizedBox(height: screenWidth * 0.03),

          // Age
          numberSpinner(
            label: "Age",
            initialValue: age,
            min: 5,
            max: 100,
            step: 1,
            onChanged: (val) {
              setState(() {
                age = val;
                calculateGoalCalories();
              });
            },
            screenWidth: screenWidth,
          ),
          SizedBox(height: 15),

          // Weight
          numberSpinner(
            label: "Weight (kg)",
            initialValue: weight,
            min: 30,
            max: 200,
            step: 1,
            onChanged: (val) => setState(() => weight = val),
            screenWidth: screenWidth,
          ),
          SizedBox(height: 15),

          // Goal Weight
          numberSpinner(
            label: "Goal Weight (kg)",
            initialValue: goalWeight,
            min: 30,
            max: 200,
            step: 1,
            onChanged: (val) => setState(() {
              goalWeight = val;
              calculateGoalCalories();
            }),
            screenWidth: screenWidth,
          ),
          SizedBox(height: 15),

          // Height
          numberSpinner(
            label: "Height (cm)",
            initialValue: height,
            min: 100,
            max: 250,
            step: 1,
            onChanged: (val) => setState(() => height = val),
            screenWidth: screenWidth,
          ),
          SizedBox(height: 15),

          // Steps
          numberSpinner(
            label: "Steps",
            initialValue: steps,
            min: 0,
            max: 20000,
            step: 500,
            onChanged: (val) => setState(() => steps = val),
            screenWidth: screenWidth,
          ),
          SizedBox(height: 15),

          // Exercise Minutes
          numberSpinner(
            label: "Exercise (min)",
            initialValue: exerciseMinutes,
            min: 0,
            max: 300,
            step: 5,
            onChanged: (val) => setState(() => exerciseMinutes = val),
            screenWidth: screenWidth,
          ),
          SizedBox(height: 15),

          // Food Calories
          numberSpinner(
            label: "Food Calories",
            initialValue: caloriesFood,
            min: 0,
            max: 10000,
            step: 50,
            onChanged: (val) => setState(() => caloriesFood = val),
            screenWidth: screenWidth,
          ),
          SizedBox(height: 15),

          // Exercise Calories
          numberSpinner(
            label: "Exercise Calories",
            initialValue: caloriesExercise,
            min: 0,
            max: 2000,
            step: 10,
            onChanged: (val) => setState(() => caloriesExercise = val),
            screenWidth: screenWidth,
          ),
          SizedBox(height: 15),

          // Goal TextField
          Text(
            "Goal",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          SizedBox(height: 5),
          TextField(
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[800],
              hintText: "Enter your goal",
              hintStyle: TextStyle(color: Colors.grey[400]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (val) => goal = val,
          ),

          SizedBox(height: 25),

          Center(
            child: ElevatedButton(
              onPressed: () async{
                int userId = await getLoggedInUserId(); // implement this function
                await DBHelper.insertDailyLog(
                  userId: userId,
                  date: DateTime.now(),
                  gender: gender,
                  age: age,
                  weight: weight,
                  goalWeight: goalWeight,
                  height: height,
                  steps: steps,
                  exerciseMinutes: exerciseMinutes,
                  caloriesFood: caloriesFood,
                  caloriesExercise: caloriesExercise,
                  goal: goal,
                  goalCalories: goalCalories,
                );
                print(
                    "Gender: $gender, Age: $age, Weight: $weight, GoalWeight: $goalWeight, Height: $height, Steps: $steps, Exercise: $exerciseMinutes, Food: $caloriesFood, Exercise Cal: $caloriesExercise, Goal: $goal, Goal Calories: $goalCalories");
                Navigator.pop(context,true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              child: Text("Save Log", style: TextStyle(fontSize: 18)),
            ),
          ),
          SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _genderButton(String value, double screenWidth) {
    bool isSelected = gender == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          gender = value;
          calculateGoalCalories();
        });
      },
      child: Container(
        width: screenWidth * 0.3,
        padding: EdgeInsets.symmetric(vertical: screenWidth * 0.025),
        decoration: BoxDecoration(
          color: isSelected ? Colors.pink : Colors.grey.shade800,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(value,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

// ---------------- Spinner Widget ---------------- //
Widget numberSpinner({
  required String label,
  required int initialValue,
  required ValueChanged<int> onChanged,
  required double screenWidth,
  int min = 0,
  int max = 10000,
  int step = 1,
}) {
  final TextEditingController controller =
  TextEditingController(text: initialValue.toString());

  void updateValue(String val) {
    int? newVal = int.tryParse(val);
    if (newVal != null) {
      if (newVal < min) newVal = min;
      if (newVal > max) newVal = max;
      controller.text = newVal.toString();
      onChanged(newVal);
    }
  }

  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label,
          style: TextStyle(
              color: Colors.white,
              fontSize: screenWidth * 0.04,
              fontWeight: FontWeight.w500)),
      Row(
        children: [
          IconButton(
            onPressed: () {
              int val = int.tryParse(controller.text) ?? initialValue;
              if (val - step >= min) {
                val -= step;
                controller.text = val.toString();
                onChanged(val);
              }
            },
            icon: Icon(Icons.remove_circle_outline, color: Colors.pink),
          ),
          Container(
            width: screenWidth * 0.18,
            alignment: Alignment.center,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              onSubmitted: updateValue,
            ),
          ),
          IconButton(
            onPressed: () {
              int val = int.tryParse(controller.text) ?? initialValue;
              if (val + step <= max) {
                val += step;
                controller.text = val.toString();
                onChanged(val);
              }
            },
            icon: Icon(Icons.add_circle_outline, color: Colors.pink),
          ),
        ],
      )
    ],
  );
}
