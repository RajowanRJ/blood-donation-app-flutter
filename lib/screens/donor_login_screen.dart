import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../services/firestore_service.dart';
import '../widgets/custom_input_field.dart';

class DonorLoginScreen extends StatefulWidget {
  const DonorLoginScreen({super.key});

  @override
  State<DonorLoginScreen> createState() => _DonorLoginScreenState();
}

class _DonorLoginScreenState extends State<DonorLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;

  String _hashPin(String pin) {
    var bytes = utf8.encode(pin);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> _login() async {
    if (_phoneController.text.trim().isEmpty || _pinController.text.trim().length != 5) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid phone and exactly 5-digit PIN')));
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final String pinHash = _hashPin(_pinController.text.trim());
      String phone = _phoneController.text.trim();
      final donor = await _firestoreService.getDonorByPhoneAndPin(phone, pinHash);
      
      setState(() => _isLoading = false);
      
      if (donor != null) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/donor_dashboard', arguments: donor.id);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid Phone or PIN. Please try again or ensure your Firebase database has your info.')));
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Donor Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 24),
            CustomInputField(
              label: 'Mobile Number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            CustomInputField(
              label: '5-Digit PIN',
              controller: _pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 5,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _login,
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
