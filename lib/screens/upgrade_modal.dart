import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:confetti/confetti.dart';

class UpgradeModal extends StatefulWidget {
  const UpgradeModal({super.key});

  @override
  State<UpgradeModal> createState() => _UpgradeModalState();
}

class _UpgradeModalState extends State<UpgradeModal> {
  final _formKey = GlobalKey<FormState>();
  String _selectedPlan = 'Premium Monthly';
  bool _isSubmitting = false;

  // Payment controllers
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _submitUpgrade() async {
  setState(() => _isSubmitting = true);
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not logged in');

    // 🔹 Check if a pending request already exists
    final doc = await FirebaseFirestore.instance
        .collection('premium_requests')
        .doc(user.uid)
        .get();

    if (doc.exists && doc['status'] == 'Pending') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your request is already in process')),
      );
      return;
    }

    // 🔹 Create a new request
    await FirebaseFirestore.instance
        .collection('premium_requests')
        .doc(user.uid)
        .set({
      'userId': user.uid,
      'plan_type': _selectedPlan,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text(
              'Your request has been submitted! Admin will review it.')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Upgrade request failed: $e')),
    );
  } finally {
    setState(() => _isSubmitting = false);
  }
}

  // Future<void> _submitUpgrade() async {
  //   if (!_formKey.currentState!.validate()) return;
  //   setState(() => _isSubmitting = true);

  //   try {
  //     final user = FirebaseAuth.instance.currentUser;
  //     if (user == null) throw Exception('User not logged in');

  //     // 🔹 Save plan info to Firebase
  //     await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
  //       'plan_type': _selectedPlan,
  //       'is_premium': true,
  //       'upgradedAt': FieldValue.serverTimestamp(),
  //     }, SetOptions(merge: true));

  //     _confettiController.play(); // trigger confetti
  //     await Future.delayed(const Duration(seconds: 2));

  //     Navigator.pop(context); // close modal

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Successfully upgraded to Premium!')),
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Upgrade failed: $e')),
  //     );
  //   } finally {
  //     setState(() => _isSubmitting = false);
  //   }
  // }

   @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox();

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('premium_requests')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        String status = '';
        if (snapshot.hasData && snapshot.data!.exists) {
          status = snapshot.data!['status'] ?? 'Pending';
          // 🔹 Play confetti if approved
          if (status == 'Approved') _confettiController.play();
        }

        return Stack(
      children: [
        SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Back button
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black87),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                // Premium Icon
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.amber.shade400, Colors.orange.shade600],
                    ),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(20),
                  child: const Icon(Icons.workspace_premium,
                      size: 48, color: Colors.white),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Upgrade to Premium",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                 Text(
                      status == 'Pending'
                          ? "Your request is in process..."
                          : status == 'Approved'
                              ? "Your request has been approved! 🎉"
                              : status == 'Rejected'
                                  ? "Your request was rejected."
                                  : "Unlock all premium features, including AI chat without limits, private circles, and more.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 14, color: Colors.black87),
                    ),
                    const SizedBox(height: 16),
                    // 🔹 Show form only if no pending/approved request
                    if (status == '' || status == 'Rejected') ...[
                      // Plan selector
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedPlan,
                      decoration: const InputDecoration(
                        labelText: 'Select Plan',
                        border: InputBorder.none,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Premium Monthly',
                          child: Text('Premium Monthly - \$4.99'),
                        ),
                        DropdownMenuItem(
                          value: 'Premium Yearly',
                          child: Text('Premium Yearly - \$49.99'),
                        ),
                      ],
                      onChanged: (v) => setState(() => _selectedPlan = v!),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Payment Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          child: TextFormField(
                            controller: _cardNumberController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Card Number',
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.credit_card),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Card number required';
                              }
                              if (v.length != 16) return 'Enter 16 digits';
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: TextFormField(
                                  controller: _expiryController,
                                  readOnly: true, 
                                  // keyboardType: TextInputType.datetime,
                                  decoration: const InputDecoration(
                                    labelText: 'MM/YY',
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.calendar_month),
                                  ),
                                  onTap: () async {
                                    final now = DateTime.now();
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: now,
                                      firstDate: now,
                                      lastDate: DateTime(now.year + 10),
                                      initialEntryMode: DatePickerEntryMode.calendar,
                                      // selectableDayPredicate: (date) {
                                      //   // Only allow first day of each month
                                      //   return date.day == 1;
                                      // },
                                    );
                                    if (picked != null) {
                                      // Format as MM/YY
                                      final month = picked.month.toString().padLeft(2, '0');
                                      final year = picked.year.toString().substring(2); // last 2 digits
                                      _expiryController.text = "$month/$year";
                                    }
                                  },
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Expiry required';
                                    }
                                    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(v)) {
                                      return 'MM/YY';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: TextFormField(
                                  controller: _cvvController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'CVV',
                                    border: InputBorder.none,
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'CVV required';
                                    }
                                    if (v.length != 3) return '3 digits only';
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      backgroundColor: Colors.orange.shade600,
                    ),
                    onPressed: _isSubmitting ? null : _submitUpgrade,
                    child: _isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Upgrade Now",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                           ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

         // 🔹 Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple
                ],
                numberOfParticles: 30,
                gravity: 0.3,
                maxBlastForce: 20,
                minBlastForce: 10,
              ),
            ),
          ],
        );
      },
    );
  }
}