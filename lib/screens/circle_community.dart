import 'package:ainest/screens/upgrade_modal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/services.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: const SplashDecision(),
//     );
//   }
// }

class SplashCircle extends StatefulWidget {
  const SplashCircle({super.key});

  @override
  State<SplashCircle> createState() => _SplashCircleState();
}

class _SplashCircleState extends State<SplashCircle> {
  

  @override
  Widget build(BuildContext context) {
    return const CircleCommunityWelcome();
  }
}

class CircleCommunityWelcome extends StatelessWidget {
  const CircleCommunityWelcome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F2),
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -0.2),
                      radius: 0.9,
                      colors: [Color(0xFFB3E5FC), Color(0xFF0288D1)],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
                Lottie.asset('assets/lottie/circle.json', height: 300),
                const Positioned(
                  top: 40,
                  right: 20,
                  child: Icon(Icons.chat, color: Colors.blue, size: 36),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FadeInDown(
                        delay: const Duration(milliseconds: 300),
                        child: Text(
                          'Connect with Your Circle',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FadeInUp(
                        delay: const Duration(milliseconds: 600),
                        child: Text(
                          'Engage in meaningful conversations and share your thoughts.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('seenOnboarding', true);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CircleCommunityPage(),
                            ),
                          );
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFFB3E5FC), Color(0xFF0288D1)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blueAccent,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  left: 10,
                  top: 10,
                  child: Icon(Icons.people, color: Colors.blue, size: 32),
                ),
                const Positioned(
                  right: 20,
                  bottom: 20,
                  child: Icon(Icons.favorite, color: Colors.red, size: 30),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
//................ JoinCirclePage.......................

class JoinCirclePage extends StatefulWidget {
  const JoinCirclePage({super.key});

  @override
  State<JoinCirclePage> createState() => _JoinCirclePageState();
}

class _JoinCirclePageState extends State<JoinCirclePage> {
  // Starting sample circles with unique ids
  // final List<Map<String, dynamic>> _allCircles = [
  //   {
  //     'id': 1,
  //     "title": "Mental Wellness",
  //     "desc": "A safe space to talk about your mental health.",
  //     "members": 250,
  //     "joined": true,
  //     "tags": ["Mental Health"]
  //   },
  //   {
  //     'id': 2,
  //     "title": "Study Circle",
  //     "desc": "Focus room to study together using Pomodoro.",
  //     "members": 120,
  //     "joined": false,
  //     "tags": ["Study", "Productivity"]
  //   },
  //   {
  //     'id': 3,
  //     "title": "Late Night Talkers",
  //     "desc": "An anonymous chat room active at night.",
  //     "members": 300,
  //     "joined": false,
  //     "tags": ["Anonymous", "Chat"]
  //   },
  //   {
  //     'id': 4,
  //     "title": "Focus & Grow",
  //     "desc": "A buddy system for consistent productivity.",
  //     "members": 75,
  //     "joined": false,
  //     "tags": ["Productivity", "Goals"]
  //   },
  // ];

  late final String _uid;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _allCircles = [];
  List<Map<String, dynamic>> _filteredCircles = [];
  final TextEditingController _searchController = TextEditingController();
  bool is_premium = false;
  final _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    
    _filteredCircles = List<Map<String, dynamic>>.from(_allCircles);
    _uid = FirebaseAuth.instance.currentUser!.uid;
    _loadUserPlan();
    _listenCircles();
  }

  Future<void> _loadUserPlan() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final doc = await _firestore.collection("users").doc(uid).get();
    setState(() {
      is_premium = doc.data()?["is_premium"] ?? false;
    });
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
          title: const Text("Premium Feature 🔒"),
          content: const Text(
            "Joining private circles is a premium feature.\nUpgrade to premium to unlock this.",
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Upgrade"),
              onPressed: () {
              Navigator.pop(context);
              _showUpgradeModal(); // 👈 Show modal form
            },
          ),
        ],
      ),
    );
  }

  void _showUpgradeModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 400,
           child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
                Icon(Icons.workspace_premium, size: 64, color: Colors.amber),
                SizedBox(height: 12),
                Text(
                  "🌟 Upgrade to Premium",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                 const SizedBox(height: 12),
                const Text(
                    "Get access to private groups and exclusive features by upgrading your plan.",
                    textAlign: TextAlign.center,
                  ),
                // 🔧 Replace below with your actual form/buttons
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // close the current dialog first
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const UpgradeModal(), // replace UpgradeModal with UpgradePage
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                ),
                  child: const Text(
                  "Upgrade Now",
                  style: TextStyle(color: Colors.white),
                ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _listenCircles() {
    _firestore.collection('circles').snapshots().listen((snapshot) {
      setState(() {
        _allCircles = snapshot.docs
            .map((doc) {
              final data = doc.data();
              return {
                'id': doc.id,
                'title': data['title'],
                'desc': data['desc'],
                'members': data['membersCount'] ?? 0,
                'joined': (data['joinedUsers'] ?? []).contains(_uid),
                'tags': List<String>.from(data['tags'] ?? []),
                'type': data['type'] ?? 'public',
                'allowedUsers': List<String>.from(data['allowedUsers'] ?? []),
              };
            })
            .where((circle) {
              // Show public OR private allowed to me
              if (circle['type'] == 'public') return true;
              return (circle['allowedUsers'] as List).contains(_uid);
            })
            .toList();
        _filterCircles(_searchController.text);
      });
    });
  }

  Future<void> _createCircle(Map<String, dynamic> circleData) async {
    final docRef = _firestore.collection('circles').doc();
    await docRef.set({
      'title': circleData['title'],
      'desc': circleData['desc'],
      'membersCount': 0,
      'joinedUsers': [],
      'tags': circleData['tags'] ?? [],
      'type': circleData['type'] ?? 'public',
      'allowedUsers': circleData['allowedUsers'] ?? [],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  void _filterCircles(String text) {
    final query = text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCircles = List<Map<String, dynamic>>.from(_allCircles);
      } else {
        _filteredCircles = _allCircles.where((circle) {
          final title = circle['title'].toString().toLowerCase();
          final tags =
              (circle['tags'] as List<dynamic>?)
                  ?.map((t) => t.toString().toLowerCase())
                  .toList() ??
              [];
          return title.contains(query) || tags.any((t) => t.contains(query));
        }).toList();
      }
    });
  }

  Future<void> _toggleJoinById(String circleId) async {
    final circleRef = _firestore.collection('circles').doc(circleId);
    final snap = await circleRef.get();
    if (!snap.exists) return;

    final data = snap.data()!;
    final joinedUsers = List<String>.from(data['joinedUsers'] ?? []);
    final isJoined = joinedUsers.contains(_uid);

    if (isJoined) {
      joinedUsers.remove(_uid);
    } else {
      joinedUsers.add(_uid);
    }

    await circleRef.update({
      'joinedUsers': joinedUsers,
      'membersCount': joinedUsers.length,
    });

    // Also store in user's joined list
    final userRef = _firestore
        .collection('users')
        .doc(_uid)
        .collection('joinCircles')
        .doc(circleId);
    if (isJoined) {
      await userRef.delete();
    } else {
      await userRef.set({'joinedAt': FieldValue.serverTimestamp()});
    }
  }

  // void _toggleJoinById(int id) {
  //   final mainIndex = _allCircles.indexWhere((c) => c['id'] == id);
  //   if (mainIndex == -1) return;
  //   setState(() {
  //     _allCircles[mainIndex]['joined'] = !_allCircles[mainIndex]['joined'];
  //     // If joined becomes true, increment members; else decrement safely
  //     if (_allCircles[mainIndex]['joined']) {
  //       _allCircles[mainIndex]['members'] =
  //           (_allCircles[mainIndex]['members'] ?? 0) + 1;
  //     } else {
  //       final prev = _allCircles[mainIndex]['members'] ?? 1;
  //       _allCircles[mainIndex]['members'] = prev > 0 ? prev - 1 : 0;
  //     }
  //     // update filtered list to reflect change
  //     _filterCircles(_searchController.text);
  //   });
  // }

  Future<void> _confirmAndDelete(String circleId) async {
    final doc = await _firestore.collection('circles').doc(circleId).get();
    final title = doc['title'] ?? 'this circle';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Circle'),
        content: Text("Are you sure you want to delete '$title'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _firestore.collection('circles').doc(circleId).delete();
      // Remove from all users joinCircles subcollections
      final usersSnap = await _firestore.collection('users').get();
      for (var user in usersSnap.docs) {
        await _firestore
            .collection('users')
            .doc(user.id)
            .collection('joinCircles')
            .doc(circleId)
            .delete();
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Deleted '$title'.")));
    }
  }

  Stream<List<Map<String, dynamic>>> getMembers(String circleId) {
    return _firestore.collection('circles').doc(circleId).snapshots().asyncMap((
      doc,
    ) async {
      if (!doc.exists) return [];
      final joinedUsers = List<String>.from(doc['joinedUsers'] ?? []);
      final usersData = await Future.wait(
        joinedUsers.map((uid) async {
          final userDoc = await _firestore.collection('users').doc(uid).get();
          return {'uid': uid, 'name': userDoc['name'] ?? 'Unknown'};
        }),
      );
      return usersData;
    });
  }

  // Future<void> _confirmAndDelete(int id) async {
  //   final circle =
  //       _allCircles.firstWhere((element) => element['id'] == id, orElse: () => {});
  //   final title = circle['title'] ?? 'this circle';
  //   final confirm = await showDialog<bool>(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Delete Circle'),
  //       content: Text("Are you sure you want to delete '$title'?"),
  //       actions: [
  //         TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
  //         TextButton(
  //           onPressed: () => Navigator.pop(context, true),
  //           child: const Text('Delete', style: TextStyle(color: Colors.red)),
  //         ),
  //       ],
  //     ),
  //   );
  //   if (confirm == true) {
  //     setState(() {
  //       _allCircles.removeWhere((c) => c['id'] == id);
  //       _filterCircles(_searchController.text);
  //     });
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Deleted '$title'.")),
  //     );
  //   }
  // }

  // Helper to generate next id
  // int _nextId() {
  //   if (_allCircles.isEmpty) return 1;
  //   final maxId = _allCircles.map((c) => c['id'] as int).reduce((a, b) => a > b ? a : b);
  //   return maxId + 1;
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // extend behind appbar to get floating search feel
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Join a Circle",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 1.0,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade300,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.teal.shade100],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Floating glassy search bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 8,
                ),
                child: Material(
                  elevation: 4,
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterCircles,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search, color: Colors.blue),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _filterCircles('');
                                FocusScope.of(context).unfocus();
                              },
                            )
                          : null,
                      hintText: "Search circles or tags...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _filteredCircles.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_off,
                              size: 56,
                              color: Colors.black26,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No circles found',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        itemCount: _filteredCircles.length,
                        itemBuilder: (context, index) {
                          final circle = _filteredCircles[index];
                          // Use Dismissible to allow swipe-to-delete
                          return Dismissible(
                            key: ValueKey(circle['id']),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              color: Colors.redAccent,
                              child: const Icon(
                                Icons.delete_forever,
                                color: Colors.white,
                              ),
                            ),
                            confirmDismiss: (direction) async {
                              // Show confirmation
                              final should = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Circle'),
                                  content: Text("Delete '${circle['title']}'?"),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (should == true) {
                                _confirmAndDelete(circle['id'] as String);
                                return true;
                              }
                              return false;
                            },
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CircleProfilePage(
                                      circleId: circle['id'] as String,
                                    ),
                                  ),
                                );
                              },
                              child: Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 6,
                                shadowColor: Colors.blue.withOpacity(0.25),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white,
                                        Colors.teal.shade50,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          // Placeholder circle image/avatar
                                          Container(
                                            width: 56,
                                            height: 56,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.blue
                                                      .withOpacity(0.18),
                                                  blurRadius: 6,
                                                  offset: const Offset(2, 2),
                                                ),
                                              ],
                                            ),
                                            child: CircleAvatar(
                                              backgroundColor: Colors.white,
                                              child: Icon(
                                                Icons.group,
                                                color: Colors.blue,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  circle['title'],
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  circle['desc'],
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          // Joined chip
                                          if (circle['joined'] == true)
                                            Chip(
                                              label: const Text(
                                                'Joined',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                              backgroundColor:
                                                  Colors.blue.shade300,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: List<Widget>.from(
                                          (circle['tags'] as List<dynamic>?)
                                                  ?.map(
                                                    (tag) => Chip(
                                                      label: Text(
                                                        tag.toString(),
                                                      ),
                                                      avatar: const Icon(
                                                        Icons.label,
                                                        size: 16,
                                                        color: Colors.blue,
                                                      ),
                                                      backgroundColor:
                                                          Colors.teal.shade50,
                                                    ),
                                                  ) ??
                                              [],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.people,
                                                color: Colors.grey,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                "${circle['members']} Members",
                                                style: const TextStyle(
                                                  color: Colors.black54,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              // 🔒 Agar private circle hai aur user premium nahi hai
                                              if (circle['type'] == 'private' &&
                                                  !is_premium) ...[
                                                ElevatedButton.icon(
                                                  onPressed: _showUpgradeDialog,
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.grey,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            30,
                                                          ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 14,
                                                          vertical: 10,
                                                        ),
                                                  ),
                                                  icon: const Icon(
                                                    Icons.lock,
                                                    color: Colors.white,
                                                    size: 18,
                                                  ),
                                                  label: const Text(
                                                    "Premium Only",
                                                  ),
                                                ),
                                              ] else ...[
                                                // 🗑 Delete button
                                                IconButton(
                                                  onPressed: () =>
                                                      _confirmAndDelete(
                                                        circle['id'] as String,
                                                      ),
                                                  icon: const Icon(
                                                    Icons.delete_outline,
                                                    color: Colors.redAccent,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                // 👥 Join/Leave button
                                                AnimatedSwitcher(
                                                  duration: const Duration(
                                                    milliseconds: 300,
                                                  ),
                                                  transitionBuilder:
                                                      (child, anim) =>
                                                          ScaleTransition(
                                                            scale: anim,
                                                            child: child,
                                                          ),
                                                  child: ElevatedButton.icon(
                                                    key: ValueKey(
                                                      circle['joined'],
                                                    ),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          circle['joined']
                                                          ? Colors.redAccent
                                                          : Colors.blue,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              30,
                                                            ),
                                                      ),
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 14,
                                                            vertical: 10,
                                                          ),
                                                    ),
                                                    onPressed: () =>
                                                        _toggleJoinById(
                                                          circle['id']
                                                              as String,
                                                        ),
                                                    icon: Icon(
                                                      circle['joined']
                                                          ? Icons.logout
                                                          : Icons
                                                                .person_add_alt_1,
                                                      size: 18,
                                                    ),
                                                    label: Text(
                                                      circle['joined']
                                                          ? 'Leave'
                                                          : 'Join',
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // Navigate to create page and await returned new circle (Map) if any
          final result = await Navigator.push<Map<String, dynamic>>(
            context,
            MaterialPageRoute(builder: (_) => CreateCirclePage()),
          );

          if (result != null) {
            setState(() {
              _allCircles.add(result);
              // optional: show newly created at top
              _allCircles.sort(
                (a, b) => (b['id'] as int).compareTo(a['id'] as int),
              );
              _filterCircles(_searchController.text);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Circle '${result['title']}' created.")),
            );
          }
        },
        backgroundColor: Colors.blue.shade300,
        icon: const Icon(Icons.add),
        label: const Text("Create Circle"),
      ),
    );
  }
}

//................ CircleProfilePage ......................

class CircleProfilePage extends StatefulWidget {
  final String circleId;

  const CircleProfilePage({super.key, required this.circleId});

  @override
  State<CircleProfilePage> createState() => _CircleProfilePageState();
}

class _CircleProfilePageState extends State<CircleProfilePage> {
  final _firestore = FirebaseFirestore.instance;
  final _uid = FirebaseAuth.instance.currentUser!.uid;

  Map<String, dynamic>? circleData;
  List<String> memberIds = [];
  bool joined = false;

  @override
  void initState() {
    super.initState();
    _listenCircle();
  }

  void _listenCircle() {
    _firestore.collection('circles').doc(widget.circleId).snapshots().listen((
      doc,
    ) {
      if (!doc.exists) return;
      final data = doc.data()!;
      setState(() {
        circleData = data;
        memberIds = List<String>.from(data['joinedUsers'] ?? []);
        joined = memberIds.contains(_uid);
      });
    });
  }

  Future<void> _toggleJoin() async {
    final docRef = _firestore.collection('circles').doc(widget.circleId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;
      final data = snapshot.data()!;
      List<String> joinedUsers = List<String>.from(data['joinedUsers'] ?? []);

      if (joined) {
        // Leave
        joinedUsers.remove(_uid);
      } else {
        // Join
        joinedUsers.add(_uid);
      }

      transaction.update(docRef, {
        'joinedUsers': joinedUsers,
        'membersCount': joinedUsers.length,
      });
    });
  }

  void _showMembersList() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Members"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: memberIds.length,
            itemBuilder: (context, index) {
              final isAnonymous = circleData?['anonymousMembers'] == true;
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(
                  isAnonymous ? "Anonymous Member" : memberIds[index],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (circleData == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: Text(
          circleData!['title'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar with shadow
            Center(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.group, color: Colors.blue, size: 56),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade50, Colors.teal.shade100],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Description",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(circleData!['desc'] ?? ''),
                    const SizedBox(height: 12),
                    const Text(
                      "Tags",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: List<Widget>.from(
                        (circleData!['tags'] as List<dynamic>? ?? []).map(
                          (tag) => Chip(
                            avatar: const Icon(
                              Icons.label,
                              size: 16,
                              color: Colors.blue,
                            ),
                            label: Text(tag.toString()),
                            backgroundColor: Colors.teal.shade100,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.people, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(
                          "${memberIds.length} Members",
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                onPressed: () async {
                  await _toggleJoin();

                  // Show confirmation dialog
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: Row(
                        children: [
                          Icon(
                            joined ? Icons.logout : Icons.check_circle,
                            color: Colors.blue.shade300,
                          ),
                          const SizedBox(width: 10),
                          Text(joined ? 'Left' : 'Joined'),
                        ],
                      ),
                      content: Text(
                        joined
                            ? "You have left '${circleData!['title']}'."
                            : "You have joined '${circleData!['title']}'.",
                      ),
                      actions: [
                        Center(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade300,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text('OK'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: joined
                      ? Colors.redAccent
                      : Colors.blue.shade300,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                icon: Icon(joined ? Icons.logout : Icons.group_add_outlined),
                label: Text(joined ? 'Leave Circle' : 'Join Circle'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//......................... CreateCirclePage ..................

class CreateCirclePage extends StatefulWidget {
  const CreateCirclePage({super.key});

  @override
  State<CreateCirclePage> createState() => _CreateCirclePageState();
}

class _CreateCirclePageState extends State<CreateCirclePage> {
  // final _formKey = GlobalKey<FormState>();
  // final TextEditingController _nameCtrl = TextEditingController();
  // final TextEditingController _descCtrl = TextEditingController();
  // final TextEditingController _tagsCtrl = TextEditingController();
  // String _visibility = 'Public';
  // bool _autoJoin = true;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _tagsCtrl = TextEditingController();
  String _visibility = 'Public';
  bool _autoJoin = true;
  bool _loading = false;
  bool is_premium = false;

  @override
  void initState() {
    super.initState();
    _loadUserPlan();
  }

  Future<void> _loadUserPlan() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (snap.exists) {
        setState(() {
          is_premium = snap['is_premium'] ?? false;
        });
      }
    }
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Premium Feature 🔒"),
        content: const Text(
            "Joining private circles is a premium feature.\nUpgrade to premium to unlock this.",
          ),
          actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
            ElevatedButton(
            child: const Text("Upgrade"),
            onPressed: () {
              Navigator.pop(context);
              _showUpgradeModal(); // 👈 Show modal form
            },
          ),
        ],
      ),
    );
  }

  void _showUpgradeModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
     builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 400,
          child: Column(
              mainAxisSize: MainAxisSize.min,
            children: [
                Icon(Icons.workspace_premium, size: 64, color: Colors.amber),
                SizedBox(height: 12),
                Text(
                 "🌟 Upgrade to Premium",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                    "Get access to private groups and exclusive features by upgrading your plan.",
                    textAlign: TextAlign.center,
                  ),
                // 🔧 Replace below with your actual form/buttons
                 const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // close the current dialog first
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const UpgradeModal(), // replace UpgradeModal with UpgradePage
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                ),
                child: const Text(
                  "Upgrade Now",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  // void _submit() {
  //   if (!_formKey.currentState!.validate()) return;
  //   final title = _nameCtrl.text.trim();
  //   final desc = _descCtrl.text.trim();
  //   final tagsRaw = _tagsCtrl.text.trim();
  //   final tags = tagsRaw.isEmpty ? <String>[] : tagsRaw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  //   final newCircle = {
  //     'id': widget.initialId,
  //     'title': title,
  //     'desc': desc,
  //     'members': 1,
  //     'joined': _autoJoin,
  //     'tags': tags.isEmpty ? ['General'] : tags,
  //     'visibility': _visibility,
  //   };

  //   // Return created circle to previous page
  //   Navigator.pop(context, newCircle);
  // }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("User not logged in");

      final title = _nameCtrl.text.trim();
      final desc = _descCtrl.text.trim();
      final tagsRaw = _tagsCtrl.text.trim();
      final tags = tagsRaw.isEmpty
          ? <String>[]
          : tagsRaw
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList();

      final circleData = {
        'title': title,
        'desc': desc,
        'tags': tags.isEmpty ? ['General'] : tags,
        'visibility': _visibility,
        'createdBy': user.uid,
        'members': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'joinedUsers': _autoJoin ? [user.uid] : [],
      };

      // Create circle in 'circles' collection
      final docRef = await FirebaseFirestore.instance
          .collection('circles')
          .add(circleData);

      // If auto join is enabled, add to user's joinedCircles
      if (_autoJoin) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('joinedCircles')
            .doc(docRef.id)
            .set({
              'title': title,
              'desc': desc,
              'tags': circleData['tags'],
              'visibility': _visibility,
              'joinedAt': FieldValue.serverTimestamp(),
            });

        // Increase member count
        await docRef.update({'members': FieldValue.increment(1)});
      }

      Navigator.pop(context, {
        'id': docRef.id,
        ...circleData,
        'members': _autoJoin ? 1 : 0,
        'joined': _autoJoin,
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error creating circle: ${e.toString()}")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Create a Circle",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 1.0,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Circle Name',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  hintText: 'Enter circle name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a circle name'
                    : null,
              ),
              const SizedBox(height: 16),
              const Text(
                'Description',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Write something about this circle...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tags (comma separated)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _tagsCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g. Study, Pomodoro',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Visibility',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _visibility,
                items: const [
                  DropdownMenuItem(value: 'Public', child: Text('Public')),
                  DropdownMenuItem(value: 'Private', child: Text('Private')),
                ],
                onChanged: (v) {
                  if (v == 'Private' && !is_premium) {
                    // Non-premium trying private → show upgrade dialog
                    _showUpgradeDialog();
                    return; // Don't change
                  }
                  setState(() => _visibility = v ?? 'Public');
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: _autoJoin,
                    onChanged: (v) => setState(() => _autoJoin = v ?? true),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Automatically join this circle after creation',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _submit,
                  icon: _loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.add),
                  label: Text(_loading ? 'Creating...' : 'Create Circle'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade300,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//....................AnonymousChatRoom.......................

class AnonymousChatRoom extends StatefulWidget {
  const AnonymousChatRoom({super.key});

  @override
  State<AnonymousChatRoom> createState() => _AnonymousChatRoomState();
}

class _AnonymousChatRoomState extends State<AnonymousChatRoom> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showEmojiPicker = false;
  bool _isTyping = false;
  bool _isOnline = true;
  String? _replyText;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? currentUser;
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  String? _activeConversationId;
  List<Map<String, dynamic>> _conversations = [];

  bool _chatWithAI = false; // false = group mode, true = AI mode

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool is_premium = false;
  int _aiDailyCount = 0;
  final int _aiDailyLimit = 5;

  Future<void> saveMessage(String userId, Map<String, dynamic> message) async {
    await _firestore
        .collection('chats')
        .doc(userId)
        .collection('messages')
        .add(message);
  }

  Stream<QuerySnapshot> getMessagesStream(
    String userId, {
    String? conversationId,
  }) {
   if (_chatWithAI) {
    return _firestore
        .collection('chats')
        .doc(userId)
        .collection('conversations')
        .doc(_activeConversationId ?? 'default')
        .collection('messages')
        .orderBy('timestamp')
        .snapshots();
  } else {
      // Group chat (global)
      return _firestore
        .collection('anonChatRooms')
        .doc('globalRoom')
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }
}

  Future<void> _createNewChat({bool isAI = false}) async {
  if (_userId == null) return;

  // 1. Create in Firestore
  final doc = await _firestore
      .collection('chats')
      .doc(_userId)
      .collection('conversations')
      .add({
    'createdAt': FieldValue.serverTimestamp(),
    'title': isAI ? 'AI Chat' : 'New Chat',
    'isAI': isAI,
  });

  final data = doc;

  // 2. Add locally for UI
  setState(() {
    _conversations.add({
      'id': doc.id,
      'name': isAI ? 'AI Chat' : 'New Chat',
      'isAI': isAI,
    });
    _activeConversationId = doc.id;
  });
}


  List<Map<String, dynamic>> messages = [];
  static const _storageKey = 'anon_chat_messages';
  String? _userId;

  final List<Map<String, String>> aiCharacters = [
    {"name": "Alex", "style": "Friendly and casual, loves to chat."},
    {
      "name": "Riley",
      "style": "Thoughtful and deep, gives reflective answers.",
    },
    {"name": "Sam", "style": "Funny and sarcastic, makes jokes."},
    {"name": "Jordan", "style": "Supportive and caring, like a therapist."},
  ];

  Map<String, String> getRandomCharacter() {
    final rnd = Random();
    return aiCharacters[rnd.nextInt(aiCharacters.length)];
  }

  @override
  void initState() {
    super.initState();
    _loadAIDailyUsage();
     _initUser();
      if (_chatWithAI && _userId != null) _loadAIDailyUsage();
      _loadConversations();
    _scrollController.addListener(_onScroll);
    currentUser = _auth.currentUser; // check login
  }

  Future<Map<String, dynamic>> getUserPlan(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    final data = doc.data() ?? {};

    final plan = data['plan_type'] ?? 'free_trial'; // free / premium
    final isPremium = data['is_premium'] ?? false;
    final dailyCount = data['aiDailyCount'] ?? 0;
    final lastDate = (data['aiLastDate'] as Timestamp?)?.toDate();

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    // Reset count if a new day
    int count = dailyCount;
    if (lastDate == null || lastDate.isBefore(todayDate)) {
      count = 0;
    }

    return {"plan_type": plan, "count": count};
  }

  Future<void> updateAIDailyCount(String userId, int count) async {
    await _firestore.collection('users').doc(userId).set({
      'aiDailyCount': count,
      'aiLastDate': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _loadAIDailyUsage() async {
    if (!_chatWithAI || _userId == null) return;
  final userPlan = await getUserPlan(_userId!);
  setState(() => _aiDailyCount = userPlan['count']);
  }

  Future<void> _loadConversations() async {
  if (_userId == null) return;
  final snapshot = await _firestore
      .collection('chats')
      .doc(_userId)
      .collection('conversations')
      .orderBy('createdAt', descending: true)
      .get();

  final convs = snapshot.docs.map((d) {
    final data = d.data();
    return {
      'id': d.id,
      'name': data['title'] ?? 'New Chat',
      'isAI': data['isAI'] ?? false,
    };
  }).toList();

  setState(() => _conversations = convs);
}

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (_userId == null) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      // App in background → set offline and lastSeen
      await _firestore.collection('users').doc(_userId).set({
        'isOnline': false,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } else if (state == AppLifecycleState.resumed) {
      // App active → set online
      await _firestore.collection('users').doc(_userId).set({
        'isOnline': true,
      }, SetOptions(merge: true));
    }
  }

  String getChatRoomId(String uid1, String uid2) {
    final users = [uid1, uid2]..sort();
    return users.join("_");
  }

  Future<void> _initUser() async {
    _userId = await getAnonymousId();
    // Set online initially
    _updateOnlineStatus(true);
    // await _firestore.collection('users').doc(_userId).set({
    //   'isOnline': true,
    // }, SetOptions(merge: true));
    // setState(() {});
  }

  Future<String> getAnonymousId() async {
    final prefs = await SharedPreferences.getInstance();
    String? anonId = prefs.getString('anonymous_id');

    if (anonId == null) {
      final random = Random();
      const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      anonId =
          'anon_${List.generate(6, (_) => chars[random.nextInt(chars.length)]).join()}';
      await prefs.setString('anonymous_id', anonId);
    }
    return anonId;
  }
  
  static const String openRouterApiKey =
      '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';
  static const String openRouterUrl =
      'https://openrouter.ai/api/v1/chat/completions';

  Future<Map<String, String>> getAIReply(String message) async {
    // const apiKey = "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";
    // final uri = Uri.parse("https://openrouter.ai/api/v1/chat/completions");

    final character = getRandomCharacter();
    final name = character['name']!;
    final style = character['style']!;
    final initial = name.substring(0, 1);

    final uri = Uri.parse(openRouterUrl);

    final payload = {
      "model": "openai/gpt-3.5-turbo",
      "messages": [
        {
          "role": "system",
          "content":
              "You are a real person in a chatroom. $style. Speak naturally and casually, like a real user. Keep replies short (1-3 sentences). Do not show your name in the reply.",
        },
        {"role": "user", "content": message},
      ],
      // optional: controllable params
      // "max_tokens": 120
    };

    final res = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $openRouterApiKey',
      },
      body: jsonEncode(payload),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      String reply = '';
      try {
        reply = data['choices'][0]['message']['content'] ?? '';
      } catch (_) {
        reply = data.toString();
      }

      return {"fullText": reply.trim(), "initial": initial};
    } else {
      throw Exception('AI error: ${res.statusCode} ${res.body}');
    }
  }

  Future<void> _sendMessage(String userId) async {
    if (_msgController.text.trim().isEmpty) return;

    if (_chatWithAI) {
      final userPlan = await getUserPlan(userId);

      if (userPlan['plan'] != 'premium' && userPlan['count'] >= _aiDailyLimit) {
    setState(() => _aiDailyCount = _aiDailyLimit);
    _showAIUpgradeDialog();
    return;
  }

      final newCount = userPlan['count'] + 1;
       await updateAIDailyCount(userId, newCount);

  // 🔹 make sure badge updates immediately
  setState(() {
    _aiDailyCount = newCount;
  });
}

    // 🔹 existing send logic
    final text = _msgController.text.trim();
    _msgController.clear();

    final now = TimeOfDay.now().format(context);
    DocumentReference newDocRef;

    if (_chatWithAI) {
      // 🔹 AI Chat (private to this user)
      newDocRef = _firestore
          .collection('chats')
          .doc(userId)
          .collection('conversations')
          .doc(_activeConversationId ?? 'default')
          .collection('messages')
          .doc();
    } else {
      // 🔹 Anonymous Group Chat
      newDocRef = _firestore
          .collection('anonChatRooms')
          .doc('globalRoom')
          .collection('messages')
          .doc();
    }

    final msg = {
      'text': text,
      'isMe': true,
      'senderId': userId,
      'time': now,
      'avatar': _getAvatar(userId),
      'status': 'sent',
      'timestamp': FieldValue.serverTimestamp(),
      'reactions': <String, int>{},
    };

    await newDocRef.set(msg);

    _scrollToBottom();

    // AI reply (only when in AI mode)
    if (_chatWithAI) {
      try {
        await Future.delayed(const Duration(milliseconds: 600));
        final ai = await getAIReply(text);
        final aiDoc = _firestore
            .collection('chats')
            .doc(userId)
            .collection('conversations')
            .doc(_activeConversationId ?? 'default')
            .collection('messages')
            .doc();

        await aiDoc.set({
          'text': ai['fullText'],
          'isMe': false,
          'time': TimeOfDay.now().format(context),
          'avatar': ai['initial'],
          'status': 'delivered',
          'timestamp': FieldValue.serverTimestamp(),
          'reactions': <String, int>{},
        });
         _scrollToBottom();

        await newDocRef.update({'status': 'seen'});
        // _scrollToBottom();
      } catch (e) {
        final errDoc = _firestore
            .collection('chats')
            .doc(userId)
            .collection('messages')
            .doc();
        await errDoc.set({
          'text': 'System: failed to get AI reply',
          'isMe': false,
          'time': now,
          'avatar': 'S',
          'status': 'delivered',
          'timestamp': FieldValue.serverTimestamp(),
          'reactions': <String, int>{},
        });
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Show upgrade dialog specifically for AI chat
  void _showAIUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Premium Feature"),
          content: const Text(
            "You've reached your daily AI chat limit (5 messages/day).\nUpgrade to Premium to unlock unlimited AI chats.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showAIUpgradeModal(); // show bottomsheet/modal for AI upgrade
              },
              child: const Text("Upgrade"),
            ),
          ],
        );
      },
    );
  }

  // Bottom sheet/modal for AI upgrade
  void _showAIUpgradeModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (cotext) {
        return SizedBox(
          height: 400,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.smart_toy, size: 64, color: Colors.blueAccent),
                const SizedBox(height: 12),
                const Text(
                  "Upgrade to Premium",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    "Get unlimited access to AI chat and other exclusive features by upgrading your plan.",
                    textAlign: TextAlign.center,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // close the current dialog first
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const UpgradeModal(), // replace UpgradeModal with UpgradePage
                      ),
                    );
                  },
                  child: const Text("Upgrade Now"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final cur = _scrollController.position.pixels;
    if (max - cur <= 60) {
      // find messages that are 'delivered' and mark 'seen' for local user
      // NOTE: this updates ALL delivered messages to seen for this chat.
      getAnonymousId().then((userId) async {
        final q = await _firestore
            .collection('chats')
            .doc(userId)
            .collection('messages')
            .where('status', isEqualTo: 'delivered')
            .get();
        for (var doc in q.docs) {
          await doc.reference.update({'status': 'seen'});
        }
      });
    }
  }

  Future<void> _addReaction(
    String chatId,
    String messageDocId,
    String emoji,
  ) async {
    final ref = _chatWithAI
        ? _firestore
              .collection('chats')
              .doc(chatId)
              .collection('messages')
              .doc(messageDocId)
        : _firestore
              .collection('anonChatRooms')
              .doc('globalRoom')
              .collection('messages')
              .doc(messageDocId);

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;
      final data = snap.data()!;
      final reactions = Map<String, dynamic>.from(data['reactions'] ?? {});
      final cur = (reactions[emoji] ?? 0) as int;

      reactions[emoji] = cur + 1;
      tx.update(ref, {'reactions': reactions});
    });
  }

  Future<void> _deleteMessage(String chatId, String messageDocId) async {
    final ref = _chatWithAI
        ? _firestore
              .collection('chats')
              .doc(chatId)
              .collection('messages')
              .doc(messageDocId)
        : _firestore
              .collection('anonChatRooms')
              .doc('globalRoom')
              .collection('messages')
              .doc(messageDocId);

    await ref.delete();
  }

  Future<void> _editMessage(
    String chatId,
    String messageDocId,
    String currentText,
  ) async {
    _msgController.text = currentText;
    await _deleteMessage(chatId, messageDocId);
    FocusScope.of(context).requestFocus(FocusNode());
  }

  String _getAvatar(String userId) {
    if (_chatWithAI) return "🤖"; // AI bot
    return userId.substring(0, 1).toUpperCase(); // first letter of UID
  }

  String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return '${diff.inDays} d ago';
  }

  Future<void> _updateOnlineStatus(bool online) async {
    final userId = await getAnonymousId();
    await _firestore.collection('users').doc(userId).set({
      'isOnline': online,
      if (!online) 'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    setState(() => _isOnline = online);
  }

  Future<void> _toggleOnlineStatus() async {
    if (_userId == null) return;
    final newStatus = !_isOnline;
    await _firestore.collection('users').doc(_userId).set({
      'isOnline': newStatus,
      if (!newStatus) 'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    setState(() => _isOnline = newStatus);
  }

  Future<void> setTypingStatus(
    String chatId,
    String userId,
    bool isTyping,
  ) async {
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('typingStatus')
        .doc(userId)
        .set({'isTyping': isTyping});
  }

  // Future<void> _loadMessages() async {
  //   final userId = "demoUser123"; // Replace with FirebaseAuth UID
  //   final loaded = await loadMessages(userId);
  //   setState(() {
  //     messages = loaded;
  //   });
  // }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
      _updateOnlineStatus(false);
    super.dispose();
  }

  // Load messages from SharedPreferences
  // Future<void> _loadMessages() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final raw = prefs.getString(_storageKey);
  //   if (raw != null) {
  //     try {
  //       final list = jsonDecode(raw) as List<dynamic>;
  //       setState(() {
  //         messages = list.cast<Map<String, dynamic>>();
  //       });
  //     } catch (e) {
  //       // ignore parse error
  //     }
  //   } else {
  //     // initial demo messages if none saved
  //     setState(() {
  //       messages = [
  //         {
  //           "text": "Hey there 👋",
  //           "isMe": false,
  //           "time": "10:20 AM",
  //           "reactions": {"❤️": 1, "👍": 2},
  //           "avatar": "A",
  //           "status": "delivered"
  //         },
  //         {
  //           "text": "Hello! How are you?",
  //           "isMe": true,
  //           "time": "10:21 AM",
  //           "reactions": {"❤️": 0, "👍": 1},
  //           "avatar": "S",
  //           "status": "sent"
  //         },
  //       ];
  //     });
  //     _saveMessages();
  //   }
  // }

  // Future<void> _saveMessages() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.setString(_storageKey, jsonEncode(messages));
  // }

  // void _onScroll() {
  //   // If user is at bottom (or near bottom), mark delivered -> seen for messages
  //   if (!_scrollController.hasClients) return;
  //   final max = _scrollController.position.maxScrollExtent;
  //   final cur = _scrollController.position.pixels;
  //   if (max - cur <= 60) {
  //     bool changed = false;
  //     for (var m in messages) {
  //       if (m['status'] == 'delivered') {
  //         m['status'] = 'seen';
  //         changed = true;
  //       }
  //     }
  //     if (changed) {
  //       _saveMessages();
  //       setState(() {});
  //     }
  //   }
  // }

  // void _addReaction(int index, String emoji) {
  //   setState(() {
  //     final map = messages[index]["reactions"] as Map<String, dynamic>? ?? {};
  //     map[emoji] = (map[emoji] ?? 0) + 1;
  //     messages[index]["reactions"] = map;
  //   });
  //   _saveMessages();
  // }

  // void _sendMessage() {
  //   final text = _msgController.text.trim();
  //   if (text.isEmpty) return;
  //   final msg = {
  //     "text": text,
  //     "isMe": true,
  //     "time": TimeOfDay.now().format(context),
  //     "reactions": {"❤️": 0, "👍": 0},
  //     "avatar": "S",
  //     "status": "sent" // start as sent
  //   };
  //   setState(() {
  //     messages.add(msg);
  //     _msgController.clear();
  //     _replyText = null;
  //     _isTyping = false;
  //   });
  //   _saveMessages();
  //   _scrollToBottom();
  //   _simulateDelivery(messages.length - 1);
  // }

  // void _simulateDelivery(int index) {
  //   // after 2s set to delivered, after another 1s set to seen if at bottom
  //   Future.delayed(const Duration(seconds: 2), () {
  //     if (index < 0 || index >= messages.length) return;
  //     setState(() {
  //       messages[index]['status'] = 'delivered';
  //     });
  //     _saveMessages();
  //     // If user is at bottom, mark seen quickly
  //     final atBottom = _scrollController.hasClients &&
  //         (_scrollController.position.maxScrollExtent -
  //                 _scrollController.position.pixels <=
  //             60);
  //     if (atBottom) {
  //       Future.delayed(const Duration(milliseconds: 500), () {
  //         if (index < messages.length &&
  //             messages[index]['status'] == 'delivered') {
  //           setState(() {
  //             messages[index]['status'] = 'seen';
  //           });
  //           _saveMessages();
  //         }
  //       });
  //     }
  //   });
  // }

  // void _scrollToBottom() {
  //   Future.delayed(const Duration(milliseconds: 120), () {
  //     if (_scrollController.hasClients) {
  //       _scrollController.animateTo(
  //         _scrollController.position.maxScrollExtent + 80,
  //         duration: const Duration(milliseconds: 300),
  //         curve: Curves.easeOut,
  //       );
  //     }
  //   });
  // }

  // // cycle status for demo (sent -> delivered -> seen)
  // void _cycleStatus(int index) {
  //   setState(() {
  //     final s = messages[index]['status'] as String? ?? 'sent';
  //     messages[index]['status'] =
  //         s == 'sent' ? 'delivered' : (s == 'delivered' ? 'seen' : 'sent');
  //   });
  //   _saveMessages();
  // }

  // Widget _statusIcon(String status) {
  //   if (status == "sent") {
  //     return const Icon(Icons.check, size: 14, color: Colors.white70);
  //   } else if (status == "delivered") {
  //     return Row(
  //       mainAxisSize: MainAxisSize.min,
  //       children: const [
  //         Icon(Icons.check, size: 14, color: Colors.white70),
  //         SizedBox(width: 2),
  //         Icon(Icons.check, size: 14, color: Colors.white70),
  //       ],
  //     );
  //   } else if (status == "seen") {
  //     return Row(
  //       mainAxisSize: MainAxisSize.min,
  //       children: const [
  //         Icon(Icons.check, size: 14, color: Colors.blue),
  //         SizedBox(width: 2),
  //         Icon(Icons.check, size: 14, color: Colors.blue),
  //       ],
  //     );
  //   } else {
  //     return const SizedBox.shrink();
  //   }
  // }

  Widget _statusIcon(String status) {
    if (status == 'sent') {
      return const Icon(Icons.check, size: 14, color: Colors.white70);
    } else if (status == 'delivered') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.check, size: 14, color: Colors.white70),
          SizedBox(width: 2),
          Icon(Icons.check, size: 14, color: Colors.white70),
        ],
      );
    } else if (status == 'seen') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.check, size: 14, color: Colors.blue),
          SizedBox(width: 2),
          Icon(Icons.check, size: 14, color: Colors.blue),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  // delete message locally
  // void _deleteMessage(int index) {
  //   setState(() {
  //     messages.removeAt(index);
  //   });
  //   _saveMessages();
  //   Navigator.pop(context);
  // }

  // edit message (only for 'me' messages)
  // void _editMessage(int index) {
  //   Navigator.pop(context);
  //   final current = messages[index]['text'] as String? ?? '';
  //   _msgController.text = current;
  //   // remove old message and let user re-send (simple flow)
  //   setState(() {
  //     messages.removeAt(index);
  //   });
  //   _saveMessages();
  //   FocusScope.of(context).requestFocus(FocusNode());
  // }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: getAnonymousId(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final userId = snap.data!;

        _userId = snap.data; // make sure _userId is set

        return Scaffold(
          appBar: AppBar(
            title: Text(_chatWithAI ? "Chat with AI" : "Anonymous Group Chat"),
                bottom: _chatWithAI
      ? PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: StreamBuilder(
            stream: _firestore
                .collection('chats')
                .doc(_userId)
                .collection('conversations')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox();
              final conversations = snapshot.data!.docs;
              return DropdownButton<String>(
                value: _activeConversationId,
                hint: const Text("Select Chat"),
                items: conversations.map((doc) {
                  return DropdownMenuItem(
                    value: doc.id,
                    child: Text(doc['title'] ?? "Chat"),
                  );
                }).toList(),
                onChanged: (id) {
                  setState(() => _activeConversationId = id);
                },
              );
            },
          ),
        )
      : null,
            backgroundColor: Colors.blue.shade300,
            actions: [
              IconButton(
                tooltip: 'Toggle Online',
                icon: Icon(_isOnline ? Icons.toggle_on : Icons.toggle_off),
                onPressed: () async {
                  await _toggleOnlineStatus(); // toggles properly with lastSeen
                },
              ),
              IconButton(
                tooltip: 'New Chat',
                // tooltip: 'Switch Chat Mode',
                // icon: Icon(_chatWithAI ? Icons.android : Icons.group),
                icon: const Icon(Icons.add_comment),
                // onPressed: () {
                onPressed: () async {
                  final newId =  await _createNewChat(isAI: _chatWithAI);
                  // setState(() => _activeConversationId = newId);
                },
              ),
              //     setState(() => _chatWithAI = !_chatWithAI);
              //   },
              // ),
              // 🔹 Popup menu for Chat Mode + Clear
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'switch') {
                    setState(() => _chatWithAI = !_chatWithAI);
                  } else if (value == 'clear') {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Clear chat?'),
                        content: const Text(
                          'This will remove all local messages.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Clear'),
                          ),
                        ],
                      ),
                    );
                    if (ok ?? false) {
                      final q = await _firestore
                          .collection('chats')
                          .doc(_userId)
                          .collection('messages')
                          .get();
                      for (var d in q.docs) {
                        await d.reference.delete();
                      }
                    }
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'switch',
                    child: Row(
                      children: [
                        Icon(
                          _chatWithAI ? Icons.group : Icons.android,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(_chatWithAI ? "Switch to Group" : "Switch to AI"),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'clear',
                    child: Row(
                      children: [
                        Icon(Icons.delete_forever, size: 20),
                        SizedBox(width: 8),
                        Text("Clear local chat"),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade50, Colors.teal.shade100],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),

            child: Column(
              children: [
                // Messages
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: getMessagesStream(userId),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final docs = snapshot.data!.docs;
                      if (docs.isEmpty) {
                        return const Center(
                          child: Text('No messages yet. Say hi!'),
                        );
                      }

                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(10),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final msg = (doc.data() as Map<String, dynamic>)
                            ..['__id'] = doc.id;

                          // 🔹 Fix: isMe ko humesha current userId ke basis pe decide karo
                          final isMe = msg['senderId'] == _userId;

                          final reactions = Map<String, int>.from(
                            msg['reactions'] ?? {},
                          );
                          return _buildMessageBubble(
                            msg,
                            isMe,
                            userId,
                            doc.id,
                            index,
                            reactions,
                          );
                        },
                      );
                    },
                  ),
                ),

                // Typing indicator
                StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('chats')
                      .doc(userId) // 🔹 chatId ya groupId use karo yahan
                      .collection('typingStatus')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox.shrink();

                    final docs = snapshot.data!.docs;
                    final someoneTyping = docs.any(
                      (doc) =>
                          doc.id != _currentUser!.uid &&
                          doc['isTyping'] == true,
                    );

                    if (someoneTyping) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Someone is typing...',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                // Reply preview
                if (_replyText != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.grey.shade300,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Replying to: $_replyText',
                            style: const TextStyle(fontStyle: FontStyle.italic),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _replyText = null),
                        ),
                      ],
                    ),
                  ),

                // Emoji picker
                if (_showEmojiPicker)
                  SizedBox(
                    height: 250,
                    child: EmojiPicker(
                      onEmojiSelected: (category, emoji) {
                        _msgController.text += emoji.emoji;
                        setState(
                          () => _isTyping = _msgController.text.isNotEmpty,
                        );
                      },
                    ),
                  ),

                // 🔹 AI usage badge
                if (_chatWithAI)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _aiDailyCount >= _aiDailyLimit
                              ? Colors.redAccent
                              : Colors.blue.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$_aiDailyCount/$_aiDailyLimit AI messages used today',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Input field
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  color: Colors.grey.shade100.withOpacity(0.9),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.emoji_emotions_outlined),
                        onPressed: () {
                          setState(() {
                            _showEmojiPicker = !_showEmojiPicker;
                            if (_showEmojiPicker) {
                              FocusScope.of(context).unfocus();
                            }
                          });
                        },
                      ),
                      Expanded(
                        child: TextField(
                          controller: _msgController,
                          decoration: const InputDecoration(
                            hintText: 'Type a message...',
                            border: InputBorder.none,
                          ),
                          onChanged: (value) {
                            final isTyping = value.trim().isNotEmpty;
                            setTypingStatus(
                              userId,
                              _currentUser!.uid,
                              isTyping,
                            );
                          },
                          onTap: () {
                            if (_showEmojiPicker) {
                              setState(() => _showEmojiPicker = false);
                            }
                          },
                          onSubmitted: (_) {
                            FocusScope.of(context).unfocus();
                            setTypingStatus(userId, _currentUser!.uid, false);
                            _sendMessage(userId);
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () => _sendMessage(userId),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Message bubble
  // Align(
  //   alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
  //   child: GestureDetector(
  //     onLongPress: () => _showMessageOptions(context, userId, m['__id'], m, isMe),
  //     onTap: () => _cycleStatus(index),
  //     onHorizontalDragEnd: (details) {
  //       if (details.primaryVelocity != null && details.primaryVelocity! > 0 && !isMe) {
  //         setState(() => _replyText = msg['text'] as String?);
  //       }
  //     },
  //     child: Container(
  //                         margin: const EdgeInsets.symmetric(vertical: 6),
  //       child: Row(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           if (!isMe)
  //             CircleAvatar(
  //               radius: 16,
  //               backgroundColor: Colors.primaries[index % Colors.primaries.length].shade300,
  //               child: Text(msg['avatar'] ?? 'A', style: const TextStyle(color: Colors.white)),
  //             ),
  //           if (!isMe) const SizedBox(width: 8),
  //           Flexible(
  //             child: Column(
  //               crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
  //               children: [
  //                 Container(
  //                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //                   decoration: BoxDecoration(
  //                     gradient: isMe
  //                         ? const LinearGradient(colors: [Color(0xFF90CAF9), Color(0xFF80CBC4)])
  //                         : const LinearGradient(colors: [Color(0xFFF3F3F3), Color(0xFFE8E8E8)]),
  //                     borderRadius: BorderRadius.only(
  //                       topLeft: const Radius.circular(12),
  //                       topRight: const Radius.circular(12),
  //                       bottomLeft: isMe ? const Radius.circular(12) : const Radius.circular(0),
  //                       bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(12),
  //                     ),
  //                     boxShadow: [
  //                       BoxShadow(
  //                         color: Colors.black.withOpacity(0.03),
  //                         blurRadius: 4,
  //                         offset: const Offset(0, 2),
  //                       )
  //                     ],
  //                   ),
  //                   child: Column(
  //                     crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
  //                     children: [
  //                       Text(
  //                         msg['text'] ?? '',
  //                         style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 15),
  //                       ),
  //                       const SizedBox(height: 6),
  //                       Row(
  //                         mainAxisSize: MainAxisSize.min,
  //                         children: [
  //                           Text(
  //                             msg['time'] ?? '',
  //                             style: TextStyle(fontSize: 11, color: isMe ? Colors.white70 : Colors.black54),
  //                           ),
  //                           if (isMe) const SizedBox(width: 6),
  //                           if (isMe) _statusIcon(msg['status'] as String? ?? ''),
  //                         ],
  //                       ),
  //                       if (reactions.values.any((v) => v > 0))
  //                         Padding(
  //                           padding: const EdgeInsets.only(top: 6),
  //                           child: Wrap(
  //                             spacing: 4,
  //                             children: reactions.entries
  //                                 .where((e) => e.value > 0)
  //                                 .map((e) => Container(
  //                                       padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
  //                                       decoration: BoxDecoration(
  //                                         color: Colors.white,
  //                                         borderRadius: BorderRadius.circular(12),
  //                                       ),
  //                                       child: Text("${e.key} ${e.value}"),
  //                                     ))
  //                                 .toList(),
  //                           ),
  //                         ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           if (isMe) const SizedBox(width: 8),
  //           if (isMe)
  //             CircleAvatar(
  //               radius: 16,
  //               backgroundColor: Colors.blue.shade300,
  //               child: Text(msg['avatar'] ?? 'S', style: const TextStyle(color: Colors.white)),
  //             ),
  //         ],
  //       ),
  //     ),
  //   ),
  // ),

  void _showMessageOptions(
    BuildContext context,
    String chatId,
    String docId,
    Map<String, dynamic> msg,
    bool isMe,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.reply),
            title: const Text('Reply'),
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _replyText = msg['text'] as String?;
              });
            },
          ),
          if (isMe)
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _editMessage(chatId, docId, msg['text'] ?? '');
              },
            ),
          if (isMe)
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete'),
              onTap: () async {
                Navigator.pop(context);
                await _deleteMessage(chatId, docId);
              },
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('React ❤️'),
            onTap: () async {
              Navigator.pop(context);
              await _addReaction(chatId, docId, '❤️');
            },
          ),
          ListTile(
            leading: const Icon(Icons.thumb_up),
            title: const Text('React 👍'),
            onTap: () async {
              Navigator.pop(context);
              await _addReaction(chatId, docId, '👍');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
    Map<String, dynamic> msg,
    bool isMe,
    String chatId,
    String docId,
    int index,
    Map<String, int> reactions,
  ) {
    //  final bool isMe = msg['senderId'] == _userId;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () =>
            _showMessageOptions(context, chatId, docId, msg, isMe),
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity != null &&
              details.primaryVelocity! > 0 &&
              !isMe) {
            setState(() => _replyText = msg['text'] as String?);
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isMe)
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors
                      .primaries[index % Colors.primaries.length]
                      .shade300,
                  child: Text(
                    msg['initial'] ?? 'A',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              if (!isMe) const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: isMe
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: isMe
                            ? const LinearGradient(
                                colors: [Color(0xFF90CAF9), Color(0xFF80CBC4)],
                              )
                            : const LinearGradient(
                                colors: [Color(0xFFF3F3F3), Color(0xFFE8E8E8)],
                              ),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(12),
                          topRight: const Radius.circular(12),
                          bottomLeft: isMe
                              ? const Radius.circular(12)
                              : const Radius.circular(0),
                          bottomRight: isMe
                              ? const Radius.circular(0)
                              : const Radius.circular(12),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: isMe
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg['text'] ?? '',
                            style: TextStyle(
                              color: isMe ? Colors.white : Colors.black87,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                msg['time'] ?? '',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isMe ? Colors.white70 : Colors.black54,
                                ),
                              ),
                              if (isMe) const SizedBox(width: 6),
                              if (isMe)
                                _statusIcon(msg['status'] as String? ?? ''),
                            ],
                          ),
                          if (reactions.values.any((v) => v > 0))
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Wrap(
                                spacing: 4,
                                children: reactions.entries
                                    .where((e) => e.value > 0)
                                    .map(
                                      (e) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text("${e.key} ${e.value}"),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isMe) const SizedBox(width: 8),
              if (isMe)
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.blue.shade300,
                  child: Text(
                    msg['avatar'] ?? 'U',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// BuddyMatchPage
/// Single-file demo of swipe / match functionality without external packages.
/// Copy this file into your Flutter project and push a route to BuddyMatchPage().

class BuddyMatchApp extends StatelessWidget {
  const BuddyMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BuddyMatch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      home: const BuddyMatchFlow(),
    );
  }
}

class BuddyMatchFlow extends StatefulWidget {
  const BuddyMatchFlow({super.key});

  @override
  State<BuddyMatchFlow> createState() => _BuddyMatchFlowState();
}

class _BuddyMatchFlowState extends State<BuddyMatchFlow>
    with SingleTickerProviderStateMixin {
  // Demo profiles
  // final List<Map<String, dynamic>> _profiles = [
  //   {
  //     'id': 'u1',
  //     'name': 'Amina',
  //     'age': 24,
  //     'bio': 'Loves hiking, coffee & indie movies.',
  //     'distance': 2,
  //     'image':
  //         'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg',
  //     'likedMe': false,
  //   },
  //   {
  //     'id': 'u2',
  //     'name': 'Sara',
  //     'age': 22,
  //     'bio': 'Bookworm. Weekend baker.',
  //     'distance': 5,
  //     'image':
  //         'https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg',
  //     'likedMe': true,
  //   },
  //   {
  //     'id': 'u3',
  //     'name': 'Nida',
  //     'age': 27,
  //     'bio': 'Tech enthusiast and traveler.',
  //     'distance': 8,
  //     'image':
  //         'https://images.pexels.com/photos/220453/pexels-photo-220453.jpeg',
  //     'likedMe': false,
  //   },
  //   {
  //     'id': 'u4',
  //     'name': 'Zara',
  //     'age': 25,
  //     'bio': 'Yoga & nature lover.',
  //     'distance': 3,
  //     'image':
  //         'https://images.pexels.com/photos/3781523/pexels-photo-3781523.jpeg',
  //     'likedMe': false,
  //   },
  // ];

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  List<Map<String, dynamic>> _profiles = []; // dynamic profiles
  int _topIndex = 0;
  Offset _cardOffset = Offset.zero;
  double _cardRotation = 0.0;
  static const double _swipeThreshold = 120.0;

  // store likes/dislikes & matches
  final Set<String> _liked = {};
  final Set<String> _disliked = {};
  final List<Map<String, dynamic>> _matches = [];

  // undo
  Map<String, dynamic>? _lastAction;

  int _minAge = 18;
  int _maxAge = 60;
  double _maxDistance = 100;

  // animation controller for match dialog hearts
  late final AnimationController _heartController;

  User? get currentUser => _auth.currentUser;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _ensureSignedIn().then((_) => _loadProfiles());
  }

  Future<void> _ensureSignedIn() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  Future<void> _loadProfiles() async {
    try {
      final response = await http.get(
        Uri.parse('https://dummyjson.com/users?limit=20'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Extract "results" list from response
        // DummyJSON → "users" key
        final List<dynamic> users = data['users'];

        final profiles = users
            .map<Map<String, dynamic>>((u) {
              return {
                'id': u['id'],
                'name': "${u['firstName']} ${u['lastName']}",
                'age': u['age'],
                'distance': 5 + (u['id'] % 20), // fake distance for demo
                'image': u['image'],
                'city': u['address']['city'],
                'country': u['address']['country'],
              };
            })
            .where(
              (p) =>
                  (p['age'] as int) >= _minAge &&
                  (p['age'] as int) <= _maxAge &&
                  (p['distance'] as num).toDouble() <= _maxDistance,
            )
            .toList();

        setState(() {
          _profiles = profiles;
          _topIndex = 0;
        });
      } else {
        throw Exception('Failed to load profiles');
      }
    } catch (e) {
      print('Error fetching profiles: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error fetching profiles')));
    }
  }

  bool get _hasProfiles => _topIndex < _profiles.length;

  Map<String, dynamic>? get _currentProfile =>
      _hasProfiles ? _profiles[_topIndex] : null;

  void _onPanUpdate(DragUpdateDetails d) {
    setState(() {
      _cardOffset += d.delta;
      _cardRotation = 0.0018 * _cardOffset.dx;
    });
  }

  void _onPanEnd(DragEndDetails d) {
    if (_cardOffset.dx > _swipeThreshold) {
      _performAction('like');
    } else if (_cardOffset.dx < -_swipeThreshold) {
      _performAction('dislike');
    } else {
      setState(() {
        _cardOffset = Offset.zero;
        _cardRotation = 0.0;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredProfiles {
    return _profiles.where((p) {
      final age = p['age'] as int;
      final dist = (p['distance'] as num).toDouble();
      return age >= _minAge && age <= _maxAge && dist <= _maxDistance;
    }).toList();
  }

  Future<void> _performAction(String action) async {
    if (_profiles.isEmpty) return;

    final profile = _profiles[_topIndex];
    final uid = currentUser!.uid;
    final otherId = profile['id'].toString();

    setState(() {
      if (action == 'like') {
        _liked.add(otherId);
        _disliked.remove(otherId);

        // ✅ Save in Firestore
        FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('likes')
            .doc(otherId)
            .set({
              'id': otherId,
              'name': profile['name'],
              'age': profile['age'],
              'image': profile['image'],
              'timestamp': FieldValue.serverTimestamp(),
            });

        print("Liked: ${profile['name']}");

        // 🔹 Show match dialog immediately
        // start animation before showing dialog
        _heartController.forward(from: 0);
        _showMatchDialog(profile);
      } else if (action == 'dislike') {
        _disliked.add(otherId);
        _liked.remove(otherId);

        // ✅ Save in Firestore
        FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('dislikes')
            .doc(otherId)
            .set({
              'id': otherId,
              'name': profile['name'],
              'age': profile['age'],
              'image': profile['image'],
              'timestamp': FieldValue.serverTimestamp(),
            });

        print("Disliked: ${profile['name']}");
      }

      // move to next profile
      _topIndex++;
      if (_topIndex >= _profiles.length) {
        _topIndex = 0;
      }
    });
  }

  void _showLikedProfiles() {
    final uid = currentUser!.uid;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('likes')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data!.docs;
            if (docs.isEmpty) {
              return const Center(child: Text("No liked profiles yet"));
            }

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final data = docs[i].data() as Map<String, dynamic>;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: data['image'] != null
                        ? NetworkImage(data['image'])
                        : null,
                    backgroundColor: Colors.grey.shade300,
                    child: data['image'] == null ? Text(data['name'][0]) : null,
                  ),
                  title: Text(data['name']),
                  subtitle: Text("Age: ${data['age']}"),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _undo() async {
    if (_lastAction == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No action to undo')));
      return;
    }

    final id = _lastAction!['id'].toString();
    final action = _lastAction!['action'] as String;
    final index = _lastAction!['index'] as int;
    final uid = currentUser!.uid;

    final docRef = _firestore
        .collection('users')
        .doc(uid)
        .collection(action == 'like' ? 'likes' : 'dislikes')
        .doc(id);
    await docRef.delete();

    if (action == 'like') {
      final pair = [uid, id]..sort();
      final matchId = pair.join('_');
      final matchDoc = _firestore.collection('matches').doc(matchId);
      final snap = await matchDoc.get();
      if (snap.exists) {
        await matchDoc.delete();
        // optional: delete chat or mark inactive
      }
      _matches.removeWhere((m) => m['id'] == id);
    }

    setState(() {
      _topIndex = index;
      _lastAction = null;
    });
  }

  void _showMatchDialog(Map<String, dynamic> profile) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: _heartController,
            curve: Curves.elasticOut,
          ),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.white,
            contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // heart burst stack
                SizedBox(
                  height: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 0,
                        child: CircleAvatar(
                          radius: 36,
                          backgroundImage: profile['image'] != null
                              ? NetworkImage(profile['image'])
                              : null,
                          backgroundColor: Colors.grey.shade300,
                          child: profile['image'] == null
                              ? Text(
                                  profile['name'][0],
                                  style: const TextStyle(
                                    fontSize: 28,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      // animated hearts (simple fade/scale)
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _heartController,
                          builder: (context, child) {
                            final v = _heartController.value;
                            return Opacity(
                              opacity: (1 - v).clamp(0.0, 1.0),
                              child: Transform.translate(
                                offset: Offset(0, -v * 30),
                                child: Icon(
                                  Icons.favorite,
                                  size: 80 * (1 - v),
                                  color: Colors.pinkAccent.withOpacity(0.9),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "It's a match!",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "You and ${profile['name']} liked each other.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _openChat(profile);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                child: const Text('Message'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openChat(Map<String, dynamic> profile) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(profile: profile)),
    );
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  // Filter modal
  void _openFilter() async {
    int tempMin = _minAge;
    int tempMax = _maxAge;
    double tempDist = _maxDistance;

    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setModalState) {
                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                  ),
                  child: ListView(
                    controller: scrollController,
                    shrinkWrap: true,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      Text(
                        'Filters',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Age Range',
                        style: TextStyle(color: Colors.grey.shade800),
                      ),
                      RangeSlider(
                        values: RangeValues(
                          tempMin.toDouble(),
                          tempMax.toDouble(),
                        ),
                        min: 18,
                        max: 60,
                        divisions: 42,
                        labels: RangeLabels('$tempMin', '$tempMax'),
                        onChanged: (r) {
                          setModalState(() {
                            tempMin = r.start.toInt();
                            tempMax = r.end.toInt();
                          });
                        },
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Max Distance (${tempDist.toInt()} km)'),
                          TextButton(
                            onPressed: () {
                              setModalState(() {
                                tempDist = 100;
                              });
                            },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      Slider(
                        value: tempDist,
                        min: 1,
                        max: 100,
                        divisions: 99,
                        label: '${tempDist.toInt()} km',
                        onChanged: (v) {
                          setModalState(() {
                            tempDist = v;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                _minAge = tempMin;
                                _maxAge = tempMax;
                                _maxDistance = tempDist;
                                _topIndex = 0;

                                // 🔹 Fetch filtered profiles from Firestore
                                await _loadProfiles();

                                Navigator.pop(context, true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                              ),
                              child: const Text('Apply'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );

    if (applied == true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Filters applied')));
    }
  }

  // Build single profile card (modern, gradient overlay)
  Widget _buildProfileCard(Map<String, dynamic> profile, bool isTop) {
    final id = profile['id'].toString();
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      transform: isTop
          ? (Matrix4.identity()
              ..translate(_cardOffset.dx, _cardOffset.dy)
              ..rotateZ(_cardRotation))
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isTop ? 0.18 : 0.08),
                blurRadius: isTop ? 16 : 8,
                offset: const Offset(0, 8),
              ),
            ],
            color: Colors.white,
          ),
          child: SizedBox(
            height: 520,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // image
                if (profile['image'] != null)
                  Image.network(profile['image'], fit: BoxFit.cover)
                else
                  Container(color: Colors.grey.shade200),
                // gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.55),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                // top labels (like/nope)
                if (isTop)
                  Positioned(
                    top: 22,
                    left: 22,
                    right: 22,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Profile small info
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.35),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 16,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${profile['distance']} km',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        // undo / menu etc
                        Row(
                          children: [
                            IconButton(
                              onPressed: _undo,
                              icon: const Icon(Icons.undo, color: Colors.white),
                            ),
                            IconButton(
                              onPressed: _openFilter,
                              icon: const Icon(
                                Icons.filter_list,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                // bottom info
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${profile['name']}, ${profile['age']}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        profile['bio'] ?? '',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _performAction('like'),
                              icon: const Icon(Icons.favorite_border),
                              label: const Text('Like'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.pinkAccent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Nope button
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _performAction('dislike'),
                              icon: const Icon(Icons.close),
                              label: const Text('Nope'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: Colors.white.withOpacity(0.7),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // stack builder
  List<Widget> _buildStack() {
    final children = <Widget>[];
    final visible = 3;
    final filtered = _filteredProfiles;
    for (int i = 0; i < visible; i++) {
      final idx = _topIndex + i;
      if (idx >= filtered.length) break;
      final profile = filtered[idx];
      final isTop = i == 0;
      children.add(
        Positioned.fill(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(
                top: i * 12.0,
                left: i * 10.0,
                right: i * 10.0,
              ),
              child: isTop
                  ? GestureDetector(
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      child: _buildProfileCard(profile, true),
                    )
                  : _buildProfileCard(profile, false),
            ),
          ),
        ),
      );
    }

    return children.reversed.toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredProfiles;
    return Scaffold(
      appBar: AppBar(
        title: const Text('BuddyMatch'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade300,
        actions: [
          IconButton(
            onPressed: _showLikedProfiles,
            icon: const Icon(Icons.favorite),
          ),
          const SizedBox(width: 5),
          IconButton(
            onPressed: _openFilter,
            icon: const Icon(Icons.filter_list),
          ),

          // IconButton(
          //   onPressed: () => Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //           builder: (_) => MatchesPage(currentUserId: currentUser!.uid, onOpenChat: _openChat, matches: _matches))),
          //   icon: const Icon(Icons.favorite),
          // ),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8),
          child: filtered.isEmpty || _topIndex >= filtered.length
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sentiment_dissatisfied,
                      size: 56,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No profiles found',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _topIndex = 0;
                          _liked.clear();
                          _disliked.clear();
                          _matches.clear();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                      ),
                      child: const Text('Reset Demo'),
                    ),
                  ],
                )
              : Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // background hint text
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.center,
                        child: Opacity(
                          opacity: 0.04,
                          child: Text(
                            'Swipe left to dislike  •  Swipe right to like',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 42,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    ..._buildStack(),
                    // live labels
                    if (_cardOffset.dx.abs() > 20)
                      Positioned(
                        top: 80,
                        left: _cardOffset.dx > 0 ? 36 : null,
                        right: _cardOffset.dx < 0 ? 36 : null,
                        child: Transform.rotate(
                          angle: _cardOffset.dx > 0 ? -0.3 : 0.3,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _cardOffset.dx > 0
                                    ? Colors.green
                                    : Colors.red,
                                width: 3,
                              ),
                            ),
                            child: Text(
                              _cardOffset.dx > 0 ? 'LIKE' : 'NOPE',
                              style: TextStyle(
                                color: _cardOffset.dx > 0
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Likes: ${_liked.length}  •  Dislikes: ${_disliked.length}',
              ),
            ),
            const SizedBox(width: 12),
            _smallCircleButton(
              Icons.close,
              () => _performAction('dislike'),
              Colors.red,
            ),
            const SizedBox(width: 12),
            _smallCircleButton(
              Icons.favorite,
              () => _performAction('like'),
              Colors.pinkAccent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallCircleButton(IconData icon, VoidCallback onTap, Color color) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 26,
        backgroundColor: Colors.white,
        child: Icon(icon, color: color),
      ),
    );
  }
}

class MatchesPage extends StatelessWidget {
  final String currentUserId;
  final List<Map<String, dynamic>> matches;
  final void Function(Map<String, dynamic>) onOpenChat;

  const MatchesPage({
    super.key,
    required this.matches,
    required this.currentUserId,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return const Scaffold(body: Center(child: Text("No matches yet")));
    }
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Matches'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.82,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: matches.length,
          itemBuilder: (context, i) {
            final m = matches[i];
            return GestureDetector(
               onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(profile: m),
                  ),
                );
              },
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.hardEdge,
                child: Column(
                  children: [
                    Expanded(
                      child: m['image'] != null
                          ? Image.network(
                              m['image'],
                              fit: BoxFit.cover,
                              width: double.infinity,
                            )
                          : Container(color: Colors.grey.shade200),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              m['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(profile: m), // <-- yahan match ka profile bhej do
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                            ),
                            child: const Text(
                              'Chat',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic> profile;
  const ChatScreen({super.key, required this.profile});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final List<Map<String, String>> _messages =
      []; // {sender: 'me/ai', text: '...'}
bool _isChatReady = false;
  late String chatId;

  @override
  void initState() {
    super.initState();
    _initChat();
  }

  Future<void> _initChat() async {
  final me = _auth.currentUser!.uid;
  final other = widget.profile['id'].toString();

  final pair = [me, other]..sort();
  chatId = pair.join('_');

  final chatDoc = _firestore.collection('chats').doc(chatId);
  final snap = await chatDoc.get();
  if (!snap.exists) {
    await chatDoc.set({
      'participants': pair,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  setState(() {
    _isChatReady = true;
  });
}

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;

    final me = _auth.currentUser!.uid;
    final messagesCol = _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages');

    // Add user message
    await messagesCol.add({
      'fromId': me,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });

    _ctrl.clear();

    // Generate AI response
    await _sendAIResponse(text);
  }

  Future<void> _sendAIResponse(String userMessage) async {
    try {
      final systemPrompt = """
        You are now chatting as ${widget.profile['name']}, age ${widget.profile['age']}, from ${widget.profile['city']}, ${widget.profile['country']}.
        Your personality, style, tone, and responses should match their bio: '${widget.profile['bio'] ?? 'No bio available'}'.
        Always respond as if you are ${widget.profile['name']}.
        """;

      final url = Uri.parse('https://openrouter.ai/api/v1/chat/completions');

      final body = jsonEncode({
        'model': 'openai/gpt-4o-mini',
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userMessage},
        ],
      });

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization':
              'Bearer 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', // replace with your OpenRouter API key
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final aiText = data['choices'][0]['message']['content'] as String;

        final messagesCol = _firestore
            .collection('chats')
            .doc(chatId)
            .collection('messages');
        await messagesCol.add({
          'fromId': widget.profile['id'], // AI acts as this profile
          'text': aiText,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        print('AI Error: ${response.body}');
      }
    } catch (e) {
      print('AI Exception: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.profile['name'];
final other = widget.profile['id'].toString();
    final me = _auth.currentUser!.uid;
    final pair = [me, other]..sort();
chatId = pair.join('_');

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: widget.profile['image'] != null
                  ? NetworkImage(widget.profile['image'])
                  : null,
              child: widget.profile['image'] == null ? Text(name[0]) : null,
            ),
            const SizedBox(width: 10),
            Text(name),
          ],
        ),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('chats')
                  .doc(chatId)
                  .collection('messages')
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    final isMe = data['fromId'] == me;
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: isMe
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        children: [
                          Container(
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.72,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isMe ? Colors.teal : Colors.grey.shade200,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isMe ? 16 : 0),
                                bottomRight: Radius.circular(isMe ? 0 : 16),
                              ),
                            ),
                            child: Text(
                              data['text'] ?? '',
                              style: TextStyle(
                                color: isMe ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Colors.white,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.add, color: Colors.grey.shade700),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration.collapsed(
                        hintText: 'Write a message...',
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _send,
                    icon: const Icon(Icons.send, color: Colors.teal),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Post {
  final String id;
  final String authorName;
  final String authorAvatarUrl;
  final String emoji;
  final String text;
  final String? imageUrl;
  final Color color1;
  final Color color2;
  final String? caption; // 🔹 added
  final DateTime createdAt;
  int likes;
  int comments;
  bool isLiked;
  List<Map<String, dynamic>> commentList;

  Post({
    required this.id,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.emoji,
    required this.text,
    this.imageUrl,
    this.caption,
    required this.createdAt,
    required this.color1,
    required this.color2,
    this.likes = 0,
    this.comments = 0,
    this.isLiked = false,
    List<Map<String, dynamic>>? commentList,
  }) : commentList = commentList ?? [];

  /// 🔹 From API
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'].toString(),
      authorName: json['authorName'] ?? "Anonymous",
      authorAvatarUrl:
          json['authorAvatarUrl'] ??
          json['avatar'] ??
          'https://i.pravatar.cc/150?img=${json['id'] ?? 1}',
      emoji: json['emoji'] ?? '😊',
      text: json['text'] ?? json['body'] ?? '',
      caption: json['caption'],
      // 🔹 fallback image if API has none
      imageUrl:
          json['imageUrl'] ??
          'https://picsum.photos/seed/${json['id'] ?? Random().nextInt(1000)}/600/400',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      color1: Colors.pinkAccent,
      color2: Colors.orangeAccent,
      likes: json['likes'] ?? 0,
      comments: json['comments'] ?? 0,
      isLiked: false,
      commentList: [],
    );
  }

  /// 🔹 Post → Firestore
  Map<String, dynamic> toMap() {
    return {
      'authorName': authorName,
      'authorAvatarUrl': authorAvatarUrl,
      'emoji': emoji,
      'text': text,
      'caption': caption,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'color1': color1.value.toString(),
      'color2': color2.value.toString(),
      'likes': likes,
      'comments': comments,
      'commentList': commentList,
    };
  }

  // ✅ fromDoc for Firestore
  factory Post.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Post(
      id: doc.id,
      authorName:
          data['authorName'] ?? data['name'] ?? data['username'] ?? "Unknown",
      authorAvatarUrl:
          data['authorAvatarUrl'] ??
          data['avatar'] ??
          'https://i.pravatar.cc/150?img=1',
      emoji: data['emoji'] ?? "",
      text: data['text'] ?? data['content'] ?? "",
      imageUrl: data['imageUrl'],
      createdAt: data['createdAt'] != null
        ? (data['createdAt'] as Timestamp).toDate()
        : DateTime.now(),
      color1: Colors
          .blueAccent, // ❗️ Firestore me Color store nahi hota, default use karna
      color2: Colors.purpleAccent,
      likes: data['likes'] ?? 0,
      comments: data['comments'] ?? 0,
      isLiked: data['isLiked'] ?? false,
      commentList: List<Map<String, dynamic>>.from(data['commentList'] ?? []),
    );
  }

  // 🔹 Firestore se fetch
  factory Post.fromMap(Map<String, dynamic> map, String docId) {
    return Post(
      id: docId,
      authorName:
          map['authorName'] ??
          map['name'] ??
          map['username'] ??
          "Unknown", // fallback
      authorAvatarUrl:
          map['authorAvatarUrl'] ??
          map['avatar'] ??
          "https://i.pravatar.cc/150?img=1",
      emoji: map['emoji'] ?? "",
      text: map['text'] ?? map['content'] ?? "",
      imageUrl: map['imageUrl'],
      createdAt: map['createdAt'] != null
        ? (map['createdAt'] as Timestamp).toDate()
        : DateTime.now(),
      color1: Colors
          .blueAccent, // ❗️ Firestore me Color store nahi hota, default use karna
      color2: Colors.purpleAccent,
      likes: map['likes'] ?? 0,
      comments: map['comments'] ?? 0,
      isLiked: map['isLiked'] ?? false,
      commentList: List<Map<String, dynamic>>.from(map['commentList'] ?? []),
    );
  }
}

class MoodWallScreen extends StatefulWidget {
  const MoodWallScreen({super.key});

  @override
  State<MoodWallScreen> createState() => _MoodWallScreenState();
}

class _MoodWallScreenState extends State<MoodWallScreen> {
  final List<Post> _posts = [];
  final Random _random = Random();
  Timer? _realtimeTimer;
  late Future<List<Post>> postsFuture;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    // seed with a few posts
    _posts.addAll(_generateInitialPosts());
    // start simulated realtime feed (adds a demo post every 15 seconds)
    _realtimeTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      final p = _createRandomDemoPost();
      setState(() {
        _posts.insert(0, p);
      });
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('New mood posted in feed (demo).')
      //),
      //);
    });
    postsFuture = fetchPosts();
  }

  Future<List<Post>> fetchPosts() async {
    // 🔹 Firestore se posts
    final firestoreSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user?.uid)
        .collection('posts')
        .get();

    final firestorePosts = firestoreSnap.docs
        .map((doc) => Post.fromMap(doc.data(), doc.id))
        .toList();

    // 1. DummyJSON se lo
    final response = await http.get(Uri.parse("https://dummyjson.com/posts"));
    List<Post> dummyPosts = [];

    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);
      final List data = json['posts'];
      dummyPosts = data.map((e) => Post.fromJson(e)).toList();
    }

    // 🔹 Merge dono lists
    final allPosts = [...firestorePosts, ...dummyPosts];

    // 🔹 Latest first
    allPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return allPosts;
  }

  @override
  void dispose() {
    _realtimeTimer?.cancel();
    super.dispose();
  }

  // ----- Helpers -----
  List<Post> _generateInitialPosts() {
    return [
      Post(
        id: 'p1',
        authorName: 'Sakina',
        authorAvatarUrl:
            'https://i.pravatar.cc/150?img=5', // random placeholder avatar
        emoji: '😊',
        text: 'Sunny morning — coffee & coding ☕️',
        imageUrl: null,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        color1: Colors.pinkAccent,
        color2: Colors.orangeAccent,
        likes: 8,
        comments: 2,
        commentList: [
          {
            'author': 'Amina',
            'text': 'Lovely!',
            'time': DateTime.now().subtract(const Duration(minutes: 25)),
          },
          {
            'author': 'Nida',
            'text': 'Need coffee pics!',
            'time': DateTime.now().subtract(const Duration(minutes: 10)),
          },
        ],
      ),
      Post(
        id: 'p2',
        authorName: 'Zara',
        authorAvatarUrl: 'https://i.pravatar.cc/150?img=12',
        emoji: '🌊',
        text: 'Calm like the ocean today.',
        imageUrl:
            'https://images.pexels.com/photos/145939/pexels-photo-145939.jpeg',
        createdAt: DateTime.now().subtract(
          const Duration(hours: 2, minutes: 5),
        ),
        color1: Colors.blueAccent,
        color2: Colors.cyan,
        likes: 15,
        comments: 4,
      ),
      Post(
        id: 'p3',
        authorName: 'Nida',
        authorAvatarUrl: 'https://i.pravatar.cc/150?img=7',
        emoji: '🔥',
        text: 'Got a new project — feeling pumped!',
        imageUrl: null,
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        color1: Colors.redAccent,
        color2: Colors.deepOrangeAccent,
        likes: 24,
        comments: 6,
      ),
    ];
  }

  Post _createRandomDemoPost() {
    final names = ['Amina', 'Sara', 'Hamza', 'Bilal', 'Lina'];
    final emojis = ['😊', '🔥', '🌅', '💡', '🌸', '😴', '🎉'];
    final texts = [
      'Small wins today — happy!',
      'Late night grind 🚀',
      'Watching the sunset 🌇',
      'Idea popped — excited to try it out',
      'Feeling nostalgic today',
      'Nap time... zzz',
      'Celebrating tiny victories 🎉',
    ];
    final colors = [
      [Colors.purple, Colors.deepPurpleAccent],
      [Colors.teal, Colors.greenAccent],
      [Colors.orange, Colors.deepOrange],
      [Colors.pinkAccent, Colors.redAccent],
      [Colors.blueAccent, Colors.indigo],
    ];
    final idx = _random.nextInt(names.length);
    final c = colors[_random.nextInt(colors.length)];
    return Post(
      id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
      authorName: names[idx],
      authorAvatarUrl:
          'https://i.pravatar.cc/150?img=${10 + _random.nextInt(40)}',
      emoji: emojis[_random.nextInt(emojis.length)],
      text: texts[_random.nextInt(texts.length)],
      imageUrl: _random.nextBool()
          ? 'https://picsum.photos/seed/${_random.nextInt(1000)}/800/600'
          : null,
      createdAt: DateTime.now(),
      color1: c[0],
      color2: c[1],
      likes: _random.nextInt(40),
      comments: _random.nextInt(12),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return "${diff.inMinutes}m";
    if (diff.inHours < 24) return "${diff.inHours}h";
    return "${diff.inDays}d";
  }

  // format time ago simple
  // String _timeAgo(DateTime dt) {
  //   final diff = DateTime.now().difference(dt);
  //   if (diff.inSeconds < 60) return '${diff.inSeconds}s';
  //   if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  //   if (diff.inHours < 24) return '${diff.inHours}h';
  //   if (diff.inDays < 7) return '${diff.inDays}d';
  //   return '${(diff.inDays / 7).floor()}w';
  // }

  // 🔹 Add Post Modal → Firestore save
  Future<void> _openAddPostModal() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.62,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, sc) {
            return AddPostSheet(scrollController: sc);
          },
        );
      },
    );

    if (result != null) {
      final newPost = Post(
        id: '',
        authorName: result['name'] ?? 'You',
        authorAvatarUrl: result['avatar'] ?? 'https://i.pravatar.cc/150?img=1',
        emoji: result['emoji'] ?? '😊',
        text: result['text'] ?? '',
        imageUrl: (result['image'] as String?)?.isEmpty ?? true
            ? null
            : result['image'],
        createdAt: DateTime.now(),
        color1: result['color1'] ?? Colors.pinkAccent,
        color2: result['color2'] ?? Colors.orangeAccent,
      );
      final docRef = await _firestore
          .collection('users')
          .doc(user?.uid)
          .collection('posts')
          .add(newPost.toMap());

      // Fetch saved post with ID
      final savedPostDoc = await docRef.get();
      final savedPost = Post.fromDoc(savedPostDoc);

      // Insert at top so UI updates immediately
      setState(() {
        _posts.insert(0, savedPost);
      }); // ✅ save in Firestore
    }
  }

  // 🔹 Firestore: Add Comment
  Future<void> addCommentToFirestore(
    String postId,
    Map<String, dynamic> comment,
  ) async {
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user?.uid)
        .collection('posts')
        .doc(postId)
        .collection('comments'); // ✅ subcollection

    await ref.add({
      'authorName': comment['authorName'],
      'text': comment['text'],
      'time': comment['time'],
    });
  }

  Future<List<Map<String, dynamic>>> fetchComments(String postId) async {
    try {
      final response = await http.get(
        Uri.parse('https://dummyjson.com/comments/post/$postId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List comments = data['comments'];

        return comments.map<Map<String, dynamic>>((c) {
          return {
            'authorName': c['user']['username'] ?? 'Anonymous',
            'text': c['body'] ?? '',
            'time': DateTime.now(), // DummyJSON has no timestamp → use now
          };
        }).toList();
      } else {
        return [];
      }
    } catch (e) {
      debugPrint("Error fetching comments: $e");
      return [];
    }
  }

  // Future<List<Map<String, dynamic>>> fetchComments(String postId) async {
  //   final user = FirebaseAuth.instance.currentUser;
  //   final ref = FirebaseFirestore.instance
  //   .collection('users')
  //   .doc(user?.uid)
  //       .collection('posts')
  //       .doc(postId)
  //       .collection('comments');

  //   final snapshot = await ref.orderBy('time', descending: true).get();

  //  if (snapshot.docs.isNotEmpty) {
  //     // ✅ Firebase comments return
  //     return snapshot.docs.map((doc) => doc.data()).toList();
  //   } else {
  //     // ❌ Firebase empty → fallback to API
  //     final response = await http.get(Uri.parse('https://dummyjson.com/comments'));
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       return (data['comments'] as List).map((c) {
  //         return {
  //           'author': c['user']['username'],
  //           'text': c['body'],
  //           'time': DateTime.now(), // since API has no timestamp
  //         };
  //       }).toList();
  //     } else {
  //       return [];
  //     }
  //   }
  // }

  // 🔹 Comments
  void _openComments(Post post) async {
    final comments = await fetchComments(post.id);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return CommentsSheet(
          postId: post.id,
          initialComments: comments, // pass fetched list
          onAddComment: (author, text) {
            final comment = {
              'authorName': author,
              'text': text,
              'time': DateTime.now(),
            };
            setState(() {
              post.commentList = comments;
              post.comments = comments.length;
              // post.commentList.insert(0, comment);
              // post.comments = post.commentList.length;
            });
            addCommentToFirestore(post.id, comment); // ✅ save only to Firebase
          },
        );
      },
    );
  }

  // 🔹 Likes
  void _toggleLike(Post post) {
  setState(() {
    if (post.isLiked) {
      post.isLiked = false;
      post.likes -= 1;
    } else {
      post.isLiked = true;
      post.likes += 1;
    }
  });

  // Firestore update
  final ref = FirebaseFirestore.instance
      .collection('users')
      .doc(user?.uid)
      .collection('posts')
      .doc(post.id);

  ref.update({
    'likes': post.likes,
  });
}


  final user = FirebaseAuth.instance.currentUser;

  // 🔹 Firestore: Stream posts
  Stream<List<Post>> getPostsStream() {
    return _firestore
        .collection('users')
        .doc(user?.uid)
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Post.fromDoc(d)).toList());
  }

  // 🔹 Firestore: Add Post
  Future<void> addPostToFirestore(Post post) async {
final newDocRef = await _firestore
      .collection('users')
      .doc(user?.uid)
      .collection('posts')
      .add(post.toMap());

  // fetch the post document back (with Firestore-generated fields)
  final newPostDoc = await newDocRef.get();
  final newPost = Post.fromDoc(newPostDoc);

  setState(() {
    _posts.insert(0, newPost); // insert at top of feed
  });
}

  // 🔹 Firestore: Like toggle
  Future<void> toggleLikeInFirestore(Post post) async {
    final ref = _firestore
        .collection('users')
        .doc(user?.uid)
        .collection('posts')
        .doc(post.id);
    if (post.isLiked) {
      await ref.update({'likes': FieldValue.increment(-1)});
    } else {
      await ref.update({'likes': FieldValue.increment(1)});
    }
  }

  // // toggle like
  // void _toggleLike(Post post) {
  //   setState(() {
  //     post.isLiked = !post.isLiked;
  //     post.likes += post.isLiked ? 1 : -1;
  //   });
  // }

  // pull-to-refresh simulate reload
  Future<void> _handleRefresh() async {
    setState(() {
      postsFuture = fetchPosts(); // API se fir se fetch
    });
    await postsFuture;
  }

  Stream<List<Post>> mergedPostsStream() async* {
  // Firestore stream
  final firestoreStream = getPostsStream();

  await for (final firestorePosts in firestoreStream) {
    // API fetch ek dafa
    final response = await http.get(Uri.parse("https://dummyjson.com/posts"));
    List<Post> dummyPosts = [];
    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);
      final List data = json['posts'];
      dummyPosts = data.map((e) => Post.fromJson(e)).toList();
    }

    final allPosts = [...firestorePosts, ...dummyPosts];
    allPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    yield allPosts;
  }
}

  // ----- Build UI -----
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mood Wall',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade300,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _handleRefresh();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Feed refreshed')));
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPostModal,
        icon: const Icon(Icons.add),
        label: const Text('Add Mood'),
        backgroundColor: Colors.teal,
      ),
      body: StreamBuilder<List<Post>>(
        stream: mergedPostsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          final posts = snapshot.data ?? [];
          if (posts.isEmpty) {
            return const Center(child: Text("No posts yet"));
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                postsFuture = fetchPosts();
              });
            },
            child: ListView.builder(
              itemCount: posts.length,
              itemBuilder: (context, i) {
                final post = posts[i];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [post.color1, post.color2],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // header row: avatar, name, time
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundImage: NetworkImage(
                                  post.authorAvatarUrl,
                                ),
                                backgroundColor: Colors.grey.shade200,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      post.authorName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _timeAgo(post.createdAt),
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // emoji chip
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  post.emoji,
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // optional image
                        if (post.imageUrl != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Image.network(
                                  post.imageUrl!,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                        if (loadingProgress == null) {
                                          return child;
                                        }
                                        return Container(
                                          color: Colors.black12,
                                          child: const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        );
                                      },
                                  errorBuilder: (context, _, __) => Container(
                                    color: Colors.black12,
                                    child: const Center(
                                      child: Icon(Icons.broken_image),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // text
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.text,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                              if (post.caption != null &&
                                  post.caption!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    post.caption!,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        // actions row
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () => _toggleLike(post),
                                icon: Icon(
                                  post.isLiked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                ),
                                color: post.isLiked
                                    ? Colors.red.shade300
                                    : Colors.white,
                              ),
                              Text(
                                '${post.likes}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              const SizedBox(width: 16),
                              IconButton(
                                onPressed: () => _openComments(post),
                                icon: const Icon(Icons.comment_outlined),
                                color: Colors.white,
                              ),
                              Text(
                                '${post.comments}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () {
                                  // simple share demo
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Share tapped (demo)'),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.share,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Add post bottom sheet widget
class AddPostSheet extends StatefulWidget {
  final ScrollController scrollController;
  const AddPostSheet({super.key, required this.scrollController});

  @override
  State<AddPostSheet> createState() => _AddPostSheetState();
}

class _AddPostSheetState extends State<AddPostSheet> {
  final TextEditingController _textCtrl = TextEditingController();
  final TextEditingController _imageCtrl = TextEditingController();
  final List<Post> _posts = [];
  String _emoji = '😊';
  Color _c1 = Colors.pinkAccent;
  Color _c2 = Colors.orangeAccent;
  String _name = 'You';
  String _avatar = 'https://i.pravatar.cc/150?img=1';

  final List<List<Color>> _palettes = [
    [Colors.pinkAccent, Colors.orangeAccent],
    [Colors.blueAccent, Colors.cyan],
    [Colors.purpleAccent, Colors.deepPurple],
    [Colors.teal, Colors.greenAccent],
    [Colors.redAccent, Colors.deepOrange],
  ];

  final user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔹 Firestore: Add Post
  Future<void> addPostToFirestore(Post post) async {
    final newDocRef = await _firestore
      .collection('users')
      .doc(user?.uid)
      .collection('posts')
      .add(post.toMap());

  // fetch the post document back (with Firestore-generated fields)
  final newPostDoc = await newDocRef.get();
  final newPost = Post.fromDoc(newPostDoc);

  setState(() {
    _posts.insert(0, newPost); // insert at top of feed
  });
}

  final List<String> _emojis = [
    '😊',
    '🔥',
    '🌅',
    '💡',
    '🌸',
    '😴',
    '🎉',
    '❤️',
    '🤩',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ListView(
        controller: widget.scrollController,
        shrinkWrap: true,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const Text(
            'Create Mood',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          // name & avatar row (simple)
          Row(
            children: [
              CircleAvatar(backgroundImage: NetworkImage(_avatar)),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Your display name (optional)',
                  ),
                  onChanged: (v) => _name = v.isEmpty ? 'You' : v,
                ),
              ),
              TextButton(
                onPressed: () => setState(
                  () => _avatar =
                      'https://i.pravatar.cc/150?img=${10 + Random().nextInt(40)}',
                ),
                child: const Text('Change'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // emoji selector
          Wrap(
            spacing: 8,
            children: _emojis.map((e) {
              final selected = e == _emoji;
              return ChoiceChip(
                label: Text(e, style: const TextStyle(fontSize: 18)),
                selected: selected,
                onSelected: (_) => setState(() => _emoji = e),
                selectedColor: Colors.grey[200],
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textCtrl,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'What\'s on your mind?',
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _imageCtrl,
            decoration: InputDecoration(
              hintText: 'Image URL (optional)',
              prefixIcon: const Icon(Icons.link),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pick a color palette',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _palettes.map((pal) {
              final isSelected = pal[0] == _c1 && pal[1] == _c2;
              return GestureDetector(
                onTap: () => setState(() {
                  _c1 = pal[0];
                  _c2 = pal[1];
                }),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected
                        ? Border.all(color: Colors.teal, width: 3)
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 72,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [pal[0], pal[1]]),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // cancel
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[300],
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.black87),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final text = _textCtrl.text.trim();
                    if (text.isEmpty) return;
                    final post = Post(
                      id: '',
                      authorName: _name,
                      authorAvatarUrl: _avatar,
                      emoji: _emoji,
                      text: text,
                      imageUrl: _imageCtrl.text.trim().isEmpty
                          ? null
                          : _imageCtrl.text.trim(),
                      createdAt: DateTime.now(),
                      color1: _c1,
                      color2: _c2,
                    );
                    await addPostToFirestore(post);
                    Navigator.pop(context);
                  },

                  child: const Text('Post'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Comments sheet
// class CommentsSheet extends StatefulWidget {
//   final Post post;
//   final void Function(String author, String text) onAddComment;
//   const CommentsSheet({super.key, required this.post, required this.onAddComment});

//   @override
//   State<CommentsSheet> createState() => _CommentsSheetState();
// }

class CommentsSheet extends StatefulWidget {
  final String postId; // post id for firestore reference
  final List<Map<String, dynamic>> initialComments;
  final Function(String author, String text) onAddComment;

  const CommentsSheet({
    super.key,
    required this.postId,
    required this.initialComments,
    required this.onAddComment,
  });

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final TextEditingController _cCtrl = TextEditingController();
  final user = FirebaseAuth.instance.currentUser;

  late List<Map<String, dynamic>> comments;

  bool _showEmojiPicker = false;

  // 🔥 Firestore add comment function
  Future<void> _addComment() async {
    final text = _cCtrl.text.trim();
    if (text.isEmpty) return;

    final comment = {
      'authorName': 'You', // TODO: replace with logged-in user
      'avatarUrl': user?.photoURL ?? 'https://i.pravatar.cc/150?u=${user?.uid}',
      'text': text,
      'time': DateTime.now(),
    };

    await _commentsRef.add(comment);

    // 🔥 Increment comment count in post doc
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user?.uid)
        .collection('posts')
        .doc(widget.postId)
        .update({'commentsCount': FieldValue.increment(1)});

    // local update via callback
    widget.onAddComment('You', text);

    _cCtrl.clear();
    FocusScope.of(context).unfocus();
  }

  String _shortTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  // Firestore reference for comments
  CollectionReference get _commentsRef => FirebaseFirestore.instance
      .collection('users')
      .doc(user?.uid)
      .collection('posts')
      .doc(widget.postId)
      .collection('comments');

  // @override
  //   void initState() {
  //     super.initState();
  //     comments = widget.initialComments; // initialize
  //   }

  @override
  Widget build(BuildContext context) {
    // final post = widget.post;
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.66,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          color: Colors.white,
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 12),

            // ListTile(
            //   leading: CircleAvatar(backgroundImage: NetworkImage(post.authorAvatarUrl)),
            //   title: Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
            //   subtitle: Text('Comments (${post.commentList.length})'),
            // ),
            // const Divider(height: 1),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _commentsRef
                    .orderBy('time', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];

                  // 🔹 agar Firestore empty ho to initialComments show karo
                  if (docs.isEmpty) {
                    if (widget.initialComments.isEmpty) {
                      return const Center(
                        child: Text('No comments yet — be the first!'),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: widget.initialComments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final c = widget.initialComments[i];
                        final time = c['time'] as DateTime?;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage: NetworkImage(
                                c['avatarUrl'] ??
                                    'https://i.pravatar.cc/150?img=${20 + i}',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        c['authorName'] ?? 'User',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        time != null ? _shortTime(time) : '',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(c['text'] ?? ''),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  }

                  // 🔹 Firestore comments list
                  return ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final data = docs[i].data() as Map<String, dynamic>;
                      final time = (data['time'] as Timestamp?)?.toDate();
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundImage: NetworkImage(
                              data['avatarUrl'] ??
                                  'https://i.pravatar.cc/150?img=${20 + i}',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      data['authorName'] ?? 'User',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      time != null ? _shortTime(time) : '',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(data['text'] ?? ''),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            // 🔹 Input field
            SafeArea(
              minimum: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cCtrl,
                          decoration: InputDecoration(
                            hintText: 'Write a comment...',
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.emoji_emotions_outlined),
                        onPressed: () {
                          setState(() {
                            _showEmojiPicker = !_showEmojiPicker;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addComment,
                        style: ElevatedButton.styleFrom(
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Send'),
                      ),
                    ],
                  ),

                  if (_showEmojiPicker)
                    SizedBox(
                      height: 250,
                      child: EmojiPicker(
                        onEmojiSelected: (category, emoji) {
                          _cCtrl.text += emoji.emoji;
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// String _shortTime(DateTime t) {
//   final diff = DateTime.now().difference(t);
//   if (diff.inMinutes < 60) return '${diff.inMinutes}m';
//   if (diff.inHours < 24) return '${diff.inHours}h';
//   return '${diff.inDays}d';
// }

class CircleCommunityPage extends StatefulWidget {
  const CircleCommunityPage({super.key});

  @override
  State<CircleCommunityPage> createState() => _CircleCommunityPageState();
}

class _CircleCommunityPageState extends State<CircleCommunityPage> {
  bool isDarkMode = false;
  int streak = 0;
  late Timer _timer;
  Timer? _tipsTimer;
  List<String> quotes = [];
  List<String> tips = [];
  DateTime? lastStreakDate;
  late SharedPreferences prefs;

  // final List<String> quotes = [
  //   "“Stronger together, always.” 💬",
  //   "“A shared burden is a lighter one.” 🤝",
  //   "“Connection is the cure.” 💡",
  //   "“Every voice matters.” 🎤",
  //   "“Show up for your circle.” 💖",
  // ];

  int currentQuoteIndex = 0;
  int currentTipIndex = 0;

  final List<Map<String, String>> features = [
    {"emoji": "👥", "title": "Join Circle"},
    {"emoji": "🕵️‍♀️", "title": "Anonymous Chat"},
    {"emoji": "💞", "title": "Buddy Match"},
    {"emoji": "🎭", "title": "Mood Wall"},
  ];

  @override
  void initState() {
    super.initState();
     super.initState();
  _setFallbackTips(); // <-- ensures tips is never empty

    _circleFetchData();
    _fetchQuotes();
    _fetchTipsFromAI();

    // 🔹 Quote rotation
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        currentQuoteIndex = (currentQuoteIndex + 1) % quotes.length;
      });
    });

    // 🔹 Tips rotation
    _tipsTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (tips.isNotEmpty) {
        setState(() {
          currentTipIndex = (currentTipIndex + 1) % tips.length;
        });
      }
    });
  }

  Future<void> _fetchTipsFromAI() async {
    try {
      final res = await http.post(
        Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
        headers: {
          "Authorization":
              "Bearer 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",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "model": "openai/gpt-3.5-turbo",
          "messages": [
            {
              "role": "system",
              "content": "You are a circle community assistant.",
            },
            {
              "role": "user",
              "content": "Give me 5 short community tips, each under 10 words.",
            },
          ],
          "max_tokens": 150,
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final text = data["choices"][0]["message"]["content"] as String;

        // Split tips into list
        final fetchedTips = text
            .split(RegExp(r'\n|,'))
            .map((e) => e.trim().replaceAll(RegExp(r'^\d+[\).\s-]*'), ''))
            .where((e) => e.isNotEmpty)
            .toList();

        if (mounted) {
          setState(() {
            tips = fetchedTips;
            currentTipIndex = 0;
          });
        }
      }
    } catch (e) {
      print("Error fetching AI tips: $e");
      setState(() {
        tips = ["join group, buddy chat 🥦", "Connection is the cure. 💡"];
      });
    }
  }

  void _setFallbackTips() {
    tips = [
      "“Stronger together, always.” 💬",
      "“A shared burden is a lighter one.” 🤝",
      "“Connection is the cure.” 💡",
      "“Every voice matters.” 🎤",
      "“Show up for your circle.” 💖",
    ];
  }

   Future<void> _circleFetchData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('circlestreaks')
        .doc('streakData');

    final doc = await docRef.get();

    if (doc.exists) {
      final data = doc.data()!;
      final lastCompleted = (data['lastCompleted'] as Timestamp).toDate();
      final currentDate = DateTime.now();
      final difference = currentDate.difference(lastCompleted).inDays;

      setState(() {
        if (difference == 1) {
          streak = data['streak'] + 1;
        } else if (difference > 1) {
          streak = 1; // reset streak
        } else {
          streak = data['streak'];
        }
      });
    } else {
      await docRef.set({'streak': 1, 'lastCompleted': DateTime.now()});
      setState(() => streak = 1);
    }
  }

Future<void> _CircleTask() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final docRef = FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('circlestreaks')
      .doc('streakData');

  final doc = await docRef.get();
  final now = DateTime.now();

  if (doc.exists) {
    final lastCompleted = (doc['lastCompleted'] as Timestamp).toDate();
    final diff = now.difference(
      DateTime(lastCompleted.year, lastCompleted.month, lastCompleted.day),
    ).inDays;

    if (diff == 0) {
      // ✅ Same day → streak remains same
      streak = doc['streak'];
    } else if (diff == 1) {
      // ✅ Next consecutive day → streak +1
      streak = doc['streak'] + 1;
    } else {
      // ✅ Missed a day or more → reset streak
      streak = 1;
    }

    await docRef.update({'streak': streak, 'lastCompleted': now});
  } else {
    // ✅ First time task completion
    streak = 1;
    await docRef.set({'streak': streak, 'lastCompleted': now});
  }

  setState(() {});
  HapticFeedback.lightImpact();
}

  Future<void> _fetchQuotes() async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://api.quotable.io/quotes?tags=community|wisdom&limit=5',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'];

        setState(() {
          quotes.clear();
          for (var quote in results) {
            quotes.add('“${quote["content"]}”');
          }
        });
      } else {
        setState(() {
          quotes.add("“Take a deep breath. You're doing just fine.”");
        });
      }
    } catch (e) {
      setState(() {
        quotes.add("“Take care of your mind — it's your forever home.”");
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _tipsTimer?.cancel(); // important to avoid memory leaks
    super.dispose();
  }

  // void _completeTask() {
  //   setState(() {
  //     streak++;
  //   });
  //   HapticFeedback.lightImpact();
  // }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        height: screenHeight, // 👈 yeh line add ki
        width: double.infinity, 
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [Colors.indigo.shade900, Colors.teal.shade800]
                : [Colors.blue.shade50, Colors.teal.shade100],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Card
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.04,
                    vertical: screenHeight * 0.02,
                  ),
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.08)
                        : Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      if (!isDarkMode)
                        BoxShadow(
                          color: Colors.deepOrange.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 6),
                        ),
                    ],
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: isDarkMode
                              ? Colors.white70
                              : Colors.blue.shade700,
                          size: 22,
                        ),
                        onPressed: () {
                          Navigator.pop(
                            context,
                          ); // or pushReplacementNamed if needed
                        },
                      ),
                      const SizedBox(width: 5),
                      Text(
                        "Welcome to Circle 👥",
                        style: TextStyle(
                          fontSize: screenWidth * 0.05,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          isDarkMode ? Icons.dark_mode : Icons.light_mode,
                          color: Colors.black54,
                        ),
                        onPressed: () {
                          setState(() {
                            isDarkMode = !isDarkMode;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Rotating Quote
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.04,
                    vertical: screenHeight * 0.015,
                  ),
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.05)
                        : Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.groups,
                        size: screenWidth * 0.06,
                        color: isDarkMode
                            ? Colors.orangeAccent
                            : Colors.deepPurple,
                      ),
                      const SizedBox(width: 12),
                     Expanded(
  child: AnimatedSwitcher(
    duration: const Duration(milliseconds: 600),
    child: Text(
      tips.isNotEmpty 
        ? tips[currentTipIndex] 
        : "Loading tips...", // fallback
      key: ValueKey(currentTipIndex),
      style: GoogleFonts.poppins(
        fontSize: screenWidth * 0.035,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: isDarkMode ? Colors.white70 : Colors.black87,
      ),
    ),
  ),
)
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Streak Counter + Complete Task
                Row(
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      color: isDarkMode ? Colors.orangeAccent : Colors.red,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Streak: $streak days",
                      style: GoogleFonts.poppins(
                        color: isDarkMode ? Colors.white70 : Colors.black87,
                        fontWeight: FontWeight.w500,
                        fontSize: screenWidth * 0.04,
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _CircleTask,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenHeight * 0.015,
                        ),
                      ),
                      child: Text(
                        "Complete Task",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.035,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Feature Tiles
                LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 2;
                    if (constraints.maxWidth > 900) {
                      crossAxisCount = 4;
                    } else if (constraints.maxWidth > 600) {
                      crossAxisCount = 3;
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: features.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1,
                      ),
                      itemBuilder: (context, index) {
                        final item = features[index];
                        return ZoomIn(
                          delay: Duration(milliseconds: 100 * index),
                          child: GestureDetector(
                            onTap: () {
                              switch (item["title"]) {
                                case "Join Circle":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const JoinCirclePage(),
                                    ),
                                  );
                                  break;
                                case "Anonymous Chat":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const AnonymousChatRoom(),
                                    ),
                                  );
                                  break;
                                case "Buddy Match":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const BuddyMatchFlow(),
                                    ),
                                  );
                                  break;
                                case "Mood Wall":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const MoodWallScreen(),
                                    ),
                                  );
                                  break;
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: isDarkMode
                                    ? Colors.black.withOpacity(0.8)
                                    : Colors.white.withOpacity(0.85),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26.withOpacity(0.08),
                                    blurRadius: 8,
                                    offset: const Offset(2, 4),
                                  ),
                                ],
                              ),
                              padding: EdgeInsets.all(screenWidth * 0.04),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    item["emoji"]!,
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.06,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    item["title"]!,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: screenWidth * 0.035,
                                      fontWeight: FontWeight.w600,
                                      color: isDarkMode
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
