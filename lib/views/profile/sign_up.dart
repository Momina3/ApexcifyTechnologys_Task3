import 'dart:io';

import 'package:email_validator/email_validator.dart';
import 'package:fitness_tracker_app/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../database/database.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}



final _nameController=TextEditingController();
final _emailController=TextEditingController();
final _passwordController=TextEditingController();
final _confirmPasswordController=TextEditingController();


Future<void> printAllUsers() async {
  final users = await DBHelper.getAllUsers();
  print("Function enetred");
  if (users.isEmpty) {
    print("No users found.");
    return;
  }
  for (var user in users) {
    print('User ID: ${user['id']}');
    print('Username: ${user['username']}');
    print('Password: ${user['password']}'); // shows plain text if not hashed
    print('-------------------------');
  }
}


class _SignUpState extends State<SignUp> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    printAllUsers(); // debug: prints all user info including passwords
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _imagePath = pickedFile.path;
      });
      print("Image path: $_imagePath");
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: Builder(
          builder: (context) {
            return Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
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
                    child: InkWell(
                      borderRadius: BorderRadius.circular(60),
                      onTap: (){
                        print("Circle tapped!",);
                       _pickImage();
                      },
                      child: SizedBox(
                        height: 100,
                        width: 100,
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: _image != null ? FileImage(_image!) : null,
                          child: _image == null
                              ? const Icon(Icons.person, size: 50, color: Colors.grey)
                              : null,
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
                      controller: _nameController,
                      cursorColor:  Colors.pink,
                      autofocus: true,
                      keyboardType: TextInputType.text,
                      validator: (value){
                        if(value!.isEmpty){
                          return "Name cannot be empty";
                        }
                        return null;
                      },
                      decoration:  InputDecoration(
                        hintText: "Enter your name:",
                        hintStyle: TextStyle(
                          fontWeight:FontWeight.normal,
                          fontSize: 14,
                          color: Colors.blueGrey
                        ),
                        labelText: 'Name',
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
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: TextFormField( style: TextStyle(
                        fontWeight:FontWeight.normal,
                        fontSize: 12,
                        color: Colors.pink
                    ),
                      obscureText: true,
                      controller: _confirmPasswordController,
                      cursorColor:  Colors.pink,
                      autofocus: true,
                      keyboardType: TextInputType.text,
                      validator: (value){
                        if(value!.isEmpty){
                          return "Confirm Password cannot be empty";
                        }
                        if (value != _passwordController.text) {
                          return "Passwords do not match";
                        }
                        return null;
                      },
                      decoration:  InputDecoration(
                        hintText: "Confirm Password:",
                        hintStyle: TextStyle(
                            fontWeight:FontWeight.normal,
                            fontSize: 14,
                            color: Colors.blueGrey
                        ),
                        labelText: 'Confirm Password',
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
                      Navigator.pushReplacementNamed(context, routes.logInRoute);
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: const Text("Already have an account? LogIn",style:
                        TextStyle(color: Colors.white,fontWeight:FontWeight.normal,fontSize: 14,)),
                      ),
                    ),
                  ),
                  SizedBox(height: 20,),
                  Center(
                    child: InkWell(
                      onTap: () async {
                        final name = _nameController.text.trim();
                        final email = _emailController.text.trim();
                        final password = _passwordController.text.trim();
                        if (name.isEmpty || email.isEmpty || password.isEmpty || _confirmPasswordController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please fill all fields"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        bool exists = await DBHelper.checkUserExists(email);

                        if (exists) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("An account with this email already exists"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // Insert user only if not exists
                        await DBHelper.insertUser(
                          name: name,
                          email: email,
                          password: password,
                          imagePath: _imagePath ?? "",
                        );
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
                        child:  const Text("Sign Up!",style:
                        TextStyle(color: Colors.white,fontWeight:FontWeight.bold,fontSize: 16,)
                        ),),
                    ),
                  )
                ],
              ),
            );
          }
        ),
      ),
    );
  }
}
