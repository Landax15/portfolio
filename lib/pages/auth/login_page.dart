import 'package:airlink_app/core/api_config.dart';   // 👈 مهم جداً
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../core/constants/colors.dart';
import '../home/dashboard_page.dart';
import 'signup_page.dart';
import 'dart:math' as math;

class LoginPage extends StatefulWidget {
  final bool isNight;
  const LoginPage({super.key, required this.isNight});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _planeAnim;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _planeAnim =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _planeAnim.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ================================
  //   LOGIN FUNCTION
  // ================================
  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // 👇  APIConfig.baseUrl  Emulator + Telephone réel
      final uri = Uri.parse("${ApiConfig.baseUrl}/login");

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        // ⭐  entreez
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login successful!")),
        );

        //  put email
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('email', email);

        //   go to dahsbrod
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const DashboardPage(isNight: false),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ ${data['message']}"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("⚠️ Connection error: $e"),
          backgroundColor: Colors.orangeAccent,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ================================
  //   UI BUILD
  // ================================
  @override
  Widget build(BuildContext context) {
    final isNight = widget.isNight;

    return Scaffold(
      body: Stack(
        children: [
          // Background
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

          // Plane animation
          AnimatedBuilder(
            animation: _planeAnim,
            builder: (context, child) {
              return Positioned(
                top: 80 + 20 * math.sin(_planeAnim.value * 2 * math.pi),
                left: MediaQuery.of(context).size.width *
                    (_planeAnim.value * 0.8 + 0.1),
                child: Transform.rotate(
                  angle: -0.2 + 0.1 * math.sin(_planeAnim.value * 2 * math.pi),
                  child: const Icon(Icons.flight, size: 40, color: Colors.white),
                ),
              );
            },
          ),

          // Login card
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 60),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isNight ? Colors.black54 : AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Welcome Back ✈️",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isNight ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Sign in to your AirLink account",
                      style: TextStyle(
                        color: isNight ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 25),

                    _buildTextField(
                      "Email",
                      Icons.email,
                      false,
                      isNight,
                      _emailController,
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      "Password",
                      Icons.lock,
                      true,
                      isNight,
                      _passwordController,
                    ),

                    const SizedBox(height: 25),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 60),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isLoading ? null : _login,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Login"),
                    ),

                    const SizedBox(height: 20),
                    Text(
                      "OR",
                      style: TextStyle(
                        color: isNight ? Colors.white54 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10),

                    ElevatedButton.icon(
                      icon: const Icon(Icons.g_mobiledata, color: Colors.white),
                      label: const Text("Continue with Google"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {},
                    ),

                    const SizedBox(height: 20),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SignUpPage(isNight: isNight),
                          ),
                        );
                      },
                      child: Text(
                        "Don't have an account? Sign Up",
                        style: TextStyle(
                          color: isNight
                              ? Colors.lightBlueAccent
                              : AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

  Widget _buildTextField(
    String hint,
    IconData icon,
    bool obscure,
    bool isNight,
    TextEditingController controller,
  ) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: isNight ? Colors.white : Colors.black),
      decoration: InputDecoration(
        prefixIcon: Icon(
          icon,
          color: isNight ? Colors.lightBlueAccent : AppColors.primary,
        ),
        hintText: hint,
        hintStyle:
            TextStyle(color: isNight ? Colors.white60 : Colors.black54),
        filled: true,
        fillColor: isNight ? Colors.black26 : Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
