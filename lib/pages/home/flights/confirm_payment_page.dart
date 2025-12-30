import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class ConfirmPaymentPage extends StatefulWidget {
  final double amount;
  final String phone;

  ConfirmPaymentPage({required this.amount, required this.phone});

  @override
  _ConfirmPaymentPageState createState() => _ConfirmPaymentPageState();
}

class _ConfirmPaymentPageState extends State<ConfirmPaymentPage> {
  final LocalAuthentication auth = LocalAuthentication();
  final TextEditingController pinController = TextEditingController();

  Future<bool> authenticateWithBiometrics() async {
    try {
      bool didAuthenticate = await auth.authenticate(
        localizedReason: "Authenticate to confirm payment",
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
      return didAuthenticate;
    } catch (e) {
      print("Biometric error: $e");
      return false;
    }
  }

  void confirmPayment() async {
    String pin = pinController.text.trim();

    // Check PIN first
    if (pin != "1234") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ PIN incorrect")),
      );
      return;
    }

    // Request fingerprint ALWAYS
    bool isBiometricOk = await authenticateWithBiometrics();

    if (!isBiometricOk) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Fingerprint failed")),
      );
      return;
    }

    // SUCCESS
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentSuccessPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Confirm Payment")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Amount: ${widget.amount} DT",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("To: ${widget.phone}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 30),

            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Enter PIN",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 30),

            ElevatedButton(
              onPressed: confirmPayment,
              child: Text("Confirm"),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentSuccessPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green,
      body: Center(
        child: Text(
          "Payment Successful",
          style: TextStyle(color: Colors.white, fontSize: 26),
        ),
      ),
    );
  }
}
