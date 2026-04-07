import 'package:flutter/material.dart';
import '../models/blood_request_model.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';

class ActiveRequestsScreen extends StatefulWidget {
  final String donorId;

  const ActiveRequestsScreen({super.key, required this.donorId});

  @override
  State<ActiveRequestsScreen> createState() => _ActiveRequestsScreenState();
}

class _ActiveRequestsScreenState extends State<ActiveRequestsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  void _acceptRequest(BloodRequestModel request) async {
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
    try {
      await _firestoreService.acceptRequestAndUpdateDonor(request.id!, widget.donorId);
      
      if (mounted) {
        Navigator.pop(context); // close loader
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Request Accepted!'),
            content: Text('Requester: ${request.requesterName}\nPhone: ${request.requesterPhone}\n\nPlease contact them.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
            ],
          )
        );
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _cancelRequest(BloodRequestModel request) {
    String selectedReason = 'Donor unavailable at the moment';
    final List<String> reasons = [
      'Donor already got blood from another source',
      'Donor unavailable at the moment',
      'Location too far',
      'Medical reason',
      'Other'
    ];
    final TextEditingController otherController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSB) {
            return AlertDialog(
              title: const Text('Reason for Cancellation'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    isExpanded: true,
                    value: selectedReason,
                    items: reasons.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                    onChanged: (val) => setStateSB(() => selectedReason = val!),
                  ),
                  if (selectedReason == 'Other')
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: TextField(
                        controller: otherController,
                        maxLength: 100,
                        decoration: const InputDecoration(hintText: 'Please describe'),
                      ),
                    )
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                ElevatedButton(
                  onPressed: () async {
                    String reason = selectedReason == 'Other' ? otherController.text : selectedReason;
                    Navigator.pop(context);
                    await _firestoreService.updateRequestStatus(request.id!, 'cancelled', reason: reason);
                  },
                  child: const Text('Confirm Cancellation'),
                )
              ],
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Active Requests'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: StreamBuilder<List<BloodRequestModel>>(
        stream: _firestoreService.getRequestsForDonor(widget.donorId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No active requests.'));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final req = snapshot.data![index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(req.requesterName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 4),
                      Text('Needs ${req.bloodGroup}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('📍 ${req.locationAddress}', style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 12),
                      if (req.status == 'pending')
                        Row(
                          children: [
                            Expanded(child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                              onPressed: () => _acceptRequest(req),
                              child: const Text('✅ Accept'),
                            )),
                            const SizedBox(width: 8),
                            Expanded(child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              onPressed: () => _cancelRequest(req),
                              child: const Text('❌ Cancel'),
                            )),
                          ],
                        )
                      else if (req.status == 'accepted')
                        const Center(child: Text('Status: Accepted', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)))
                      else
                        const Center(child: Text('Status: Cancelled', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)))
                    ],
                  ),
                ),
              );
            },
          );
        }
      ),
    );
  }
}
