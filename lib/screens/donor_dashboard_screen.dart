import 'package:flutter/material.dart';
import '../widgets/dashboard_card.dart';
import '../services/firestore_service.dart';
import '../models/donor_model.dart';

class DonorDashboardScreen extends StatefulWidget {
  final String donorId;
  const DonorDashboardScreen({super.key, required this.donorId});

  @override
  State<DonorDashboardScreen> createState() => _DonorDashboardScreenState();
}

class _DonorDashboardScreenState extends State<DonorDashboardScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  DonorModel? _donor;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final docSnapshot = await _firestoreService.db.collection('donors').doc(widget.donorId).get();
      if(docSnapshot.exists && mounted) {
        setState(() {
          _donor = DonorModel.fromMap(docSnapshot.data() as Map<String, dynamic>, docSnapshot.id);
        });
      }
    } catch(e) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Donor Profile')),
      body: _donor == null 
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Welcome, ${_donor!.fullName}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              DashboardCard(
                title: 'Pending Requests',
                subtitle: 'Approve or Reject blood requests',
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                titleColor: Theme.of(context).colorScheme.onPrimaryContainer,
                onTap: () => Navigator.pushNamed(context, '/requests', arguments: widget.donorId),
              ),
              DashboardCard(
                title: 'My Calendar',
                subtitle: 'Manage availability & cooldowns',
                backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                titleColor: Theme.of(context).colorScheme.onSecondaryContainer,
                onTap: () {
                  Navigator.pushNamed(context, '/calendar', arguments: {
                    'phone': _donor!.phone,
                    'pinHash': _donor!.pinHash
                  });
                },
              ),
            ]
        ),
    );
  }
}
