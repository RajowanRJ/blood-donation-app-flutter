import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/donor_model.dart';
import '../models/blood_request_model.dart';
import '../services/firestore_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_input_field.dart';
import '../widgets/donor_card.dart';
import '../utils/validators.dart';
import '../utils/haversine.dart';

class RequestBloodScreen extends StatefulWidget {
  const RequestBloodScreen({super.key});

  @override
  State<RequestBloodScreen> createState() => _RequestBloodScreenState();
}

class _RequestBloodScreenState extends State<RequestBloodScreen> {
  final TextEditingController _locationController = TextEditingController();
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

  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();

  List<DonorModel> _searchResults = [];
  bool _isLoading = false;
  bool _searched = false;
  Position? _currentPosition;

  Future<void> _fetchLocation() async {
    Position? pos = await LocationService.getCurrentLocation();
    if (pos == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permission required or service disabled'),
          ),
        );
      }
      return;
    }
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
  }

  Future<void> _searchDonors() async {
    if (_selectedBloodGroup == null ||
        _locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select blood group and enter location'),
        ),
      );
      return;
    }

    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please use the GPS button to fetch your coordinates for searching',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _searched = true;
    });

    try {
      _searchResults = await _firestoreService.searchDonors(
        _selectedBloodGroup!,
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );
    } catch (e) {
      _searchResults = [];
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onRequestBlood(DonorModel donor) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Request Blood', style: AppTextStyles.sectionHeader),
                const SizedBox(height: 16),
                CustomInputField(
                  label: 'Your Full Name *',
                  controller: nameController,
                  validator: (v) => Validators.validateEmpty(v, 'Name'),
                ),
                CustomInputField(
                  label: 'Your Mobile Number *',
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 11,
                  validator: Validators.validatePhoneBD,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(context);
                        _submitRequest(
                          donor,
                          nameController.text,
                          phoneController.text,
                        );
                      }
                    },
                    child: const Text('Confirm Request'),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submitRequest(
    DonorModel donor,
    String requesterName,
    String requesterPhone,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final req = BloodRequestModel(
        requesterName: requesterName,
        requesterPhone: requesterPhone,
        donorId: donor.id!,
        bloodGroup: _selectedBloodGroup!,
        locationAddress: _locationController.text,
        locationLat: _currentPosition!.latitude,
        locationLng: _currentPosition!.longitude,
        status: 'pending',
        timestamp: DateTime.now(),
      );

      await _firestoreService.sendBloodRequest(req);

      if (donor.fcmToken.isNotEmpty) {
        await _notificationService.sendPushNotification(
          donor.fcmToken,
          '🩸 Blood Request Received',
          '$requesterName needs ${_selectedBloodGroup!} blood near you.',
        );
      }

      if (mounted) {
        Navigator.pop(context); // pop loading
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Request Sent!'),
            content: Text(
              'Your request has been sent to ${donor.fullName.split(' ')[0]}.\nYou will see their contact number only after they accept the request.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context); // pop loading
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request for Blood'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // SECTION A: Location Input Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '📍 Your Location',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _locationController,
                          decoration: InputDecoration(
                            hintText: 'Enter location',
                            suffixIcon: IconButton(
                              icon: const Icon(
                                Icons.my_location,
                                color: AppColors.primary,
                              ),
                              onPressed: _fetchLocation,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION B: Blood Group Selection
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '🩸 Select Blood Group',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedBloodGroup,
                          decoration: const InputDecoration(
                            hintText: 'Select group',
                          ),
                          items: _bloodGroups.map((group) {
                            return DropdownMenuItem<String>(
                              value: group,
                              child: Text(
                                group,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => _selectedBloodGroup = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // SECTION C: Search Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _searchDonors,
                      icon: const Icon(Icons.search),
                      label: const Text(
                        'Search Nearby Donors',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          if (_isLoading)
            const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_searched && _searchResults.isEmpty)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'No donors found nearby for this blood group.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final donor = _searchResults[index];
                  double dist = _currentPosition != null
                      ? Haversine.distance(
                          _currentPosition!.latitude,
                          _currentPosition!.longitude,
                          donor.locationLat,
                          donor.locationLng,
                        )
                      : 0.0;
                  return DonorCard(
                    donor: donor,
                    distance: dist,
                    onRequestTap: () => _onRequestBlood(donor),
                  );
                }, childCount: _searchResults.length),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}
