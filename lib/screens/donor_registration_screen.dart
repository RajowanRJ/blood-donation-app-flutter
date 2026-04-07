import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import '../models/donor_model.dart';
import '../services/firestore_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/custom_input_field.dart';

class DonorRegistrationScreen extends StatefulWidget {
  const DonorRegistrationScreen({super.key});

  @override
  State<DonorRegistrationScreen> createState() =>
      _DonorRegistrationScreenState();
}

class _DonorRegistrationScreenState extends State<DonorRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();

  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
  String? _selectedBloodGroup;
  String _selectedCountryCode = '+88';
  Position? _currentPosition;

  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();

  Future<void> _fetchLocation() async {
    Position? pos = await LocationService.getCurrentLocation();
    if (pos != null) {
      _currentPosition = pos;
      String? address = await LocationService.getAddressFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      if (address != null && mounted) {
        setState(() {
          _locationController.text = address;
        });
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not fetch location')),
        );
      }
    }
  }

  String _hashPin(String pin) {
    var bytes = utf8.encode(pin);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBloodGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select blood group')),
      );
      return;
    }
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fetch precise location via GPS icon first'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      String? token = await _notificationService.getFCMToken();

      final donor = DonorModel(
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        countryCode: _selectedCountryCode,
        locationAddress: _locationController.text.trim(),
        locationLat: _currentPosition!.latitude,
        locationLng: _currentPosition!.longitude,
        homeDistrict: _districtController.text.trim(),
        bloodGroup: _selectedBloodGroup!,
        pinHash: _hashPin(_pinController.text),
        isAvailable: true,
        fcmToken: token ?? '',
        registeredAt: DateTime.now(),
      );

      await _firestoreService.addDonor(donor);

      if (mounted) {
        Navigator.pop(context); // close dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registration successful! You are now listed as a donor.',
            ),
          ),
        );
        Navigator.pop(context); // back to dashboard
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register as Donor'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF9F9),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomInputField(
                  label: 'Full Name (NID Preferred) *',
                  controller: _nameController,
                  validator: (v) => Validators.validateEmpty(v, 'Name'),
                  maxLength: 80,
                ),

                const Text('Phone Number *', style: AppTextStyles.inputLabel),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: DropdownButton<String>(
                        value: _selectedCountryCode,
                        underline: const SizedBox(),
                        items: ['+88', '+1', '+91']
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedCountryCode = val!),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.number,
                        maxLength: 11,
                        validator: Validators.validatePhoneBD,
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: 'e.g. 017...',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const Text('Blood Group *', style: AppTextStyles.inputLabel),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedBloodGroup,
                  decoration: const InputDecoration(hintText: 'Select group'),
                  items: _bloodGroups.map((group) {
                    return DropdownMenuItem<String>(
                      value: group,
                      child: Text(group),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedBloodGroup = val),
                ),
                const SizedBox(height: 16),

                CustomInputField(
                  label: 'Current Location *',
                  controller: _locationController,
                  validator: (v) => Validators.validateEmpty(v, 'Location'),
                  trailingIcon: IconButton(
                    icon: const Icon(
                      Icons.my_location,
                      color: AppColors.primary,
                    ),
                    onPressed: _fetchLocation,
                  ),
                ),

                CustomInputField(
                  label: 'Home District *',
                  controller: _districtController,
                  maxLength: 50,
                  validator: (v) => Validators.validateEmpty(v, 'District'),
                ),

                CustomInputField(
                  label: 'Set 5-Digit PIN *',
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 5,
                  validator: Validators.validatePin,
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 0, bottom: 24),
                  child: Text(
                    'Used to edit your profile later',
                    style: TextStyle(fontSize: 11, color: AppColors.subtitle),
                  ),
                ),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _submitRegistration,
                    icon: const Icon(Icons.check_circle),
                    label: const Text(
                      'Submit Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
