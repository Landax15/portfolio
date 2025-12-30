import 'package:airlink_app/core/api_config.dart';   // 👈 مهم جداً
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/colors.dart';
import 'dart:math' as math;

class SignUpPage extends StatefulWidget {
  final bool isNight;
  const SignUpPage({super.key, required this.isNight});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _planeAnim;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  final birthdateController = TextEditingController();
  final phoneController = TextEditingController();
  final professionController = TextEditingController();
  final cityController = TextEditingController();
  final interestsController = TextEditingController();

  String gender = "Male";

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _planeAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _planeAnim.dispose();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    birthdateController.dispose();
    phoneController.dispose();
    professionController.dispose();
    interestsController.dispose();
    cityController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = DateTime(now.year - 20, now.month, now.day);
    final first = DateTime(1900);
    final last = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      helpText: "Select your birthdate",
    );

    if (picked != null) {
      final txt =
          "${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      birthdateController.text = txt;
    }
  }

  // ============================================
  //              SIGNUP FUNCTION
  // ============================================
  Future<void> _signUp() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirm = confirmController.text.trim();
    final birthdate = birthdateController.text.trim();
    final phone = phoneController.text.trim();
    final profession = professionController.text.trim();
    final city = cityController.text.trim();
    final interests = interestsController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirm.isEmpty ||
        birthdate.isEmpty ||
        phone.isEmpty ||
        profession.isEmpty ||
        city.isEmpty ||
        interests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please fill all fields")),
      );
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Passwords do not match")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final uri = Uri.parse("${ApiConfig.baseUrl}/signup"); // 👈 fixed

      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'birthdate': birthdate,
          'gender': gender,
          'phone': phone,
          'profession': profession,
          'city': city,
          'interests': interests,
        }),
      );

      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Account created successfully")),
        );
        Navigator.pop(context);
      } else {
        final data = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("⚠️ ${data['message'] ?? 'Signup failed'}")),
        );
      }
    } catch (err) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $err")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNight = widget.isNight;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: isNight ? Colors.white : Colors.black),
      ),
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(seconds: 2),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isNight
                    ? [AppColors.darkPrimary, AppColors.darkSecondary]
                    : [AppColors.primary, AppColors.secondary],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _planeAnim,
            builder: (context, child) {
              return Positioned(
                top: 80 + 25 * math.sin(_planeAnim.value * 2 * math.pi),
                left: MediaQuery.of(context).size.width *
                    (_planeAnim.value * 0.7 + 0.15),
                child: Transform.rotate(
                  angle: 0.15 * math.sin(_planeAnim.value * 2 * math.pi),
                  child: const Icon(
                    Icons.flight_takeoff,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isNight ? Colors.black54 : AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Create Account 🛫",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isNight ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 10),

                    _input("Full Name", Icons.person, false, nameController),
                    _input("Email", Icons.email, false, emailController),

                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: TextField(
                        controller: birthdateController,
                        readOnly: true,
                        onTap: _pickDate,
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.calendar_today,
                              color: isNight
                                  ? Colors.lightBlueAccent
                                  : AppColors.primary),
                          hintText: "Birthdate (tap to pick)",
                          filled: true,
                          fillColor:
                              isNight ? Colors.black26 : Colors.grey.shade100,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none),
                        ),
                        style:
                            TextStyle(color: isNight ? Colors.white : Colors.black),
                      ),
                    ),

                    _input("Phone", Icons.phone, false, phoneController),
                    _input("Profession", Icons.work, false, professionController),
                    _input("City", Icons.location_city, false, cityController),
                    _input("Interests", Icons.star, false, interestsController),

                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text("Gender: "),
                        const SizedBox(width: 12),
                        DropdownButton<String>(
                          value: gender,
                          items: const [
                            DropdownMenuItem(value: "Male", child: Text("Male")),
                            DropdownMenuItem(
                                value: "Female", child: Text("Female")),
                          ],
                          onChanged: (v) => setState(() => gender = v!),
                        )
                      ],
                    ),
                    const SizedBox(height: 12),

                    _input(
                        "Password", Icons.lock, true, passwordController),
                    _input("Confirm Password", Icons.lock_outline, true,
                        confirmController),

                    const SizedBox(height: 22),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 60),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isLoading ? null : _signUp,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Sign Up"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(
      String hint, IconData icon, bool obscure, TextEditingController controller) {
    final isNight = widget.isNight;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: TextStyle(color: isNight ? Colors.white : Colors.black),
        decoration: InputDecoration(
          prefixIcon: Icon(icon,
              color: isNight ? Colors.lightBlueAccent : AppColors.primary),
          hintText: hint,
          hintStyle:
              TextStyle(color: isNight ? Colors.white60 : Colors.black54),
          filled: true,
          fillColor: isNight ? Colors.black26 : Colors.grey.shade100,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
