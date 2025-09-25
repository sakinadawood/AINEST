import 'package:ainest/screens/upgrade_modal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';
import 'dart:ui';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:http/http.dart' as http;
import 'package:confetti/confetti.dart';
import 'package:shimmer/shimmer.dart';

import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:html' as html; // 👈 web ke liye
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

// mapIndexed ke liye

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

class ArtSplash extends StatefulWidget {
  const ArtSplash({super.key});

  @override
  State<ArtSplash> createState() => _ArtSplashState();
}

class _ArtSplashState extends State<ArtSplash> {
  @override
  Widget build(BuildContext context) {
    // Har dafa app start hone par ArtWelScreen show hoga
    return const ArtWelScreen();
  }
}

class ArtWelScreen extends StatelessWidget {
  const ArtWelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F2), // soft canvas background
      body: Column(
        children: [
          // Top Section with gradient + art animation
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
                      colors: [
                        Color(0xFFFFCDD2), // soft pink
                        Color(0xFFCE93D8), // purple pastel
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
                // 🎨 Art / Creativity Animation
                Lottie.asset('assets/lottie/art.json', height: 280),
                const Positioned(
                  top: 40,
                  right: 20,
                  child: Icon(Icons.brush, color: Colors.deepPurple, size: 36),
                ),
                // ⬅️ Back Arrow (Top Left)
                Positioned(
                  top: 40,
                  left: 20,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 30),
                    onPressed: () {
                      Navigator.pop(context, '/home');
                    },
                  ),
                ),
              ],
            ),
          ),

          // Bottom Section with info + forward button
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
                      // Handle indicator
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
                          'Welcome to ArtSpace 🎨',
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
                          'Express yourself with daily prompts, a digital sketchbook, and your own creative gallery.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      const Spacer(),

                      // Forward Button
                      InkWell(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CreativeArtGalleryPage(),
                            ),
                          );
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFFFFCDD2), Color(0xFFCE93D8)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.deepPurpleAccent,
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

                // Decorative icons
                const Positioned(
                  left: 10,
                  top: 10,
                  child: Icon(
                    Icons.palette,
                    color: Colors.deepOrangeAccent,
                    size: 32,
                  ),
                ),
                const Positioned(
                  right: 20,
                  bottom: 20,
                  child: Icon(
                    Icons.color_lens,
                    color: Colors.purpleAccent,
                    size: 30,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Placeholder for Art Gallery page

class CreativeArtGalleryPage extends StatefulWidget {
  const CreativeArtGalleryPage({super.key});

  @override
  State<CreativeArtGalleryPage> createState() => _CreativeArtGalleryPageState();
}

class _CreativeArtGalleryPageState extends State<CreativeArtGalleryPage> {
  bool isDarkMode = false;
  int streak = 0;
  late Timer _timer;
  List<String> quotes = [];

  // final List<String> quotes = [
  //   "“Every canvas is a journey.” 🎨",
  //   "“Art speaks where words are unable to explain.” 🖌️",
  //   "“Creativity takes courage.” ✨",
  //   "“Your soul is your palette.” 🌈",
  //   "“Express, don’t impress.” 🖼️",
  // ];

  int currentQuoteIndex = 0;
  bool is_premium = false;

  final List<Map<String, String>> features = [
    {"emoji": "🎨", "title": "Mood To ArtPage"},
    {"emoji": "🖌️", "title": "Digital Sketchbook"},
    {"emoji": "🖼️", "title": "My Gallery"},
    {"emoji": "✨", "title": "AI Art Ideas"},
    {"emoji": "📚", "title": "Tutorials"},
  ];

  @override
  void initState() {
    super.initState();

    _ArtloadStreak();
    _fetchQuotes();
    _checkPremiumStatus();

    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        currentQuoteIndex = (currentQuoteIndex + 1) % quotes.length;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _checkPremiumStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    if (doc.exists) {
      setState(() {
        is_premium = doc.data()?["is_premium"] ?? false;
      });
    }
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Premium Feature 🔒"),
        content: const Text(
          "This feature is available only for Premium users. Upgrade now to unlock it!",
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
              Icon(Icons.article, size: 64, color: Colors.amber),
              SizedBox(height: 12),
              const Text(
                "🌟 Upgrade to Premium",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Unlock exclusive features like Tutorials by upgrading to Premium.",
              ),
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

  Future<void> _ArtloadStreak() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('artstreaks')
        .doc('streakData');

    final doc = await docRef.get();

    if (doc.exists) {
      final data = doc.data()!;
      final lastCompleted = (data['lastCompleted'] as Timestamp).toDate();

       final now = DateTime.now();
    final nowDate = DateTime(now.year, now.month, now.day);
    final lastDate = DateTime(lastCompleted.year, lastCompleted.month, lastCompleted.day);
    final difference = nowDate.difference(lastDate).inDays;

      setState(() {
      if (difference == 1) {
        streak = data['streak'] + 1;
      } else if (difference > 1) {
        streak = 0;
      } else {
        streak = data['streak'];
      }
    });
  } else {
    await docRef.set({
      'streak': 0,
      'lastCompleted': Timestamp.fromDate(DateTime.now()),
    });
    setState(() => streak = 0);
  }
}

 Future<void> _MarkDone() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    print("User is null");
    return;
  }

  final docRef = FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('artstreaks')
      .doc('streakData');

  final now = DateTime.now();
  final nowDate = DateTime(now.year, now.month, now.day);

  try {
    print("Getting document...");
    final doc = await docRef.get().timeout(Duration(seconds: 10));
    print("Document fetched");

    if (doc.exists) {
      final lastCompleted = (doc['lastCompleted'] as Timestamp).toDate();
      final lastDate = DateTime(lastCompleted.year, lastCompleted.month, lastCompleted.day);
      final diff = nowDate.difference(lastDate).inDays;

      if (diff == 1) {
        streak = doc['streak'] + 1;
      } else if (diff > 1) {
        streak = 1;
      } else {
        streak = doc['streak'];
      }

      print("Updating document with streak: $streak");
      await docRef.update({
        'streak': streak,
        'lastCompleted': Timestamp.fromDate(now),
      }).timeout(Duration(seconds: 10));
      print("Document updated");

    } else {
      print("Document does not exist, creating new one...");
      streak = 1;
      await docRef.set({
        'streak': streak,
        'lastCompleted': Timestamp.fromDate(now),
      }).timeout(Duration(seconds: 10));
      print("Document created");
    }

    setState(() {});
    HapticFeedback.lightImpact();
  } catch (e) {
    print("Error during _completeTask: $e");
  }
}


  Future<void> _fetchQuotes() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.quotable.io/quotes?tags=art&limit=5'),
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
          quotes.add("“Art is the journey of a free soul.”");
        });
      }
    } catch (e) {
      setState(() {
        quotes.add("“Every artist was first an amateur.”");
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        height: screenHeight,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [
                    Colors.pink.shade700,
                    Colors.purple.shade800,
                    Colors.deepPurple.shade700,
                  ]
                : [Colors.pink.shade50, Colors.purple.shade100],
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
                          color: Colors.purple.withOpacity(0.1),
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
                              : Colors.deepPurple.shade700,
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
                        "Welcome to ArtSpace 🎨",
                        style: TextStyle(
                          fontSize: screenWidth * 0.05,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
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

                // Rotating Creative Quote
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
                        Icons.brush,
                        size: screenWidth * 0.06,
                        color: isDarkMode
                            ? Colors.purpleAccent
                            : Colors.deepPurple,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 600),
                          transitionBuilder: (child, anim) =>
                              FadeTransition(opacity: anim, child: child),
                          child: quotes.isEmpty
                              ? Text(
                                  "Loading...",
                                  key: const ValueKey('loading'),
                                  style: GoogleFonts.poppins(
                                    fontSize: screenWidth * 0.035,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w500,
                                    height: 1.4,
                                    color: isDarkMode
                                        ? Colors.white70
                                        : Colors.black87,
                                  ),
                                )
                              : Text(
                                  quotes[currentQuoteIndex],
                                  key: ValueKey(currentQuoteIndex),
                                  style: GoogleFonts.poppins(
                                    fontSize: screenWidth * 0.035,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w500,
                                    height: 1.4,
                                    color: isDarkMode
                                        ? Colors.white70
                                        : Colors.black87,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Streak Counter + Complete Creative Task
                Row(
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      color: isDarkMode ? Colors.purpleAccent : Colors.pink,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Creative Streak: $streak days",
                      style: GoogleFonts.poppins(
                        color: isDarkMode ? Colors.white70 : Colors.black87,
                        fontWeight: FontWeight.w500,
                        fontSize: screenWidth * 0.04,
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _MarkDone,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenHeight * 0.015,
                        ),
                      ),
                      child: Text(
                        "Mark Created",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.035,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Feature Tiles (Creative Tools)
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
                        final isPremiumFeature = item["title"] == "Tutorials";
                        final isLocked = isPremiumFeature && !is_premium;

                        return ZoomIn(
                          delay: Duration(milliseconds: 100 * index),
                          child: GestureDetector(
                            onTap: () {
                              if (isLocked) {
                                _showUpgradeDialog();
                                return;
                              }

                              // Navigate normally for unlocked features
                              switch (item["title"]) {
                                case "Mood To ArtPage":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const MoodToArtPage(),
                                    ),
                                  );
                                  break;
                                case "Digital Sketchbook":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const DigitalSketchbookPage(),
                                    ),
                                  );
                                  break;
                                case "My Gallery":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const GalleryPage(),
                                    ),
                                  );
                                  break;
                                case "Tutorials":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ArtTutorialsPage(),
                                    ),
                                  );
                                  break;
                                case "AI Art Ideas":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const AIArtIdeasPage(),
                                    ),
                                  );
                                  break;
                                default:
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "${item["title"]} coming soon 🎨",
                                      ),
                                    ),
                                  );
                              }
                            },

                            child: Stack(
                              children: [
                                Container(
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 20,
                                  ),
                                  alignment: Alignment.center,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        item["emoji"]!,
                                        style: TextStyle(
                                          fontSize: screenWidth * 0.06,
                                          color: isLocked
                                              ? Colors.grey
                                              : (isDarkMode
                                                    ? Colors.white
                                                    : Colors.black87),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        item["title"]!,
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: screenWidth * 0.035,
                                          fontWeight: FontWeight.w600,
                                          color: isLocked
                                              ? Colors.grey
                                              : (isDarkMode
                                                    ? Colors.white
                                                    : Colors.black87),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // 🔒 Lock overlay if not premium
                                if (isLocked)
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Icon(
                                      Icons.lock,
                                      color: Colors.grey.shade600,
                                      size: 22,
                                    ),
                                  ),
                              ],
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

// 🌟 Gallery Page
class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  List<String> savedImages = [];
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _loadSavedImages();
  }

  Future<void> _loadSavedImages() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      savedImages = prefs.getStringList("savedImages") ?? [];
    });
  }

  Future<void> _deleteImage(String imageUrl) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection("users")
          .doc(user.uid)
          .collection("gallery")
          .where("imageUrl", isEqualTo: imageUrl)
          .get()
          .then((snapshot) async {
            for (var doc in snapshot.docs) {
              await doc.reference.delete();
            }
          });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Image deleted!")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error deleting image: $e")));
    }
  }

  // Future<void> _deleteImage(int index) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     savedImages.removeAt(index);
  //   });
  //   await prefs.setStringList("savedImages", savedImages);

  //   ScaffoldMessenger.of(
  //     context,
  //   ).showSnackBar(const SnackBar(content: Text("Image deleted!")));
  // }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Gallery"),
        backgroundColor: Colors.deepPurple,
        automaticallyImplyLeading: true,
      ),
      body: user == null
          ? const Center(child: Text("Login required"))
          : StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection("users")
                  .doc(user.uid)
                  .collection("gallery")
                  .orderBy("createdAt", descending: true)
                  .snapshots(),
              builder: (ctx, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No saved images yet"));
                }

                final docs = snapshot.data!.docs;

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (ctx, i) {
                    final imageUrl = docs[i]["imageUrl"];
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),

                        // 🔴 Delete Button
                        Positioned(
                          top: 6,
                          right: 6,
                          child: GestureDetector(
                            onTap: () => _deleteImage(imageUrl),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
    );
  }
}

// 🌟 Mood To Art Page
class MoodToArtPage extends StatefulWidget {
  const MoodToArtPage({super.key});

  @override
  State<MoodToArtPage> createState() => _MoodToArtPageState();
}

class _MoodToArtPageState extends State<MoodToArtPage> {
  String? selectedMood;
  Map<String, dynamic>? suggestion;
  String? generatedImageUrl;
  bool generating = false;

  late ConfettiController _confettiController;

  List<String> savedImages = [];

  // final Map<String, List<Map<String, dynamic>>> moodSuggestions = {
  //   "😊 Happy": [
  //     {
  //       "idea": "A sunny meadow with colorful flowers",
  //       "colors": ["Yellow", "Orange", "Pink"],
  //       "things": ["Flowers", "Butterflies", "Sun"],
  //     },
  //     {
  //       "idea": "Abstract rainbow swirl",
  //       "colors": ["Red", "Green", "Blue", "Purple"],
  //       "things": ["Swirls", "Curves", "Rainbow"],
  //     },
  //   ],
  //   "😢 Sad": [
  //     {
  //       "idea": "Calming ocean waves",
  //       "colors": ["Blue", "Teal", "Grey"],
  //       "things": ["Waves", "Seashells", "Clouds"],
  //     },
  //   ],
  //   "😌 Calm": [
  //     {
  //       "idea": "Minimal Zen doodle",
  //       "colors": ["Pastel Blue", "Beige", "White"],
  //       "things": ["Leaves", "Zen Stones", "Water Ripples"],
  //     },
  //   ],
  // };

  final List<String> moodSuggestions = [
    "😊 Happy",
    "😢 Sad",
    "😌 Calm",
    "🤩 Excited",
    "😴 Relaxed",
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
    _loadSavedImages();
  }

  Future<void> _fetchPromptFromOpenRouter(String mood) async {
    final apiKey =
        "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"; // 🔑 apna key lagana
    final url = Uri.parse("https://openrouter.ai/api/v1/chat/completions");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $apiKey",
      },
      body: jsonEncode({
        "model": "gpt-3.5-turbo", // ya koi bhi openrouter model
        "messages": [
          {
            "role": "system",
            "content":
                "You generate short art prompts for digital illustrations.",
          },
          {
            "role": "user",
            "content":
                "Give me an art idea with colors and objects for mood: $mood",
          },
        ],
      }),
    );

    final data = jsonDecode(response.body);
    final prompt = data["choices"][0]["message"]["content"];

    setState(() {
      suggestion = {
        "idea": prompt,
        "colors": ["Random", "Based", "On", "AI"],
        "things": ["AI Generated"],
      };
    });
  }

  Future<void> _loadSavedImages() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      savedImages = prefs.getStringList("savedImages") ?? [];
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Color _namedColor(String name) {
    final n = name.trim().toLowerCase();
    switch (n) {
      case 'yellow':
        return Colors.yellow;
      case 'orange':
        return Colors.orange;
      case 'pink':
        return Colors.pink;
      case 'red':
        return Colors.red;
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'purple':
        return Colors.purple;
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.white;
      default:
        return Colors.grey;
    }
  }

  // void _pickSuggestion(String mood) {
  //   final options = moodSuggestions[mood]!;
  //   final choice = options[Random().nextInt(options.length)];
  //   setState(() {
  //     selectedMood = mood;
  //     suggestion = choice;
  //     generatedImageUrl = null;
  //   });
  // }

  void _pickSuggestion(String mood) async {
    setState(() {
      selectedMood = mood;
      suggestion = null;
      generatedImageUrl = null;
      generating = true;
    });

    await _fetchPromptFromOpenRouter(mood);

    setState(() {
      generating = false;
    });
  }

  void _generateImageFromSuggestion() async {
    if (suggestion == null) return;

    final idea = suggestion!["idea"];
    final colors = (suggestion!["colors"] as List).join(", ");
    final things = (suggestion!["things"] as List).join(", ");

    // 👇 Randomness add karne ke liye ek unique seed bana liya
    final uniqueSeed = DateTime.now().millisecondsSinceEpoch;

    final prompt =
        "$idea. Colors: $colors. Include: $things. Digital illustration, high detail. Seed: $uniqueSeed";

    setState(() {
      generating = true;
      generatedImageUrl =
          "https://image.pollinations.ai/prompt/${Uri.encodeComponent(prompt)}";
    });

    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      generating = false;
    });

    _confettiController.play();
  }

  // Future<void> _saveImage() async {
  //   if (generatedImageUrl == null) return;

  //   try {
  //     if (kIsWeb) {
  //       final anchor = html.AnchorElement(href: generatedImageUrl!)
  //         ..download = "mood_art.png"
  //         ..target = 'blank';
  //       html.document.body!.append(anchor);
  //       anchor.click();
  //       anchor.remove();

  //       ScaffoldMessenger.of(
  //         context,
  //       ).showSnackBar(const SnackBar(content: Text("Image downloaded!")));
  //     } else {
  //       final status = await Permission.storage.request();
  //       if (!status.isGranted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           const SnackBar(content: Text("Storage permission denied")),
  //         );
  //         return;
  //       }

  //       final response = await http.get(Uri.parse(generatedImageUrl!));
  //       final bytes = response.bodyBytes;

  //       final result = await ImageGallerySaver.saveImage(
  //         bytes,
  //         quality: 100,
  //         name: "mood_art_${DateTime.now().millisecondsSinceEpoch}",
  //       );

  //       if (result["isSuccess"]) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           const SnackBar(content: Text("Image saved to gallery!")),
  //         );
  //       }
  //     }

  //     // 🔥 Save in SharedPreferences (for Gallery Page)
  //     final prefs = await SharedPreferences.getInstance();
  //     savedImages.add(generatedImageUrl!);
  //     await prefs.setStringList("savedImages", savedImages);
  //   } catch (e) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("Failed to save image: $e")));
  //   }
  // }

  Future<void> _saveImage() async {
    if (generatedImageUrl == null) return;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Please login first")));
        return;
      }

      // Firestore save
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("gallery")
          .add({
            "imageUrl": generatedImageUrl,
            "createdAt": FieldValue.serverTimestamp(),
          });

      // Browser me open karo
      if (kIsWeb) {
        html.window.open(generatedImageUrl!, "_blank");
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Saved to your gallery!")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = const LinearGradient(
      colors: [Color(0xFF89F7FE), Color(0xFF66A6FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: bg),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
           child: SingleChildScrollView(
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: MediaQuery.of(context).size.height -
          MediaQuery.of(context).padding.top -
          32, // Approx SafeArea + Padding
    ),
    child: IntrinsicHeight(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "Mood-to-Art Generator 🎨",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 🎭 Mood Buttons
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: moodSuggestions.map((mood) {
                    final isActive = selectedMood == mood;
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isActive
                            ? Colors.white
                            : Colors.white.withOpacity(0.9),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () => _pickSuggestion(mood),
                      child: Text(
                        mood,
                        style: GoogleFonts.poppins(fontSize: 15),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 💡 Agar suggestion mil jaye toh card dikhaye
                if (suggestion != null)
                   FadeInUp(
                      duration: const Duration(milliseconds: 500),
                      child: Stack(
                        children: [
                          Card(
                            color: Colors.white,
                            elevation: 12,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Your Art Prompt",
                                    style: GoogleFonts.poppins(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "🎭 Idea: ${suggestion!["idea"]}",
                                    style: GoogleFonts.poppins(fontSize: 16),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "🖌️ Things: ${(suggestion!["things"] as List).join(", ")}",
                                    style: GoogleFonts.poppins(fontSize: 16),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "🌈 Colors: ${(suggestion!["colors"] as List).join(", ")}",
                                    style: GoogleFonts.poppins(fontSize: 16),
                                  ),

                                  const SizedBox(height: 12),

                                  Wrap(
                                    spacing: 6,
                                    children: (suggestion!["colors"] as List)
                                        .map<Widget>(
                                          (c) => CircleAvatar(
                                            radius: 12,
                                            backgroundColor: _namedColor(c),
                                          ),
                                        )
                                        .toList(),
                                  ),

                                  const SizedBox(height: 16),

                                  ElevatedButton.icon(
                                    onPressed: generating
                                        ? null
                                        : _generateImageFromSuggestion,
                                    icon: const Icon(Icons.auto_awesome),
                                    label: Text(
                                      generating
                                          ? "Generating..."
                                          : "Generate Image",
                                      style: GoogleFonts.poppins(),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black87,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  SizedBox(
                                    height: MediaQuery.of(context).size.height * 0.3,
                                    child: Center(
                                      child: generating
                                          ? Shimmer.fromColors(
                                              baseColor: Colors.grey.shade300,
                                              highlightColor:
                                                  Colors.grey.shade100,
                                              child: Container(
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  color: Colors.grey,
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                              ),
                                            )
                                          : generatedImageUrl != null
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              child: Image.network(
                                                generatedImageUrl!,
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                              ),
                                            )
                                          : const Text(
                                              "Tap 'Generate Image' to create your art.",
                                              textAlign: TextAlign.center,
                                            ),
                                    ),
                                  ),

                                  const SizedBox(height: 12),
                                  if (!generating && generatedImageUrl != null)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: _saveImage,
                                          icon: const Icon(Icons.download),
                                          label: const Text("Save"),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (ctx) =>
                                                    const GalleryPage(),
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.photo_library),
                                          label: const Text("My Gallery"),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.deepPurple,
                                            foregroundColor: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ),

                          Align(
                            alignment: Alignment.topCenter,
                            child: ConfettiWidget(
                              confettiController: _confettiController,
                              blastDirectionality:
                                  BlastDirectionality.explosive,
                              shouldLoop: false,
                              colors: const [
                                Colors.green,
                                Colors.blue,
                                Colors.pink,
                                Colors.orange,
                                Colors.purple,
                              ],
                              numberOfParticles: 25,
                              gravity: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
        ],
                  ),
                
    ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class DigitalSketchbookPage extends StatefulWidget {
  const DigitalSketchbookPage({super.key});

  @override
  State<DigitalSketchbookPage> createState() => _DigitalSketchbookPageState();
}

class _DigitalSketchbookPageState extends State<DigitalSketchbookPage> {
  final _repaintKey = GlobalKey();

  final List<Stroke> _strokes = [];
  final List<Stroke> _redoStack = [];
  Stroke? _current;

  Color _brushColor = Colors.black;
  double _brushSize = 6;
  bool _eraser = false;
  bool _showGrid = true;
  bool _isDrawing = false;

  final List<Color> _palette = const [
    Colors.black,
    Colors.white,
    Colors.red,
    Colors.orange,
    Colors.amber,
    Colors.yellow,
    Colors.green,
    Colors.teal,
    Colors.cyan,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
    Colors.pink,
    Color(0xFF4DD0E1),
    Color(0xFF795548),
    Color(0xFF607D8B),
  ];

  void _startStroke(Offset pos) {
    setState(() {
      _isDrawing = true;
      _redoStack.clear();
      _current = Stroke(
        color: _eraser ? Colors.transparent : _brushColor,
        size: _brushSize,
        erasing: _eraser,
      )..points.add(pos);
      _strokes.add(_current!);
    });
  }

  void _appendPoint(Offset pos) {
    if (_current == null) return;
    setState(() {
      _current!.points.add(pos);
    });
  }

  void _endStroke() {
    setState(() {
      _isDrawing = false;
      _current = null;
    });
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() {
      _redoStack.add(_strokes.removeLast());
    });
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    setState(() {
      _strokes.add(_redoStack.removeLast());
    });
  }

  void _clearCanvas() {
    setState(() {
      _strokes.clear();
      _redoStack.clear();
      _current = null;
    });
  }

  Future<Uint8List?> _exportPngBytes({double pixelRatio = 3.0}) async {
    try {
      final boundary =
          _repaintKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Export failed: $e');
      return null;
    }
  }

  Future<void> _onExportPressed() async {
    final bytes = await _exportPngBytes();
    if (bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Export failed')));
      }
      return;
    }

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Export Preview (PNG)'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(child: Image.memory(bytes, fit: BoxFit.contain)),
                const SizedBox(height: 12),
                Text(
                  kIsWeb
                      ? 'Tip: In Web, right-click the image and choose "Save image as..."'
                      : 'Tip: Implement platform-specific saving with File I/O.',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Digital Sketchbook'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFfdfcfb), Color(0xFFe2d1c3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            _TopToolbar(
              color: _brushColor,
              size: _brushSize,
              eraser: _eraser,
              palette: _palette,
              onColorChanged: (c) => setState(() => _brushColor = c),
              onSizeChanged: (s) => setState(() => _brushSize = s),
              onToggleEraser: () => setState(() => _eraser = !_eraser),
            ),
            const Divider(height: 1, color: Colors.black26),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Card(
                    elevation: 8,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: RepaintBoundary(
                      key: _repaintKey,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Stack(
                            children: [
                              AnimatedOpacity(
                                opacity: _showGrid ? 1 : 0,
                                duration: const Duration(milliseconds: 400),
                                child: CustomPaint(
                                  size: Size(
                                    constraints.maxWidth,
                                    constraints.maxHeight,
                                  ),
                                  painter: GridPainter(),
                                ),
                              ),
                              Listener(
                                onPointerDown: (e) {
                                  if (e.buttons == 1) {
                                    _startStroke(e.localPosition);
                                  }
                                },
                                onPointerMove: (e) {
                                  if (e.buttons == 1 && _isDrawing) {
                                    _appendPoint(e.localPosition);
                                  }
                                },
                                onPointerUp: (_) => _endStroke(),
                                onPointerCancel: (_) => _endStroke(),
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: SketchPainter(strokes: _strokes),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 80), // space for floating toolbar
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(40),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.grid_on),
              onPressed: () => setState(() => _showGrid = !_showGrid),
            ),
            IconButton(
              icon: const Icon(Icons.undo),
              onPressed: _strokes.isNotEmpty ? _undo : null,
            ),
            IconButton(
              icon: const Icon(Icons.redo),
              onPressed: _redoStack.isNotEmpty ? _redo : null,
            ),
            IconButton(
              icon: Icon(_eraser ? Icons.auto_fix_off : Icons.brush),
              onPressed: () => setState(() => _eraser = !_eraser),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _strokes.isNotEmpty ? _clearCanvas : null,
            ),
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _onExportPressed,
            ),
          ],
        ),
      ),
    );
  }
}

class _TopToolbar extends StatelessWidget {
  final Color color;
  final double size;
  final bool eraser;
  final List<Color> palette;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<double> onSizeChanged;
  final VoidCallback onToggleEraser;

  const _TopToolbar({
    required this.color,
    required this.size,
    required this.eraser,
    required this.palette,
    required this.onColorChanged,
    required this.onSizeChanged,
    required this.onToggleEraser,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          // 🎨 Scrollable Color Palette
          Expanded(
            child: SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemCount: palette.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final c = palette[i];
                  final selected = c.value == color.value && !eraser;
                  return GestureDetector(
                    onTap: () => onColorChanged(c),
                    child: AnimatedScale(
                      scale: selected ? 1.25 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.black26,
                            width: selected ? 3 : 1,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.format_size, size: 18),
          SizedBox(
            width: 140,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
                valueIndicatorTextStyle: const TextStyle(color: Colors.white),
              ),
              child: Slider(
                value: size,
                min: 1,
                max: 40,
                divisions: 39,
                label: size.round().toString(),
                onChanged: onSizeChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Stroke {
  final List<Offset> points = [];
  final Color color;
  final double size;
  final bool erasing;
  Stroke({required this.color, required this.size, this.erasing = false});
}

class SketchPainter extends CustomPainter {
  final List<Stroke> strokes;
  SketchPainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    final recorderPaint = Paint();
    canvas.saveLayer(Offset.zero & size, recorderPaint);

    for (final s in strokes) {
      if (s.points.length < 2) continue;
      final paint = Paint()
        ..color = s.erasing ? Colors.transparent : s.color
        ..strokeWidth = s.size
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true
        ..blendMode = s.erasing ? BlendMode.clear : BlendMode.srcOver;
      final path = _buildSmoothPath(s.points);
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  Path _buildSmoothPath(List<Offset> pts) {
    final path = Path();
    if (pts.isEmpty) return path;
    path.moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);
    return path;
  }

  @override
  bool shouldRepaint(covariant SketchPainter oldDelegate) => true;
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFFDFCFB);
    canvas.drawRect(Offset.zero & size, bg);

    final minor = Paint()
      ..color = const Color(0xFFE5E7EB).withOpacity(0.5)
      ..strokeWidth = 0.8;
    final major = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..strokeWidth = 1.2;

    const minorStep = 20.0;
    const majorEvery = 5;

    for (int i = 0; i <= size.width / minorStep; i++) {
      final x = i * minorStep;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        i % majorEvery == 0 ? major : minor,
      );
    }
    for (int j = 0; j <= size.height / minorStep; j++) {
      final y = j * minorStep;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        j % majorEvery == 0 ? major : minor,
      );
    }

    final shader = ui.Gradient.radial(
      Offset(size.width / 2, size.height / 2),
      math.max(size.width, size.height),
      [Colors.transparent, Colors.black12],
      [0.85, 1.0],
    );
    final vignette = Paint()
      ..shader = shader
      ..blendMode = BlendMode.srcOver;
    canvas.drawRect(Offset.zero & size, vignette);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 🔐 Replace with your own key. For best security, proxy requests via your
/// backend instead of shipping a raw key inside the app.
const String kYouTubeApiKey = "AIzaSyD74eJF6x7GHKMTb0fvtXSIRlRRWoNAxqE"; // TODO

/// Simple YouTube Search + Player page focused on Art Tutorials
/// - Search bar (free text)
/// - Category chips (Drawing, Painting, etc.)
/// - Infinite scroll with nextPageToken
/// - Pull-to-refresh
/// - Built-in YouTube player page
class ArtTutorialsPage extends StatefulWidget {
  const ArtTutorialsPage({super.key});

  @override
  State<ArtTutorialsPage> createState() => _ArtTutorialsPageState();
}

class _ArtTutorialsPageState extends State<ArtTutorialsPage> {
  final _service = YouTubeService(apiKey: kYouTubeApiKey);
  final _scrollController = ScrollController();
  final _searchCtrl = TextEditingController();

  final List<YTVideo> _videos = [];
  String? _nextPageToken;
  bool _loading = false;
  bool _initialLoaded = false;
  String _selectedCategory = 'All';
  String _lastQuery = '';
  String? _error;

  final _categories = const <String>[
    'All',
    'Art Tutorials',
    'Drawing',
    'Painting',
    'Watercolor',
    'Acrylic',
    'Oil Painting',
    'Sketching',
    'Charcoal',
    'Digital Art',
    'Procreate',
    'Photoshop',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Initial load: "Art Tutorials"
    _triggerSearch(forceQuery: 'Art Tutorials');
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !_loading &&
        _nextPageToken != null) {
      _fetchMore();
    }
  }

  Future<void> _triggerSearch({String? forceQuery}) async {
    FocusScope.of(context).unfocus();
    final text = forceQuery ?? _searchCtrl.text.trim();
    final q = _selectedCategory == 'All' ? text : '$text $_selectedCategory';

    setState(() {
      _loading = true;
      _error = null;
      _videos.clear();
      _nextPageToken = null;
      _lastQuery = q.isEmpty ? 'Art Tutorials' : q;
    });

    try {
      final res = await _service.searchVideos(
        query: _lastQuery,
        pageToken: null,
      );
      setState(() {
        _videos.addAll(res.items);
        _nextPageToken = res.nextPageToken;
        _initialLoaded = true;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _fetchMore() async {
    if (_nextPageToken == null) return;
    setState(() => _loading = true);
    try {
      final res = await _service.searchVideos(
        query: _lastQuery,
        pageToken: _nextPageToken,
      );
      setState(() {
        _videos.addAll(res.items);
        _nextPageToken = res.nextPageToken;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('🎨 Art Tutorials'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => _triggerSearch(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _triggerSearch(),
                    decoration: InputDecoration(
                      hintText: 'Search art tutorials (e.g. watercolor roses)',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _triggerSearch,
                  icon: const Icon(Icons.playlist_play),
                  label: const Text('Find'),
                ),
              ],
            ),
          ),

          // Category Chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemBuilder: (_, i) {
                final c = _categories[i];
                final selected = _selectedCategory == c;
                return ChoiceChip(
                  label: Text(c),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = c);
                    _triggerSearch();
                  },
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: _categories.length,
            ),
          ),

          const SizedBox(height: 8),

          // Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _triggerSearch(forceQuery: _lastQuery),
              child: _buildBody(theme),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_error != null) {
      return ListView(
        children: [
          const SizedBox(height: 60),
          Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Failed to load videos.\n$_error',
              textAlign: TextAlign.center,
            ),
          ),
          Center(
            child: FilledButton.icon(
              onPressed: _triggerSearch,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ),
        ],
      );
    }

    if (!_initialLoaded && _loading) {
      return _buildShimmers();
    }

    if (_videos.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 80),
          Center(child: Text('No videos found. Try another search.')),
        ],
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _videos.length + 1,
      itemBuilder: (context, index) {
        if (index == _videos.length) {
          if (_loading) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (_nextPageToken == null) {
            return const SizedBox(height: 24);
          }
          return const SizedBox.shrink();
        }

        final v = _videos[index];
        return _VideoTile(
          video: v,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  YouTubePlayerPage(videoId: v.videoId, title: v.title),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmers() {
    return ListView.separated(
      itemCount: 6,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, __) => const _ShimmerTile(),
    );
  }
}

class _ShimmerTile extends StatelessWidget {
  const _ShimmerTile();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Container(
            width: 140,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 16, color: Colors.black12),
                const SizedBox(height: 8),
                Container(height: 14, width: 180, color: Colors.black12),
                const SizedBox(height: 12),
                Container(height: 12, width: 120, color: Colors.black12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  final YTVideo video;
  final VoidCallback onTap;
  const _VideoTile({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                video.thumbnailUrl,
                width: 140,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 140,
                  height: 80,
                  color: Colors.black12,
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    video.channelTitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.ondemand_video, size: 16),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'youtube.com/watch?v=${video.videoId}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: Colors.black54),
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
    );
  }
}

/// Simple in-app YouTube player screen
class YouTubePlayerPage extends StatefulWidget {
  final String videoId;
  final String title;
  const YouTubePlayerPage({
    super.key,
    required this.videoId,
    required this.title,
  });

  @override
  State<YouTubePlayerPage> createState() => _YouTubePlayerPageState();
}

class _YouTubePlayerPageState extends State<YouTubePlayerPage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(autoPlay: true, mute: false),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          YoutubePlayer(
            controller: _controller,
            showVideoProgressIndicator: true,
          ),
          Expanded(child: Center(child: Text('Enjoy learning! 🎨'))),
        ],
      ),
    );
  }
}

/// =====================
/// Data layer
/// =====================
class YouTubeService {
  final String apiKey;
  YouTubeService({required this.apiKey});

  static const _base = 'https://www.googleapis.com/youtube/v3/search';

  Future<SearchResponse> searchVideos({
    required String query,
    String? pageToken,
    int maxResults = 20,
  }) async {
    if (apiKey.isEmpty || apiKey.contains('YOUR_YOUTUBE_API_KEY_HERE')) {
      throw Exception('Missing YouTube API key. Please set kYouTubeApiKey.');
    }

    final uri = Uri.parse(_base).replace(
      queryParameters: {
        'key': apiKey,
        'q': query.isEmpty ? 'Art Tutorials' : query,
        'part': 'snippet',
        'type': 'video',
        'maxResults': maxResults.toString(),
        if (pageToken != null) 'pageToken': pageToken,
        // Filter tweaks (optional):
        'videoEmbeddable': 'true',
        'safeSearch': 'moderate',
        'relevanceLanguage': 'en',
      },
    );

    final r = await http.get(uri);
    if (r.statusCode != 200) {
      throw Exception('YouTube API error: ${r.statusCode} ${r.body}');
    }

    final jsonMap = json.decode(r.body) as Map<String, dynamic>;
    final itemsJson = (jsonMap['items'] as List).cast<Map<String, dynamic>>();

    final items = itemsJson
        .map((e) => YTVideo.fromJson(e))
        .where((v) => v.videoId.isNotEmpty)
        .toList();

    return SearchResponse(
      items: items,
      nextPageToken: jsonMap['nextPageToken'] as String?,
    );
  }
}

class SearchResponse {
  final List<YTVideo> items;
  final String? nextPageToken;
  SearchResponse({required this.items, this.nextPageToken});
}

class YTVideo {
  final String videoId;
  final String title;
  final String channelTitle;
  final String thumbnailUrl;

  YTVideo({
    required this.videoId,
    required this.title,
    required this.channelTitle,
    required this.thumbnailUrl,
  });

  factory YTVideo.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as Map<String, dynamic>?;
    final snippet = json['snippet'] as Map<String, dynamic>?;

    final thumbs = (snippet?['thumbnails'] ?? {}) as Map<String, dynamic>;
    final high =
        (thumbs['high'] ?? thumbs['medium'] ?? thumbs['default'] ?? {})
            as Map<String, dynamic>;

    return YTVideo(
      videoId: (id?['videoId'] ?? '') as String,
      title: (snippet?['title'] ?? '') as String,
      channelTitle: (snippet?['channelTitle'] ?? '') as String,
      thumbnailUrl: (high['url'] ?? '') as String,
    );
  }
}

class AIArtIdeasPage extends StatefulWidget {
  const AIArtIdeasPage({super.key});

  @override
  State<AIArtIdeasPage> createState() => _AIArtIdeasPageState();
}

class _AIArtIdeasPageState extends State<AIArtIdeasPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final bool _showBuilder = false;
  List<String> _favorites = [];
  bool _showGrid = false;
  bool _eraser = false;

  // For your drawing canvas (placeholder)
  final List<dynamic> _strokes = [];
  final List<dynamic> _redoStack = [];

  final List<Map<String, dynamic>> artIdeas = [
    {
      "title": "Fantasy Landscape",
      "prompt": "A magical forest with glowing trees",
    },
    {"title": "Cyberpunk City", "prompt": "A neon-lit futuristic street"},
    {
      "title": "Abstract Art",
      "prompt": "Colorful geometric shapes and patterns",
    },
    {
      "title": "Portrait Style",
      "prompt": "A detailed renaissance-style portrait",
    },
  ];

  final List<String> tags = [
    "Fantasy",
    "Cyberpunk",
    "Abstract",
    "Portrait",
    "Nature",
    "Sci-Fi",
  ];

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _saveStaticIdeasToFirebase();
   _loadIdeas().then((firebaseIdeas) {
      setState(() {
        artIdeas.addAll(firebaseIdeas); // ✅ merge static + firebase
      });
    });

    // Fade-in animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// ✅ Firebase se ideas load
  Future<List<Map<String, dynamic>>> _loadIdeas() async {
    final snapshot = await FirebaseFirestore.instance.collection("ai_art_ideas").get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  /// ✅ Static ideas ko Firebase me push (agar already na ho)
  Future<void> _saveStaticIdeasToFirebase() async {
    final collection = FirebaseFirestore.instance.collection("ai_art_ideas");
    final snapshot = await collection.get();

    for (var idea in artIdeas) {
      bool alreadyExists = snapshot.docs.any((doc) => doc["title"] == idea["title"]);
      if (!alreadyExists) {
        await collection.add(idea);
      }
    }
  }

  // ⭐ Firestore se favorites fetch
  Future<void> _loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("favorites")
        .get();

    setState(() {
      _favorites = snapshot.docs.map((doc) => doc["prompt"] as String).toList();
    });
  }

  // Future<void> _loadFavorites() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() => _favorites = prefs.getStringList("favorites") ?? []);
  // }

  // Future<void> _toggleFav(String prompt) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     if (_favorites.contains(prompt)) {
  //       _favorites.remove(prompt);
  //     } else {
  //       _favorites.add(prompt);
  //     }
  //   });
  //   await prefs.setStringList("favorites", _favorites);
  // }

  // ⭐ Firestore me add/remove favorites
  // Future<void> _toggleFav(String prompt) async {
  //   final user = FirebaseAuth.instance.currentUser;
  //   if (user == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Please login to save favorites")),
  //     );
  //     return;
  //   }

  // ⭐ Firestore me add/remove favorites
  Future<void> _toggleFav(String prompt) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to save favorites")),
      );
      return;
    }

    final favRef = FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("favorites");

    if (_favorites.contains(prompt)) {
      // remove
      final query = await favRef.where("prompt", isEqualTo: prompt).get();
      for (var doc in query.docs) {
        await favRef.doc(doc.id).delete();
      }
      setState(() => _favorites.remove(prompt));
    } else {
      // add
      await favRef.add({
        "prompt": prompt,
        "createdAt": FieldValue.serverTimestamp(),
      });
      setState(() => _favorites.add(prompt));
    }
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Copied to clipboard")));
  }

  // void _copy(String text) {
  //   Clipboard.setData(ClipboardData(text: text));
  //   ScaffoldMessenger.of(
  //     context,
  //   ).showSnackBar(const SnackBar(content: Text("Copied to clipboard")));
  // }

  void _share(String text) {
    Share.share(text);
  }

  // Placeholder methods for drawing toolbar
  void _undo() {}
  void _redo() {}
  void _clearCanvas() {}
  void _onExportPressed() {}

  @override
  Widget build(BuildContext context) {
    final filteredIdeas = artIdeas.where((idea) {
      final query = _searchController.text.toLowerCase();
      return idea["title"].toLowerCase().contains(query) ||
          idea["prompt"].toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        // ⭐ Back button
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "AI Art Ideas",
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: AnimatedGradientBg(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  _searchBox(),
                  const SizedBox(height: 14),
                  _tagsRow(),
                  const SizedBox(height: 14),

                 // ✅ Firebase StreamBuilder (live updates)
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("ai_art_ideas")
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData) {
                        return _emptyState();
                      }

                      // 🔹 Merge Firebase + static list
                      final firebaseIdeas = snapshot.data!.docs
                          .map((doc) => doc.data() as Map<String, dynamic>)
                          .toList();

                      final allIdeas = [
                        ...artIdeas, // static
                        ...firebaseIdeas, // firebase live
                      ];

                      final filteredIdeas = allIdeas.where((idea) {
                        final query = _searchController.text.toLowerCase();
                        return idea["title"]
                                .toString()
                                .toLowerCase()
                                .contains(query) ||
                            idea["description"]
                                .toString()
                                .toLowerCase()
                                .contains(query) ||
                            idea["prompt"]
                                ?.toString()
                                .toLowerCase()
                                .contains(query) == true;
                      }).toList();

                      if (filteredIdeas.isEmpty) {
                        return _emptyState();
                      }

                      return ListView(
                           physics: const BouncingScrollPhysics(),
                        children: [
                          if (_showBuilder) _builderCard(),
                          const SizedBox(height: 14),
                          ...filteredIdeas.asMap().entries.map(
                                (entry) => _animatedIdeaCard(
                                  entry.value,
                                  entry.key,
                                ),
                              ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),

     // Floating toolbar overlay
    bottomNavigationBar: _strokes.isNotEmpty
        ? Padding(
            padding: const EdgeInsets.only(bottom: 70, left: 16, right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(40),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.grid_on),
                    onPressed: () => setState(() => _showGrid = !_showGrid),
                  ),
                  IconButton(
                    icon: const Icon(Icons.undo),
                    onPressed: _strokes.isNotEmpty ? _undo : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.redo),
                    onPressed: _redoStack.isNotEmpty ? _redo : null,
                  ),
                  IconButton(
                    icon: Icon(_eraser ? Icons.auto_fix_off : Icons.brush),
                    onPressed: () => setState(() => _eraser = !_eraser),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _strokes.isNotEmpty ? _clearCanvas : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.download),
                    onPressed: _onExportPressed,
                  ),
                ],
              ),
            ),
          )
        : null,

    // Favorites FAB
    floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    floatingActionButton: FloatingActionButton(
      backgroundColor: Colors.deepPurpleAccent,
      child: const Icon(Icons.favorite),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FavoritesPage(favorites: _favorites),
          ),
        );
      },
    ),
  );
}

  // 🔎 Search Box
  Widget _searchBox() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: "Search art ideas...",
        prefixIcon: const Icon(Icons.search, color: Colors.grey),
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // 🏷 Tags Row
  Widget _tagsRow() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tags.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => ChoiceChip(
          label: Text(tags[i]),
          selected: _searchController.text == tags[i],
          onSelected: (_) => setState(() => _searchController.text = tags[i]),
          selectedColor: Colors.deepPurpleAccent.withOpacity(0.8),
          backgroundColor: Colors.white.withOpacity(0.7),
          labelStyle: TextStyle(
            fontWeight: FontWeight.w500,
            color: _searchController.text == tags[i]
                ? Colors.white
                : Colors.black87,
          ),
        ),
      ),
    );
  }

  // 🏗 Prompt Builder
  Widget _builderCard() {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "🎨 Build Your Prompt",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              hintText: "Type your custom art idea...",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade100,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.auto_fix_high),
            label: const Text("Generate"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurpleAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // 💡 Animated Idea Card
  Widget _animatedIdeaCard(Map<String, dynamic> idea, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 120)),
      curve: Curves.easeOut,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 20),
            child: _ideaCard(idea),
          ),
        );
      },
    );
  }

  // 💡 Idea Card
  Widget _ideaCard(Map<String, dynamic> idea) {
    return GestureDetector(
      onTap: () => _openIdea(idea["title"], idea["prompt"]),
      child: _glassCard(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.deepPurpleAccent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.brush,
                size: 28,
                color: Colors.deepPurpleAccent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    idea["title"],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    idea["prompt"],
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _toggleFav(idea["prompt"]),
              icon: Icon(
                _favorites.contains(idea["prompt"])
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🌟 Glass Effect Card
  Widget _glassCard({required Widget child, EdgeInsetsGeometry? margin}) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  // 🌸 Empty State
  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: Colors.white70),
          const SizedBox(height: 16),
          Text(
            "No results found",
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  // 📖 Open Idea BottomSheet
  void _openIdea(String title, String prompt) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        builder: (_, controller) => _glassCard(
          child: SingleChildScrollView(
            controller: controller,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                SelectableText(prompt, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton.filled(
                      onPressed: () => _copy(prompt),
                      icon: const Icon(Icons.copy),
                    ),
                    IconButton.filled(
                      onPressed: () => _share(prompt),
                      icon: const Icon(Icons.share),
                    ),
                    IconButton.filled(
                      onPressed: () => _toggleFav(prompt),
                      icon: Icon(
                        _favorites.contains(prompt)
                            ? Icons.favorite
                            : Icons.favorite_border,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 🌈 Animated Gradient Background
class AnimatedGradientBg extends StatefulWidget {
  final Widget child;
  const AnimatedGradientBg({super.key, required this.child});

  @override
  State<AnimatedGradientBg> createState() => _AnimatedGradientBgState();
}

class _AnimatedGradientBgState extends State<AnimatedGradientBg> {
  final List<List<Color>> gradients = [
    [Colors.purple, Colors.deepPurpleAccent],
    [Colors.blueAccent, Colors.cyan],
    [Colors.pinkAccent, Colors.orangeAccent],
    [Colors.green, Colors.tealAccent],
  ];
  int index = 0;

  @override
  void initState() {
    super.initState();
    _cycleGradient();
  }

  void _cycleGradient() {
    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      setState(() => index = (index + 1) % gradients.length);
      _cycleGradient();
    });
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      duration: const Duration(seconds: 3),
      tween: ColorTween(
        begin: gradients[index][0],
        end: gradients[(index + 1) % gradients.length][0],
      ),
      builder: (_, Color? color, __) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color!, gradients[index][1]],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

// 🌟 Favorites Page
class FavoritesPage extends StatelessWidget {
  final List<String> favorites;
  const FavoritesPage({super.key, required this.favorites});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Favorites"),
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: favorites.isEmpty
          ? const Center(
              child: Text(
                "No favorites yet",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (_, i) =>
                  Card(child: ListTile(title: Text(favorites[i]))),
            ),
    );
  }
}
