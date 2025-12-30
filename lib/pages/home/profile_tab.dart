// lib/pages/home/profile_tab.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../../core/api_config.dart';
import '../../core/languages.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';

class ProfileTab extends StatefulWidget {
  final bool isNight;
  final String language;
  const ProfileTab({Key? key, required this.isNight, this.language = "en"})
    : super(key: key);

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> with TickerProviderStateMixin {
  Map<String, dynamic>? userData;
  bool loading = true;
  String? errorMessage;

  // avatar & upload
  final ImagePicker _picker = ImagePicker();
  bool _uploadingAvatar = false;

  // animations
  late AnimationController _planeAnim;
  late AnimationController _pulseAnim;
  late AnimationController _ringAnim;

  // location
  String? detectedCity;
  String? detectedCountry;
  bool detectingLocation = false;

  @override
  void initState() {
    super.initState();
    _planeAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _pulseAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _ringAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _loadUser();
  }

  @override
  void dispose() {
    _planeAnim.dispose();
    _pulseAnim.dispose();
    _ringAnim.dispose();
    super.dispose();
  }

  // ----------------------------
  // Helpers
  // ----------------------------
  String t(BuildContext ctx, String key) =>
      AppLanguage.t(Provider.of<LanguageProvider>(ctx).language, key);

  // ----------------------------
  // Load user from backend
  // ----------------------------
  Future<void> _loadUser() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      if (email == null) {
        setState(() {
          errorMessage = "No email saved.";
          loading = false;
        });
        return;
      }

      final res = await http
          .post(
            Uri.parse("${ApiConfig.baseUrl}/getUser"),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          setState(() {
            userData = Map<String, dynamic>.from(data['user']);
            loading = false;
          });
        } else {
          setState(() {
            errorMessage = data['message'] ?? 'Fetch failed';
            loading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = "Server error ${res.statusCode}";
          loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = "Network error: $e";
        loading = false;
      });
    }
  }

  // ----------------------------
  // Avatar pick & upload
  // ----------------------------
  Future<void> _pickAvatar(ImageSource src) async {
    try {
      final XFile? xf = await _picker.pickImage(
        source: src,
        imageQuality: 80,
        maxWidth: 1200,
      );
      if (xf == null) return;
      final f = File(xf.path);
      await _uploadAvatar(f);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Image error: $e")));
    }
  }

  Future<void> _uploadAvatar(File file) async {
    setState(() => _uploadingAvatar = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      if (email == null) throw "No email saved";

      final uri = Uri.parse("${ApiConfig.baseUrl}/uploadAvatar");
      final req = http.MultipartRequest('POST', uri);
      req.fields['email'] = email;
      req.files.add(await http.MultipartFile.fromPath('avatar', file.path));

      final streamed = await req.send().timeout(const Duration(seconds: 30));
      final resp = await http.Response.fromStream(streamed);

      if (!mounted) return;
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        if (data['success'] == true) {
          await _loadUser();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Avatar uploaded")));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Upload failed')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Upload failed ${resp.statusCode}")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Upload err: $e")));
    } finally {
      if (!mounted) return;
      setState(() => _uploadingAvatar = false);
    }
  }

  // ----------------------------
  // Edit dialog (glass)
  // ----------------------------
  void _openEditDialog() {
    final birth = TextEditingController(text: userData?['birthdate'] ?? "");
    final phone = TextEditingController(text: userData?['phone'] ?? "");
    final profession = TextEditingController(
      text: userData?['profession'] ?? "",
    );
    final city = TextEditingController(text: userData?['city'] ?? "");
    final interests = TextEditingController(text: userData?['interests'] ?? "");
    String gender = userData?['gender'] ?? "Male";

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).dialogBackgroundColor.withOpacity(0.88),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              padding: const EdgeInsets.all(14),
              child: StatefulBuilder(
                builder: (c, setS) {
                  Future<void> _pickDate() async {
                    final now = DateTime.now();
                    DateTime initial;
                    try {
                      initial = birth.text.isNotEmpty
                          ? DateTime.parse(birth.text)
                          : DateTime(now.year - 25);
                    } catch (_) {
                      initial = DateTime(now.year - 25);
                    }
                    final res = await showDatePicker(
                      context: context,
                      initialDate: initial,
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (res != null) {
                      final locale = Provider.of<LanguageProvider>(
                        context,
                        listen: false,
                      ).language;
                      birth.text = DateFormat('yyyy-MM-dd', locale).format(res);
                      setS(() {});
                    }
                  }

                  return SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          t(context, "personal_info"),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // birth
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            t(context, "birth_date"),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _pickDate,
                          child: TextField(
                            controller: birth,
                            readOnly: true,
                            decoration: InputDecoration(
                              suffixIcon: const Icon(Icons.calendar_today),
                              filled: true,
                              fillColor: Theme.of(context).cardColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        _editField(t(context, "phone"), phone),
                        _editField(t(context, "profession"), profession),
                        _editField(t(context, "city"), city),
                        _editField(t(context, "interests"), interests),

                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            t(context, "gender"),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: gender,
                          items: const [
                            DropdownMenuItem(
                              value: "Male",
                              child: Text("Male"),
                            ),
                            DropdownMenuItem(
                              value: "Female",
                              child: Text("Female"),
                            ),
                            DropdownMenuItem(
                              value: "Other",
                              child: Text("Other"),
                            ),
                          ],
                          onChanged: (v) => setS(() => gender = v ?? gender),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Theme.of(context).cardColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  MaterialLocalizations.of(
                                    context,
                                  ).cancelButtonLabel,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await _updateUser({
                                    'birthdate': birth.text.trim(),
                                    'phone': phone.text.trim(),
                                    'profession': profession.text.trim(),
                                    'city': city.text.trim(),
                                    'interests': interests.text.trim(),
                                    'gender': gender,
                                  });
                                },
                                child: Text(
                                  MaterialLocalizations.of(
                                    context,
                                  ).okButtonLabel,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _editField(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          decoration: InputDecoration(
            filled: true,
            fillColor: Theme.of(context).cardColor,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  // ----------------------------
  // Update user
  // ----------------------------
  Future<void> _updateUser(Map<String, dynamic> fields) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      if (email == null) return;

      final res = await http
          .post(
            Uri.parse("${ApiConfig.baseUrl}/updateUser"),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, ...fields}),
          )
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          await _loadUser();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Profile updated")));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Update failed')),
          );
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Server ${res.statusCode}")));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // ----------------------------
  // Detect location (City + Country)
  // ----------------------------
  Future<void> _detectLocation() async {
    setState(() {
      detectingLocation = true;
      detectedCity = null;
      detectedCountry = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enable location services")),
        );
        setState(() => detectingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location permission denied")),
        );
        setState(() => detectingLocation = false);
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      ).timeout(const Duration(seconds: 15));
      final placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        setState(() {
          detectedCity =
              p.locality ??
              p.subAdministrativeArea ??
              p.administrativeArea ??
              "Unknown";
          detectedCountry = p.country ?? "Unknown";
        });
        // update backend city
        await _updateUser({'city': detectedCity});
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("No placemark found")));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Location error: $e")));
    } finally {
      if (!mounted) return;
      setState(() {
        detectingLocation = false;
      });
    }
  }

  // ----------------------------
  // UI pieces
  // ----------------------------
  // Avatar widget (Premium glowing ring)
  Widget _avatarWidget() {
    final avatarPath = userData?['avatar'];
    final avatarUrl = (avatarPath != null && avatarPath.toString().isNotEmpty)
        ? "${ApiConfig.baseUrl}/$avatarPath"
        : null;

    return SizedBox(
      width: 150,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // rotating gradient ring
          AnimatedBuilder(
            animation: _ringAnim,
            builder: (_, __) {
              final angle = _ringAnim.value * 2 * math.pi;
              return Transform.rotate(
                angle: angle,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      startAngle: 0,
                      endAngle: math.pi * 2,
                      colors: [
                        Colors.deepOrange,
                        Colors.orangeAccent,
                        Colors.purple,
                        Colors.blue,
                        Colors.deepOrange,
                      ],
                      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // inner white border
          Container(
            width: 124,
            height: 124,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border.all(color: Colors.white, width: 4),
            ),
          ),

          // avatar image
          CircleAvatar(
            radius: 52,
            backgroundColor: Colors.grey[200],
            backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
            child: avatarUrl == null
                ? Icon(Icons.person, size: 52, color: Colors.grey[700])
                : null,
          ),

          // camera button
          Positioned(
            bottom: 6,
            right: 6,
            child: GestureDetector(
              onTap: _showAvatarOptions,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.blueAccent,
                child: _uploadingAvatar
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 18,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickAvatar(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickAvatar(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({required String title, required List<Widget> children}) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  // background with moving clouds + plane
  Widget _background() {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    return AnimatedBuilder(
      animation: _planeAnim,
      builder: (_, __) {
        final w = MediaQuery.of(context).size.width;
        final dx = (_planeAnim.value * (w + 200)) - 100; // makes clouds wrap
        return Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.45),
                    radius: 1.2,
                    colors: isDark
                        ? [Colors.black, Colors.grey.shade900]
                        : [Colors.blue.shade50, Colors.white],
                  ),
                ),
              ),
            ),

            // three parallax cloud lines
            Positioned(
              top: 50,
              left: dx * 0.6,
              child: Opacity(
                opacity: isDark ? 0.08 : 0.12,
                child: Transform.rotate(
                  angle: 0.02 * math.sin(_planeAnim.value * math.pi * 2),
                  child: const Icon(
                    Icons.cloud,
                    size: 120,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 110,
              left: (dx * 0.9) % (w + 200) - 100,
              child: Opacity(
                opacity: isDark ? 0.06 : 0.10,
                child: Transform.rotate(
                  angle: -0.02 * math.sin(_planeAnim.value * math.pi * 2),
                  child: const Icon(Icons.cloud, size: 90, color: Colors.white),
                ),
              ),
            ),
            Positioned(
              top: 180,
              left: (dx * 0.4) % (w + 200) - 100,
              child: Opacity(
                opacity: isDark ? 0.05 : 0.08,
                child: Transform.rotate(
                  angle: 0.01 * math.sin(_planeAnim.value * math.pi * 2),
                  child: const Icon(
                    Icons.cloud,
                    size: 150,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // animated airplane (small)
            Positioned(
              top: 120 + 30 * math.sin(_planeAnim.value * math.pi * 2),
              left: (_planeAnim.value * (w + 80)) - 40,
              child: Transform.rotate(
                angle: -0.4 + 0.6 * math.sin(_planeAnim.value * math.pi * 2),
                child: Icon(
                  Icons.flight,
                  size: 28,
                  color: isDark ? Colors.orangeAccent : Colors.indigo,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatDateForDisplay(dynamic raw) {
    if (raw == null) return "—";
    try {
      final d = DateTime.parse(raw.toString());
      final locale = Provider.of<LanguageProvider>(
        context,
        listen: false,
      ).language;
      return DateFormat.yMMMMd(locale).format(d);
    } catch (_) {
      return raw.toString();
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/');
  }

  // ----------------------------
  // Main build
  // ----------------------------
  @override
  Widget build(BuildContext context) {
    final themeProv = Provider.of<ThemeProvider>(context);
    final langProv = Provider.of<LanguageProvider>(context);
    final isDark = themeProv.isDarkMode;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: _background()),
          SafeArea(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                ? Center(child: Text(errorMessage!))
                : RefreshIndicator(
                    onRefresh: _loadUser,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                      children: [
                        // Top row - use Wrap to avoid overflow on small screens
                        LayoutBuilder(
                          builder: (ctx, constraints) {
                            final small = constraints.maxWidth < 360;
                            return Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              runSpacing: 8,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.person,
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      t(context, "profile"),
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),

                                // spacer-like behavior while allowing wrap
                                SizedBox(width: small ? 8 : 12),

                                // language + theme + edit + logout grouped
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.grey[800]
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: langProv.language,
                                          items: const [
                                            DropdownMenuItem(
                                              value: "en",
                                              child: Text("EN"),
                                            ),
                                            DropdownMenuItem(
                                              value: "fr",
                                              child: Text("FR"),
                                            ),
                                            DropdownMenuItem(
                                              value: "ar",
                                              child: Text("AR"),
                                            ),
                                          ],
                                          onChanged: (v) {
                                            if (v != null)
                                              langProv.setLanguage(v);
                                          },
                                          iconSize: 18,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      onPressed: () => themeProv.toggle(),
                                      icon: Icon(
                                        isDark
                                            ? Icons.light_mode
                                            : Icons.dark_mode,
                                        color: isDark
                                            ? Colors.yellowAccent
                                            : Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    ElevatedButton.icon(
                                      onPressed: _openEditDialog,
                                      icon: const Icon(Icons.edit, size: 16),
                                      label: Text(t(context, "personal_info")),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 18),

                        // avatar + name
                        Center(child: _avatarWidget()),
                        const SizedBox(height: 12),
                        Center(
                          child: Text(
                            userData?['name'] ?? '',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Center(
                          child: Text(
                            userData?['email'] ?? '',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // personal info
                        _sectionCard(
                          title: t(context, "personal_info"),
                          children: [
                            _infoRow(
                              t(context, "birth_date"),
                              _formatDateForDisplay(userData?['birthdate']),
                            ),
                            _infoRow(
                              t(context, "gender"),
                              userData?['gender'] ?? '—',
                            ),
                            _infoRow(
                              t(context, "phone"),
                              userData?['phone'] ?? '—',
                            ),
                            _infoRow(
                              t(context, "profession"),
                              userData?['profession'] ?? '—',
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // places + detect
                        _sectionCard(
                          title: t(context, "places"),
                          children: [
                            _infoRow(
                              t(context, "city"),
                              userData?['city'] ?? (detectedCity ?? "—"),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: detectingLocation
                                      ? null
                                      : _detectLocation,
                                  icon: const Icon(Icons.my_location, size: 18),
                                  label: detectingLocation
                                      ? const Text("Detecting...")
                                      : const Text("Detect"),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (detectedCity != null)
                                  Text(
                                    "$detectedCity${detectedCountry != null ? ', $detectedCountry' : ''}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // interests
                        // interests
                        _sectionCard(
                          title: t(context, "interests"),
                          children: [
                            _infoRow(
                              t(context, "interests"),
                              userData?['interests'] ?? '—',
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // LOGOUT BUTTON (moved here)
                        Center(
                          child: OutlinedButton.icon(
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.redAccent,
                              size: 20,
                            ),
                            label: Text(
                              t(context, "logout"),
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Colors.redAccent,
                                width: 1.4,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _logout,
                          ),
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
