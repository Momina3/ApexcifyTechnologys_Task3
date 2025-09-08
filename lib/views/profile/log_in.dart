import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../database/database.dart';
import '../../routes/routes.dart';

class LogIn extends StatefulWidget {
  const LogIn({super.key});

  @override
  State<LogIn> createState() => _LogInState();
}
final _emailController=TextEditingController();
final _passwordController=TextEditingController();

class _LogInState extends State<LogIn> {
  Future<void> saveLoggedInUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('loggedInUserId', userId);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2a1d3a), Color(0xFF3e1957)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 100,),
              Center(
                child:SizedBox(
                  height: 100,
                  width: 100,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.transparent,
                    child: SvgPicture.asset(
                      "assets/images/login.svg",   // path to your SVG
                      width: 90,   // adjust size
                      height: 90,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 50,),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextFormField( style: TextStyle(
                    fontWeight:FontWeight.normal,
                    fontSize: 12,
                    color: Colors.pink
                ),
                  controller: _emailController,
                  cursorColor:  Colors.pink,
                  autofocus: true,
                  keyboardType: TextInputType.text,
                  validator: (value){
                    if(value!.isEmpty){
                      return "Email cannot be empty";
                    }
                    if(!EmailValidator.validate(value.trim())){
                      return "Enter a valid email address";
                    }
                    return null;
                  },
                  decoration:  InputDecoration(
                    hintText: "Enter your email:",
                    hintStyle: TextStyle(
                        fontWeight:FontWeight.normal,
                        fontSize: 14,
                        color: Colors.blueGrey
                    ),
                    labelText: 'Email',
                    labelStyle: TextStyle(
                        fontWeight:FontWeight.bold,
                        fontSize: 16,
                        color: Colors.pink
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.pink, width: 1.5),
                    ),

                    // 🔹 Border when enabled
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.blueGrey, width: 1),
                    ),

                    // 🔹 Border when focused
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.pink, width: 2),
                    ),
                  ),),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextFormField( style: TextStyle(
                    fontWeight:FontWeight.normal,
                    fontSize: 12,
                    color: Colors.pink
                ),
                  obscureText: true,
                  controller: _passwordController,
                  cursorColor:  Colors.pink,
                  autofocus: true,
                  keyboardType: TextInputType.text,
                  validator: (value){
                    if(value!.isEmpty){
                      return "Password cannot be empty";
                    }
                    if(value.length<6){
                      return "Password should be at least 6 characters long";
                    }
                    return null;
                  },
                  decoration:  InputDecoration(
                    hintText: "Enter your password:",
                    hintStyle: TextStyle(
                        fontWeight:FontWeight.normal,
                        fontSize: 14,
                        color: Colors.blueGrey
                    ),
                    labelText: 'Password',
                    labelStyle: TextStyle(
                        fontWeight:FontWeight.bold,
                        fontSize: 16,
                        color: Colors.pink
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.pink, width: 1.5),
                    ),

                    // 🔹 Border when enabled
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.blueGrey, width: 1),
                    ),

                    // 🔹 Border when focused
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.pink, width: 2),
                    ),
                  ),),
              ),
              InkWell(
                onTap: () {
                  Navigator.pushReplacementNamed(context, routes.signUpRoute);
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: const Text("Don't have an account? Sign Up",style:
                    TextStyle(color: Colors.white,fontWeight:FontWeight.normal,fontSize: 14,)),
                  ),
                ),
              ),
              SizedBox(height: 20,),
              Center(
                child: InkWell(
                  onTap: () async {
                      final user = await DBHelper.login(
                        _emailController.text.trim(),
                        _passwordController.text.trim(),
                      );

                      if (user != null) {
                        // Successful login
                        int userId = user['id'];
                        if (mounted) {
                          saveLoggedInUserId(userId);
                          Navigator.pushReplacementNamed(context, routes.homeRoute);
                        }
                      } else {
                        // Failed login
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Invalid email or password")),
                          );
                        }
                      }
                    },
                  child: AnimatedContainer(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF2a1d3a),
                          Color(0xFF3e1957),
                          Colors.pink
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    duration: const Duration(seconds: 1),
                    width:180,
                    height: 50,
                    alignment:Alignment.center,
                    child:  const Text("Log In!",style:
                    TextStyle(color: Colors.white,fontWeight:FontWeight.bold,fontSize: 16,)
                    ),),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
