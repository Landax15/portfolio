// File: lib/pages/payment/payment_page.dart
// Payment page — advanced: scan (mock OCR), animated card flip, fingerprint + PIN fallback.
// Works for Android (local_auth). If you get local_auth iOS errors, don't add iOS plugin.

import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import '../../models/flight_model.dart';

class PaymentPage extends StatefulWidget {
  final FlightModel flight;
  final DateTime date;
  final TimeOfDay time;
  final int pax;

  const PaymentPage({
    super.key,
    required this.flight,
    required this.date,
    required this.time,
    required this.pax,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> with TickerProviderStateMixin {
  // controllers
  final TextEditingController _cardNum = TextEditingController();
  final TextEditingController _cardHolder = TextEditingController();
  final TextEditingController _expiry = TextEditingController();
  final TextEditingController _cvv = TextEditingController();
  final TextEditingController _pinCtrl = TextEditingController();

  // animation controllers
  late final AnimationController _flipCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _flipAnim;

  // image pick (scan)
  final ImagePicker _picker = ImagePicker();
  File? _scannedImage;

  // payment state
  bool _isProcessing = false;
  bool _useFingerprint = true;
  bool _showPinSheet = false;

  final LocalAuthentication _auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _flipCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _flipAnim = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _flipCtrl, curve: Curves.easeInOut));
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

    // optional: prefill holder from environment
    _cardHolder.text = "";
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    _pulseCtrl.dispose();
    _cardNum.dispose();
    _cardHolder.dispose();
    _expiry.dispose();
    _cvv.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  double get _total => widget.flight.price * widget.pax;

  // helper: format card grouping 4
  String _formatCard(String raw) {
    final s = raw.replaceAll(RegExp(r'\s+'), '');
    return s.isEmpty ? '' : s.replaceAllMapped(RegExp(r'.{1,4}'), (m) => '${m.group(0)} ').trim();
  }

  // mock scan using camera/gallery -> autofill fields (demo)
  Future<void> _scanCard(ImageSource src) async {
    try {
      final x = await _picker.pickImage(source: src, imageQuality: 70);
      if (x == null) return;
      setState(() {
        _scannedImage = File(x.path);
      });

      // small delay to feel like processing
      await Future.delayed(const Duration(milliseconds: 600));

      // MOCK OCR result -- replace with real OCR if you add it
      final demoNum = "5555444433331111";
      final demoHolder = "NURINA LARASWATI";
      final demoExp = DateFormat('MM/yy').format(DateTime.now().add(const Duration(days: 365 * 3)));
      final demoCvv = "123";

      setState(() {
        _cardNum.text = _formatCard(demoNum);
        _cardHolder.text = demoHolder;
        _expiry.text = demoExp;
        _cvv.text = demoCvv;
      });

      // little card flip animation to show result
      await _flipCtrl.forward();
      await Future.delayed(const Duration(milliseconds: 600));
      await _flipCtrl.reverse();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Card scanned (mock) — autofilled")));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Scan error: $e")));
    }
  }

  // biometric authentication (Android friendly)
 // biometric authentication (Android friendly) - Version corrigée

Future<bool> _authenticateBiometric() async {
  try {
    final LocalAuthentication auth = LocalAuthentication();
    
    // Méthode 1: Vérification basique
    final bool canCheck = await auth.canCheckBiometrics;
    if (!canCheck) return false;
    
    // Méthode 2: Vérifications détaillées
    final List<BiometricType> availableBiometrics = await auth.getAvailableBiometrics();
    if (availableBiometrics.isEmpty) return false;

    // Authentification avec paramètres SIMPLES
    final bool didAuth = await auth.authenticate(
      localizedReason: 'Confirm payment with fingerprint',
    );
    
    return didAuth;
  } catch (e) {
    print('Authentication error: $e');
    return false;
  }
}
  Future<void> _startPayment() async {
    // simple validation
    final cleanedCard = _cardNum.text.replaceAll(' ', '');
    if (cleanedCard.length < 12 || _cardHolder.text.trim().isEmpty || _expiry.text.trim().isEmpty || _cvv.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill valid card details')));
      return;
    }

    // flip to back for security feel
    await _flipCtrl.forward();

    // try biometric
    bool ok = false;
    if (_useFingerprint) {
      ok = await _authenticateBiometric();
    }

    if (ok) {
      await _performPayment();
      return;
    }

    // biometric failed or disabled -> show PIN fallback
    setState(() {
      _showPinSheet = true;
    });
  }

  Future<void> _performPayment() async {
    setState(() => _isProcessing = true);
    // fake progress
    await Future.delayed(const Duration(milliseconds: 800));
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isProcessing = false);

    // success
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment successful ✅')));
      // close page and return success
      Navigator.pop(context, true);
    }
  }

  Future<void> _confirmPin() async {
    final pin = _pinCtrl.text.trim();
    if (pin == '1234') {
      setState(() => _showPinSheet = false);
      _pinCtrl.clear();
      await _performPayment();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid PIN')));
    }
  }

  String _brandFromNumber(String input) {
    final s = input.replaceAll(' ', '');
    if (s.startsWith('4')) return 'Visa';
    if (s.startsWith('5')) return 'MasterCard';
    return 'Card';
  }

  Widget _cardFront(bool isDark) {
    final formatted = _cardNum.text.isEmpty ? '#### #### #### ####' : _cardNum.text;
    final holder = _cardHolder.text.isEmpty ? 'CARD HOLDER' : _cardHolder.text;
    final expiry = _expiry.text.isEmpty ? 'MM/YY' : _expiry.text;
    final brand = _brandFromNumber(_cardNum.text);

    return _cardBase(
      isDark: isDark,
      child: Stack(children: [
        Positioned(left: -30, top: -20, child: Opacity(opacity: 0.08, child: Container(width: 120, height: 120, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white)))),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.sim_card, size: 28, color: Colors.yellow),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(brand, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 6),
              Row(children: [
                Container(width: 22, height: 22, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red)),
                const SizedBox(width: 6),
                Container(width: 22, height: 22, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.orange)),
              ])
            ])
          ]),
          const Spacer(),
          Text(formatted, style: const TextStyle(fontSize: 20, letterSpacing: 1.6, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Card Holder', style: TextStyle(color: Colors.white70, fontSize: 11)),
              const SizedBox(height: 4),
              Text(holder, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
            ]),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Expiry', style: TextStyle(color: Colors.white70, fontSize: 11)),
              const SizedBox(height: 4),
              Text(expiry, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
            ]),
          ])
        ])
      ]),
    );
  }

  Widget _cardBack(bool isDark) {
    final cvv = _cvv.text.isEmpty ? '***' : '*' * _cvv.text.length;
    return _cardBase(
      isDark: isDark,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(height: 36, color: Colors.black87),
        const SizedBox(height: 12),
        Container(
          height: 36,
          color: isDark ? Colors.white12 : Colors.grey.shade200,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.centerRight,
          child: Text(cvv, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 18),
        const Text('Signature', style: TextStyle(fontSize: 10, color: Colors.white70)),
        Container(height: 32, color: Colors.white70, margin: const EdgeInsets.only(top: 6)),
        const Spacer(),
        Align(alignment: Alignment.bottomRight, child: Text('Thank you', style: TextStyle(color: Colors.white.withOpacity(0.8)))),
      ]),
    );
  }

  Widget _cardBase({required bool isDark, required Widget child}) {
    final bg1 = isDark ? Colors.deepPurple.shade700 : Colors.purple;
    final bg2 = isDark ? Colors.black87 : Colors.pinkAccent;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(colors: [bg1, bg2], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12, offset: const Offset(0, 8))],
      ),
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateStr = DateFormat.yMMMMd().format(widget.date);
    final timeStr = widget.time.format(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: SafeArea(
        child: Stack(
          children: [
            // content scroll area
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // flight summary
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12), boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, 4))
                  ]),
                  child: Row(children: [
                    CircleAvatar(radius: 22, backgroundColor: Colors.blue.shade100, child: const Icon(Icons.flight_takeoff, color: Colors.blue)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text("${widget.flight.from} → ${widget.flight.to}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("$dateStr • $timeStr • ${widget.flight.duration}", style: TextStyle(color: Colors.grey.shade700)),
                    ])),
                    Text("${_total.toStringAsFixed(0)}€", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))
                  ]),
                ),

                const SizedBox(height: 16),

                // animated flip card preview
                GestureDetector(
                  onTap: () {
                    if (_flipCtrl.status == AnimationStatus.dismissed) {
                      _flipCtrl.forward();
                    } else if (_flipCtrl.status == AnimationStatus.completed) {
                      _flipCtrl.reverse();
                    }
                  },
                  child: AnimatedBuilder(
                    animation: _flipAnim,
                    builder: (ctx, ch) {
                      final val = _flipAnim.value; // 0..1
                      final angle = val * math.pi;
                      final transform = Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(angle);
                      final showBack = angle > math.pi / 2;
                      return Transform(
                        transform: transform,
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: double.infinity,
                          child: showBack ? Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.rotationY(math.pi),
                            child: _cardBack(isDark),
                          ) : _cardFront(isDark),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 14),

                // scan + gallery + brand chip
                Row(children: [
                  ElevatedButton.icon(
                    onPressed: () => _scanCard(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Scan card"),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => _scanCard(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text("Gallery"),
                  ),
                  const Spacer(),
                  Chip(
                    backgroundColor: isDark ? Colors.white12 : Colors.grey.shade100,
                    label: Text(_brandFromNumber(_cardNum.text.isEmpty ? "" : _cardNum.text)),
                  )
                ]),

                const SizedBox(height: 12),

                // form fields
                TextField(
                  controller: _cardNum,
                  keyboardType: TextInputType.number,
                  onChanged: (v) {
                    final formatted = _formatCard(v);
                    if (formatted != v) {
                      _cardNum.value = TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
                    }
                    setState(() {});
                  },
                  decoration: const InputDecoration(labelText: "Card number", border: OutlineInputBorder()),
                ),

                const SizedBox(height: 10),

                Row(children: [
                  Expanded(child: TextField(controller: _cardHolder, decoration: const InputDecoration(labelText: "Card holder", border: OutlineInputBorder()))),
                  const SizedBox(width: 8),
                  SizedBox(width: 110, child: TextField(controller: _expiry, decoration: const InputDecoration(labelText: "MM/YY", border: OutlineInputBorder()))),
                  const SizedBox(width: 8),
                  SizedBox(width: 90, child: TextField(controller: _cvv, obscureText: true, decoration: const InputDecoration(labelText: "CVV", border: OutlineInputBorder()))),
                ]),

                const SizedBox(height: 12),

                // fingerprint toggle + preview scanned image
                Row(children: [
                  Switch(value: _useFingerprint, onChanged: (v) => setState(() => _useFingerprint = v)),
                  const SizedBox(width: 6),
                  const Text("Use fingerprint"),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      if (_scannedImage != null) {
                        showDialog(context: context, builder: (ctx) => Dialog(child: Column(mainAxisSize: MainAxisSize.min, children: [Image.file(_scannedImage!), TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Close"))])));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No scanned image")));
                      }
                    },
                    icon: const Icon(Icons.image),
                  )
                ]),

                const SizedBox(height: 18),

                // Pay button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _startPayment,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: _isProcessing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text("Pay ${_total.toStringAsFixed(0)}€"),
                  ),
                ),

                const SizedBox(height: 14),
                Center(child: Text("Secure payment — demo only", style: TextStyle(color: Colors.grey.shade600))),
                const SizedBox(height: 80),
              ]),
            ),

            // pulsing "Encrypted" badge top-right
            Positioned(
              top: 12,
              right: 14,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.05).animate(_pulseCtrl),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(20)),
                  child: Row(children: const [Icon(Icons.lock, size: 16), SizedBox(width: 6), Text("Encrypted")]),
                ),
              ),
            ),

            // PIN bottom sheet overlay when biometric fails / disabled
            if (_showPinSheet)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () {}, // block
                  child: Container(
                    color: Colors.black45,
                    child: Center(
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.86,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Theme.of(context).dialogBackgroundColor, borderRadius: BorderRadius.circular(12)),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Text("Enter PIN to confirm", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 12),
                          TextField(controller: _pinCtrl, keyboardType: TextInputType.number, obscureText: true, maxLength: 4, decoration: const InputDecoration(labelText: "4-digit PIN", border: OutlineInputBorder())),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(child: OutlinedButton(onPressed: () { setState(() { _showPinSheet = false; _pinCtrl.clear(); _flipCtrl.reverse(); }); }, child: const Text("Cancel"))),
                            const SizedBox(width: 10),
                            Expanded(child: ElevatedButton(onPressed: _confirmPin, child: const Text("Confirm"))),
                          ]),
                          const SizedBox(height: 8),
                          const Text("Demo PIN: 1234", style: TextStyle(color: Colors.grey)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
