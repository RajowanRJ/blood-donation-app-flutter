import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/donor_model.dart';
import '../utils/constants.dart';
import '../services/firestore_service.dart';

class DonorCalendarScreen extends StatefulWidget {
  final String phone;
  final String pinHash;

  const DonorCalendarScreen({super.key, required this.phone, required this.pinHash});

  @override
  State<DonorCalendarScreen> createState() => _DonorCalendarScreenState();
}

class _DonorCalendarScreenState extends State<DonorCalendarScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  DonorModel? _donor;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDonor();
  }

  Future<void> _loadDonor() async {
    _donor = await _firestoreService.getDonorByPhoneAndPin(widget.phone, widget.pinHash);
    if (_donor != null) {
      await _firestoreService.checkAndRestoreAvailability(_donor!.id!);
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    if (_donor == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Calendar'), backgroundColor: AppColors.primary, foregroundColor: Colors.white,),
        body: const Center(child: Text("Donor profile not found with given credentials")),
      );
    }

    final DateTime now = DateTime.now();
    int differenceDays = 0;
    bool canDonate = _donor!.isAvailable;
    if (_donor!.availableAfter != null) {
      differenceDays = _donor!.availableAfter!.difference(now).inDays;
      if (differenceDays <= 0) {
        canDonate = true;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Donation Calendar'), backgroundColor: AppColors.primary, foregroundColor: Colors.white,),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (!canDonate && differenceDays > 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '⏳ You can donate again in $differenceDays days',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            TableCalendar(
              firstDay: DateTime.utc(now.year - 5, 1, 1),
              lastDay: DateTime.utc(now.year + 5, 12, 31),
              focusedDay: now,
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) {
                  if (_donor!.lastDonatedDate != null && isSameDay(day, _donor!.lastDonatedDate)) {
                    return Container(
                      margin: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text('${day.day}', style: const TextStyle(color: Colors.white)),
                    );
                  }
                  if (_donor!.availableAfter != null && isSameDay(day, _donor!.availableAfter)) {
                    return Container(
                      margin: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text('${day.day}', style: const TextStyle(color: Colors.white)),
                    );
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Container(width: 16, height: 16, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                const Text('Last Donated Date'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(width: 16, height: 16, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                const Text('Available After'),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/requests', arguments: _donor!.id);
                },
                child: const Text('View Incoming Requests'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
