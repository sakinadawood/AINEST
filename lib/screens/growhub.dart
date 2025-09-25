import 'package:ainest/screens/upgrade_modal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:confetti/confetti.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:flutter_animate/flutter_animate.dart'; // ✅ animate() & .ms
import 'package:collection/collection.dart'; // ✅ mapIndexed()
import 'package:url_launcher/url_launcher.dart';
// import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

// // mapIndexed ke liye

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

class LearnSplash extends StatefulWidget {
  const LearnSplash({super.key});

  @override
  State<LearnSplash> createState() => _LearnSplashState();
}

class _LearnSplashState extends State<LearnSplash> {
  

  @override
  Widget build(BuildContext context) {
   return const LearnOnboarding();
  }
}

class LearnOnboarding extends StatelessWidget {
  const LearnOnboarding({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF4), // light warm background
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
                      colors: [
                        Color(0xFFFFE082),
                        Color(0xFFF57C00),
                      ], // yellow to orange
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
                // GrowHub learning animation
                Lottie.asset('assets/lottie/Learning.json', height: 300),
                const Positioned(
                  top: 40,
                  right: 20,
                  child: Icon(Icons.school, color: Colors.deepOrange, size: 36),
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
                          'Welcome to GrowHub',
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
                          'Learn something new every day in just 5 minutes!',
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
                              builder: (_) => const GrowHubPage(),
                            ),
                          );
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFFFE082),
                                Color(0xFFF57C00),
                              ], // yellow-orange
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.deepOrangeAccent,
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
                  child: Icon(Icons.lightbulb, color: Colors.amber, size: 32),
                ),
                const Positioned(
                  right: 20,
                  bottom: 20,
                  child: Icon(
                    Icons.menu_book,
                    color: Colors.deepOrange,
                    size: 30,
                  ),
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
        ],
      ),
    );
  }
}

class GrowHubPage extends StatefulWidget {
  const GrowHubPage({super.key});

  @override
  State<GrowHubPage> createState() => _GrowHubPageState();
}

class _GrowHubPageState extends State<GrowHubPage> {
  bool isDarkMode = false;
  int streak = 0;
  late Timer _timer;

  // final List<String> quotes = [
  //   "“Learn something new every day.” 📚",
  //   "“5 minutes of learning, a lifetime of benefit.” ⏳",
  //   "“Knowledge is the best investment.” 💡",
  //   "“Small steps lead to big growth.” 🌱",
  //   "“Stay curious, keep growing.” 🔍",
  // ];

  List<String> quotes = [];

  int currentQuoteIndex = 0;
  bool is_premium = false;

  final List<Map<String, String>> features = [
    {"emoji": "⚡", "title": "5-Min AI Learning"},
    {"emoji": "🔖", "title": "Saved Articles"},
    {"emoji": "📊", "title": "Progress Tracker"},
    {"emoji": "🔥", "title": "Daily Challenge"},
    {"emoji": "📚", "title": "Topic Library"},
  ];

  @override
  void initState() {
    super.initState();
    _loadStreakFromFirestore();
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

  Future<void> _loadStreakFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('learnstreaks')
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

  Future<void> _completeTask() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('learnstreaks')
        .doc('streakData');

    final doc = await docRef.get();
    final now = DateTime.now();

    if (doc.exists) {
      final lastCompleted = (doc['lastCompleted'] as Timestamp).toDate();
      final diff = now.difference(lastCompleted).inDays;

      if (diff == 1) {
        streak = doc['streak'] + 1;
      } else if (diff > 1) {
        streak = 1;
      }

      await docRef.update({'streak': streak, 'lastCompleted': now});
    } else {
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
          'https://api.quotable.io/quotes?tags=educational|wisdom&limit=5',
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
          quotes.add(
            "“Learn something new every day. Knowledge is the best investment.”",
          );
        });
      }
    } catch (e) {
      setState(() {
        quotes.add("“5 minutes of learning, a lifetime of benefit.”");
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
                "Unlock exclusive features like the Topic Library by upgrading to Premium.",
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        height: screenHeight, // 👈 yeh line add ki
        width: double.infinity, // puri width le
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [Colors.deepOrange.shade900, Colors.amber.shade800]
                : [Colors.orange.shade50, Colors.yellow.shade100],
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
                          color: Colors.orange.withOpacity(0.1),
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
                              : Colors.deepOrange.shade700,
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
                        "Welcome to GrowHub 🌱",
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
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
                        Icons.school,
                        size: screenWidth * 0.06,
                        color: isDarkMode
                            ? Colors.amberAccent
                            : Colors.deepOrange,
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
                      onPressed: _completeTask,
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
                        "Mark Learned",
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
                        final isPremiumFeature =
                            item["title"] == "Topic Library";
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
                                case "5-Min AI Learning":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const FiveMinAiLearningPage(),
                                    ),
                                  );
                                  break;
                                case "Saved Articles":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const LearningArticlesPage(),
                                    ),
                                  );
                                  break;
                                case "Progress Tracker":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ProgressTrackerPage(),
                                    ),
                                  );
                                  break;
                                case "Daily Challenge":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const DailyChallengePage(),
                                    ),
                                  );
                                  break;
                                case "Topic Library":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const LearningVideosPage(),
                                    ),
                                  );
                                  break;
                                default:
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "${item["title"]} coming soon",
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

class FiveMinAiLearningPage extends StatefulWidget {
  const FiveMinAiLearningPage({super.key});

  @override
  State<FiveMinAiLearningPage> createState() => _FiveMinAiLearningPageState();
}

class _FiveMinAiLearningPageState extends State<FiveMinAiLearningPage> {
  bool loading = true;
  bool error = false;
  List<dynamic> questions = [];
  int index = 0;
  String? selected;
  int score = 0;
  int bestScore = 0;
  int streak = 0;
  bool showResult = false;

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
    _loadLocalStats("fiveMin");
    _fetchQuiz();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

Future<void> _saveResultToFirebase() async {
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return; // agar user login nahi hai

    final total = questions.length;
    final percent = ((score / total) * 100).round();

    await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('quizResults').add({
      'uid': user.uid,
      'email': user.email,
      'score': score,
      'total': total,
      'accuracy': percent,
      'streak': streak,
      'bestScore': bestScore,
      'timestamp': FieldValue.serverTimestamp(),
    });
  } catch (e) {
    debugPrint("❌ Error saving result: $e");
  }
}

Future<void> _loadLocalStats(String quizId) async {
  final p = await SharedPreferences.getInstance();
  setState(() {
    bestScore = p.getInt('${quizId}_bestScore') ?? 0;
    streak = p.getInt('${quizId}_streak') ?? 0;
  });
}

Future<void> _saveLocalStats(String quizId) async {
  final p = await SharedPreferences.getInstance();
  await p.setInt('${quizId}_bestScore', bestScore);
  await p.setInt('${quizId}_streak', streak);
}

  // Future<void> _loadLocalStats() async {
  //   final p = await SharedPreferences.getInstance();
  //   setState(() {
  //     bestScore = p.getInt('fiveMin_bestScore') ?? 0;
  //     streak = p.getInt('fiveMin_streak') ?? 0;
  //   });
  // }

  // Future<void> _saveLocalStats() async {
  //   final p = await SharedPreferences.getInstance();
  //   await p.setInt('fiveMin_bestScore', bestScore);
  //   await p.setInt('fiveMin_streak', streak);
  // }

  Future<void> _fetchQuiz() async {
    setState(() {
      loading = true;
      error = false;
      questions = [];
      index = 0;
      score = 0;
      selected = null;
      showResult = false;
    });

    try {
      final url = Uri.parse(
        'https://gist.githubusercontent.com/sakinadawood/901c3487865e0ced83b1673a831b6563/raw/c6db33e6e66203582e40fbafbea93c243b710a92/quiz.json',
      );

      final res = await http.get(url).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List && data.isNotEmpty) {
          data.shuffle();
          setState(() {
            questions = data;
            loading = false;
          });
        } else {
          setState(() {
            loading = false;
            error = true;
          });
        }
      } else {
        setState(() {
          loading = false;
          error = true;
        });
      }
    } catch (e) {
      setState(() {
        loading = false;
        error = true;
      });
    }
  }

  void _selectOption(String option) {
    if (showResult) return;
    final correct = questions[index]['correct'];
    setState(() {
      selected = option;
      if (option == correct) score++;
      showResult = true;
    });
  }

  void _next() {
    if (index < questions.length - 1) {
      setState(() {
        index++;
        selected = null;
        showResult = false;
      });
    } else {
      _showSummary();
    }
  }

  Future<void> _showSummary() async {
    final total = questions.length;
    final percent = ((score / total) * 100).round();

    if (score > bestScore) bestScore = score;

    bool streakIncreased = false;
    if (percent >= 60) {
      streak += 1;
      streakIncreased = true;
    }
    await _saveLocalStats("fiveMin");

    // ✅ Firebase pe save karo
  await _saveResultToFirebase();

    if (streakIncreased) {
      _confettiController.play();
    }

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange.shade100, Colors.deepOrange.shade200],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "🎯 Result Summary",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _statChip(Icons.check_circle, "Score", "$score / $total"),
                  const SizedBox(width: 8),
                  _statChip(Icons.percent, "Accuracy", "$percent%"),
                  const SizedBox(width: 8),
                  _statChip(Icons.local_fire_department, "Streak", "$streak"),
                ],
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: score / total,
                minHeight: 12,
                backgroundColor: Colors.white.withOpacity(0.4),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.deepOrangeAccent,
                ),
              ).animate().slideX(duration: 500.ms),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _fetchQuiz();
                      },
                      icon: const Icon(Icons.autorenew),
                      label: const Text("Next Set"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          index = 0;
                          score = 0;
                          selected = null;
                          showResult = false;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                      ),
                      icon: const Icon(Icons.replay),
                      label: const Text("Retake"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                label: const Text("Close"),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedContainer(
          duration: const Duration(seconds: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange.shade50, Colors.pink.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
         appBar: AppBar(
  title: const Text("5-Min AI Learning"),
  flexibleSpace: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFFFE082), Color(0xFFF57C00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  ),


            actions: [
              IconButton(
                tooltip: "Refresh",
                onPressed: _fetchQuiz,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _fetchQuiz,
            child: loading
                ? _Loading()
                : error
                ? _Error(onRetry: _fetchQuiz)
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _header(
                        score: score,
                        total: questions.length,
                        best: bestScore,
                        streak: streak,
                      ),
                      const SizedBox(height: 12),
                      _questionCard(
                        data: questions[index],
                        selected: selected,
                        showResult: showResult,
                        onSelect: _selectOption,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await _saveResultToFirebase(); // ✅ Firebase save
                                _showSummary();
                              },
                              icon: const Icon(Icons.assignment_turned_in),
                              label: const Text("Finish Now"),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: showResult ? _next : null,
                              icon: const Icon(Icons.navigate_next),
                              label: Text(
                                index == questions.length - 1
                                    ? "Summary"
                                    : "Next",
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepOrange,
                              ),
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
            blastDirection: pi / 2,
            emissionFrequency: 0.05,
            numberOfParticles: 25,
            gravity: 0.1,
          ),
        ),
      ],
    );
  }

  Widget _header({
    required int score,
    required int total,
    required int best,
    required int streak,
  }) {
    final percent = total == 0 ? 0 : ((score / total) * 100).round();
    return GlassmorphicContainer(
      width: double.infinity,
      height: 80,
      borderRadius: 20,
      blur: 15,
      alignment: Alignment.center,
      border: 1,
      linearGradient: LinearGradient(
        colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.05)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderGradient: LinearGradient(
        colors: [Colors.orange.withOpacity(0.5), Colors.pink.withOpacity(0.5)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _pill(Icons.score, "Score", "$score/$total"),
          _pill(Icons.percent, "Accuracy", "$percent%"),
          _pill(Icons.emoji_events, "Best", "$best"),
          _pill(Icons.local_fire_department, "Streak", "$streak"),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms);
  }

  Widget _pill(IconData icon, String title, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: Colors.deepOrange),
        Text(
          title,
          style: const TextStyle(fontSize: 10, color: Colors.black54),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _questionCard({
    required Map<String, dynamic> data,
    required String? selected,
    required bool showResult,
    required ValueChanged<String> onSelect,
  }) {
    final q = data['question'] as String;
    final options = List<String>.from(data['options'] as List);
    final correct = data['correct'] as String;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              q,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ).animate().slideX(),
            const SizedBox(height: 12),
            ...options.mapIndexed((i, opt) {
              final isCorrect = (opt == correct);
              final isSelected = (opt == selected);

              Color bg = Colors.grey.shade100;
              Color border = Colors.black12;
              IconData? icon;

              if (showResult) {
                if (isCorrect) {
                  bg = Colors.green.shade100;
                  border = Colors.green.shade300;
                  icon = Icons.check_circle;
                } else if (isSelected && !isCorrect) {
                  bg = Colors.red.shade100;
                  border = Colors.red.shade300;
                  icon = Icons.cancel;
                }
              } else if (isSelected) {
                bg = Colors.orange.shade50;
                border = Colors.orange.shade200;
              }

              return InkWell(
                onTap: () => onSelect(opt),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          color: isCorrect ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(child: Text(opt)),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: (i * 200).ms);
            }),
            if (showResult)
              Text(
                selected == correct
                    ? "Great! Correct answer 🎉"
                    : "Correct: $correct",
                style: TextStyle(
                  color: selected == correct
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(IconData i, String t, String v) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(i, color: Colors.deepOrange),
            Text(t, style: const TextStyle(fontSize: 12)),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: List.generate(3, (i) {
        return Container(
          height: 120,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(16),
          ),
        ).animate().shimmer(duration: 800.ms);
      }),
    );
  }
}

class _Error extends StatelessWidget {
  final VoidCallback onRetry;
  const _Error({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.deepOrange),
            const SizedBox(height: 8),
            const Text(
              "Couldn’t load quiz. Check connection.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text("Retry"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// -------------------------
/// Model
/// -------------------------
class SavedArticle {
  final String id;
  final String title;
  final String url;
  final String description;
  final String source;
  final DateTime dateSaved;
  final String category;
  final String? imageUrl;
  final bool is_premium;
  final String content; 

  SavedArticle({
    required this.id,
    required this.title,
    required this.url,
    required this.description,
    required this.source,
    required this.dateSaved,
    required this.category,
    this.imageUrl,
    this.is_premium = false,
    required this.content,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'url': url,
    'description': description,
    'source': source,
    'dateSaved': dateSaved.toIso8601String(),
    'category': category,
    'imageUrl': imageUrl,
    'is_premium': is_premium,
  };

  factory SavedArticle.fromMap(Map<String, dynamic> map) => SavedArticle(
    id: map['id'],
    title: map['title'],
    url: map['url'],
    description: map['description'],
    source: map['source'],
    dateSaved: DateTime.parse(map['dateSaved']),
    category: map['category'],
    imageUrl: map['imageUrl'],
    is_premium: map['is_premium'] ?? false,
    content: map['content'] ?? "",
  );
}

/// -------------------------
/// Learning Articles Page
/// -------------------------
class LearningArticlesPage extends StatefulWidget {
  const LearningArticlesPage({super.key});

  @override
  State<LearningArticlesPage> createState() => _LearningArticlesPageState();
}

class _LearningArticlesPageState extends State<LearningArticlesPage> {
  static const _storageKey = 'saved_learning_articles';
  List<SavedArticle> _saved = [];
  List<SavedArticle> _apiArticles = [];
  List<SavedArticle> _filteredArticles = [];
  bool _loading = true;
  bool is_premium = false; // 🔑 set this from user plan

  final List<String> _categories = [
    "flutter",
    "dart",
    "firebase",
    "javascript",
  ];
  String _selectedCategory = "flutter";
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _loadApi();
    _checkPremiumStatus();
  }

  Future<void> _checkPremiumStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (doc.exists) {
      setState(() {
        is_premium =
            doc['is_premium'] ??
            false; // make sure your Firestore has this field
      });
    }
  }

  /// Load API Articles (Dev.to API)
  Future<void> _loadApi() async {
    setState(() {
      _loading = true;
      _filteredArticles = [];
    });

    final url = Uri.parse("https://dev.to/api/articles?tag=$_selectedCategory");

    try {
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        _apiArticles = data.map((e) {
          return SavedArticle(
            id: e['id'].toString(),
            title: e['title'] ?? 'Untitled',
            url: "https://dev.to/api/articles/${e['id']}",
            description: e['description'] ?? 'No description',
            source: e['user']?['username'] ?? 'Dev.to',
            dateSaved: DateTime.now(),
            category: _selectedCategory,
            imageUrl: e['cover_image'],
            content: e['content'] ?? "No Content",
          );
        }).toList();
        _applyFilters();
      } else {
        setState(() => _loading = false);
        _showSnack("Error: ${res.statusCode}");
      }
    } catch (e) {
      setState(() => _loading = false);
      _showSnack("Error: $e");
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredArticles = _apiArticles
          .where(
            (a) =>
                a.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                a.description.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
          )
          .toList();
      _loading = false;
    });
  }

  /// Load saved from local storage
  /// 
  // Future<void> _loadSaved() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final raw = prefs.getString(_storageKey);
  //   if (raw != null) {
  //     final List list = jsonDecode(raw);
  //     setState(() {
  //       _saved = list.map((e) => SavedArticle.fromMap(e)).toList();
  //     });
  //   }
  // }

  Future<void> _loadSaved() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('saved_articles')
      .get();

  setState(() {
    _saved = snapshot.docs.map((doc) => SavedArticle.fromMap(doc.data())).toList();
  });
}

Future<void> _toggleSave(SavedArticle a) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final ref = FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('saved_articles')
      .doc(a.id);

  final doc = await ref.get();

  if (doc.exists) {
    // ❌ Remove
    await ref.delete();
    setState(() {
      _saved.removeWhere((e) => e.id == a.id);
    });
  } else {
    // ✅ Save
    await ref.set(a.toMap());
    setState(() {
      _saved.insert(0, a);
    });
  }
}

  /// Save/Unsave
  // Future<void> _toggleSave(SavedArticle a) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final exists = _saved.any((e) => e.id == a.id);

  //   setState(() {
  //     if (exists) {
  //       _saved.removeWhere((e) => e.id == a.id);
  //     } else {
  //       _saved.insert(0, a);
  //     }
  //   });

  //   await prefs.setString(
  //     _storageKey,
  //     jsonEncode(_saved.map((e) => e.toMap()).toList()),
  //   );
  // }

  // bool _isSaved(SavedArticle a) => _saved.any((e) => e.id == a.id);

  bool _isSaved(SavedArticle a) {
  return _saved.any((e) => e.id == a.id);
}

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _showSnack("Could not open link");
    }
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Premium Article"),
          content: const Text(
            "This article is available only for Premium users. Upgrade now to unlock it!",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showUpgradeModal();
              },
              child: const Text("Upgrade"),
            ),
          ],
        );
      },
    );
  }

  void _showUpgradeModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Upgrade to Premium",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "Unlock exclusive articles and features by upgrading to Premium.",
              ),
              const Spacer(),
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
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text("Upgrade Now"),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final headlineStyle = GoogleFonts.poppins(
      fontSize: 20,
      fontWeight: FontWeight.bold,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text("📚 Learning Articles", style: headlineStyle),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFE082), Color(0xFFF57C00)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SavedArticlesPage()),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // 🔍 Modern Search Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: "Search articles...",
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: (value) {
                    _searchQuery = value;
                    _applyFilters();
                  },
                ),
              ),
              // 📂 Categories
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, i) {
                    final cat = _categories[i];
                    final selected = cat == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: ChoiceChip(
                        label: Text(cat.toUpperCase()),
                        selected: selected,
                        onSelected: (_) {
                          setState(() => _selectedCategory = cat);
                          _loadApi();
                        },
                        selectedColor: Colors.orangeAccent,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.black,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _filteredArticles.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset("assets/lottie/empty.json", height: 160),
                  const SizedBox(height: 10),
                  Text(
                    "No articles found",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadApi,
              child: ListView.builder(
                itemCount: _filteredArticles.length,
                itemBuilder: (context, i) {
                  final a = _filteredArticles[i];
                  final saved = _isSaved(a);

                  final isLocked = a.is_premium && !is_premium;

                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          isLocked ? Colors.grey.shade200 : Colors.blue.shade50,
                          isLocked
                              ? Colors.grey.shade300
                              : Colors.purple.shade50,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: a.imageUrl != null
                                ? Image.network(
                                    a.imageUrl!,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(
                                    Icons.article,
                                    size: 40,
                                    color: Colors.blue,
                                  ),
                          ),
                          title: Text(
                            a.title,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isLocked ? Colors.grey : Colors.black,
                            ),
                          ),
                          subtitle: Text(
                            a.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: isLocked ? Colors.grey : Colors.black87,
                            ),
                          ),
                          onTap: () {
                            if (isLocked) {
                              _showUpgradeDialog();
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ArticleDetailPage(
                                    article: a,
                                    saved: saved,
                                    onToggleSave: () => _toggleSave(a),
                                  ),
                                ),
                              );
                            }
                          },
                          trailing: isLocked
                              ? null
                              : IconButton(
                                  icon: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    child: saved
                                        ? const Icon(
                                            Icons.bookmark,
                                            key: ValueKey("saved"),
                                            color: Colors.orangeAccent,
                                          )
                                        : const Icon(
                                            Icons.bookmark_border,
                                            key: ValueKey("unsaved"),
                                            color: Colors.black54,
                                          ),
                                  ),
                                  onPressed: () => _toggleSave(a),
                                ),
                        ),
                        if (isLocked)
                          const Positioned(
                            top: 12,
                            right: 12,
                            child: Icon(
                              Icons.lock,
                              color: Colors.grey,
                              size: 22,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}

/// -------------------------
/// Saved Articles Page
/// -------------------------
class SavedArticlesPage extends StatefulWidget {
  const SavedArticlesPage({super.key});

  @override
  State<SavedArticlesPage> createState() => _SavedArticlesPageState();
}

class _SavedArticlesPageState extends State<SavedArticlesPage> {
  static const _storageKey = 'saved_learning_articles';
  List<SavedArticle> _saved = [];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('saved_articles')
      .get();

  setState(() {
    _saved = snapshot.docs.map((doc) => SavedArticle.fromMap(doc.data())).toList();
  });
}


  // Future<void> _loadSaved() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final raw = prefs.getString(_storageKey);
  //   if (raw != null) {
  //     final List list = jsonDecode(raw);
  //     setState(() {
  //       _saved = list.map((e) => SavedArticle.fromMap(e)).toList();
  //     });
  //   }
  // }

  Future<void> _deleteArticle(SavedArticle a) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('saved_articles')
      .doc(a.id)
      .delete();

  setState(() {
    _saved.removeWhere((e) => e.id == a.id);
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Article deleted")),
  );
}

  // Future<void> _deleteArticle(SavedArticle a) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     _saved.removeWhere((e) => e.id == a.id);
  //   });
  //   await prefs.setString(
  //     _storageKey,
  //     jsonEncode(_saved.map((e) => e.toMap()).toList()),
  //   );
  //   ScaffoldMessenger.of(
  //     context,
  //   ).showSnackBar(const SnackBar(content: Text("Article deleted")));
  // }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🔖 Saved Articles"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFE082), Color(0xFFF57C00)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: _saved.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset("assets/lottie/empty.json", height: 160),
                  const SizedBox(height: 10),
                  Text(
                    "No saved articles yet.",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _saved.length,
              itemBuilder: (context, i) {
                final a = _saved[i];
                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [Colors.purple.shade50, Colors.blue.shade50],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: a.imageUrl != null
                          ? Image.network(
                              a.imageUrl!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            )
                          : const Icon(
                              Icons.article,
                              size: 40,
                              color: Colors.blue,
                            ),
                    ),
                    title: Text(
                      a.title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      a.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _openUrl(a.url),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteArticle(a),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class ArticleDetailPage extends StatelessWidget {
  final SavedArticle article;
  final bool saved;
  final VoidCallback onToggleSave;

  const ArticleDetailPage({
    super.key,
    required this.article,
    required this.saved,
    required this.onToggleSave,
  });

  Future<void> _openUrl(String url, BuildContext context) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Could not open link")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = GoogleFonts.poppins(
      fontSize: 22,
      fontWeight: FontWeight.bold,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(article.source),
              background: article.imageUrl != null
                  ? Image.network(article.imageUrl!, fit: BoxFit.cover)
                  : Container(
                      color: Colors.orangeAccent,
                      child: const Icon(
                        Icons.article,
                        size: 100,
                        color: Colors.white,
                      ),
                    ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.white,
                ),
                onPressed: onToggleSave,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.title, style: titleStyle),
                  const SizedBox(height: 12),
                  Text(
                    article.description,
                    style: GoogleFonts.inter(fontSize: 15, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ArticleNativePage(
                            url: article.url,
                            title: article.title,
                            content: article.content,
                          ),
                        ),
                      );
                    },
                    // onPressed: () => _openUrl(article.url, context),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text("Read Full Article"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ArticleNativePage extends StatefulWidget {
  final String url;
  final String content;
  final String title;

  const ArticleNativePage({
    super.key,
    required this.url,
    required this.content,
    required this.title,
  });

  @override
  State<ArticleNativePage> createState() => _ArticleNativePageState();
}

class _ArticleNativePageState extends State<ArticleNativePage> {
  bool _loading = true;
  bool _error = false;
  Map<String, dynamic>? _article;

  @override
  void initState() {
    super.initState();
    _fetchArticle();
  }

  Future<void> _fetchArticle() async {
    try {
      final response = await http.get(Uri.parse(widget.url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          _article = data;
          _loading = false;
        });
      } else {
        setState(() {
          _error = true;
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        backgroundColor: Colors.orangeAccent,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error || _article == null
              ? const Center(child: Text("⚠️ Unable to load article."))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_article!['cover_image'] != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            _article!['cover_image'],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.broken_image, size: 80),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        _article!['title'] ?? 'No Title',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _article!['description'] ?? '',
                        style:
                            TextStyle(color: Colors.grey[700], fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 10),
                     // ✅ Markdown rendering
                    MarkdownBody(
                      data: _article!['body_markdown'] ??
                          'No content available',
                      styleSheet: MarkdownStyleSheet(
                        p: const TextStyle(fontSize: 16, height: 1.5),
                        h1: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                        h2: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                        h3: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                        a: const TextStyle(
                          color: Colors. blue, decoration: TextDecoration.underline),
                        blockquote: TextStyle(
                          color: Colors.grey[700],
                          fontStyle: FontStyle.italic,
                        ),
                        code: const TextStyle(
                          backgroundColor: Color(0xFFF5F5F5),
                          fontFamily: 'monospace',
                          fontSize: 14,
                      ),
                    ),
                    onTapLink: (text, href, title) {
                      if (href != null) {
                        launchUrl(Uri.parse(href));
                        // open link in browser
                      }
                    },
                  )
                  ],
                ),
              ),
  );
}
}

class ProgressTrackerPage extends StatefulWidget {
  const ProgressTrackerPage({super.key});

  @override
  State<ProgressTrackerPage> createState() => _ProgressTrackerPageState();
}

class _ProgressTrackerPageState extends State<ProgressTrackerPage> {
  int completedArticles = 0;
  int streak = 0;
  String lastCompletedDate = "";
   int completedQuizzes = 0;
  bool _loading = true;
  int savedArticlesCount = 0;

  @override
  void initState() {
    super.initState();
    // _loadProgress();
     _loadUserStats();
     _loadProgressFromFirebase();
  }

  Future<void> _loadProgressFromFirebase() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // ✅ Fetch learn streaks
      final streakDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("learnstreaks")
          .doc("streakData") // 👈 ek fixed doc naam rakh lo
          .get();

      if (streakDoc.exists) {
        completedArticles = streakDoc.data()?["completedArticles"] ?? 0;
        streak = streakDoc.data()?["streak"] ?? 0;
      }

      // ✅ Fetch quiz results count
      final quizSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("quizResults")
          .get();

      completedQuizzes = quizSnapshot.docs.length;

      setState(() {
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Error loading progress: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  // Future<void> _loadProgress() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     completedArticles = prefs.getInt("completedArticles") ?? 0;
  //     streak = prefs.getInt("streak") ?? 0;
  //     lastCompletedDate = prefs.getString("lastCompletedDate") ?? "";
  //   });
  // }

Future<void> _markArticleCompleted() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final uid = user.uid;
  final userDoc = FirebaseFirestore.instance.collection("users").doc(uid);

  final today = DateFormat("yyyy-MM-dd").format(DateTime.now());

  // 🔹 Get streak & lastCompletedDate from Firestore
  final streakDoc = await userDoc.get();
  String lastCompletedDate = streakDoc.data()?["lastCompletedDate"] ?? "";
  int streak = streakDoc.data()?["learnStreak"] ?? 0;

  int newStreak = streak;
  if (lastCompletedDate != today) {
    if (_isYesterday(lastCompletedDate)) {
      newStreak += 1; // continue streak
    } else {
      newStreak = 1; // reset streak
    }
  }

  // 🔹 Count saved articles dynamically
  final savedArticlesSnap = await userDoc.collection("saved_articles").get();
  int savedArticlesCount = savedArticlesSnap.docs.length;

  // 🔹 Update Firestore
  await userDoc.update({
    "learnStreak": newStreak,
    "lastCompletedDate": today,
  });

  setState(() {
    streak = newStreak;
    completedArticles = savedArticlesCount; // dynamic count from Firestore
    lastCompletedDate = today;
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("✅ Progress updated!")),
  );
}

bool _isYesterday(String dateStr) {
  if (dateStr.isEmpty) return false;
  final lastDate = DateFormat("yyyy-MM-dd").parse(dateStr);
  final yesterday = DateTime.now().subtract(const Duration(days: 1));
  return DateFormat("yyyy-MM-dd").format(lastDate) ==
      DateFormat("yyyy-MM-dd").format(yesterday);
}

  // Future<void> _resetProgress() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.clear();
  //   setState(() {
  //     completedArticles = 0;
  //     streak = 0;
  //     lastCompletedDate = "";
  //   });
  // }

  Future<void> _resetProgress() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Reset learnstreaks
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("learnstreaks")
          .doc("streakData")
          .set({
        "completedArticles": 0,
        "streak": 0,
        "lastCompletedDate": "",
      });

      // Delete all quiz results
      final quizSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("quizResults")
          .get();

      for (var doc in quizSnapshot.docs) {
        await doc.reference.delete();
      }

      setState(() {
        completedArticles = 0;
        streak = 0;
        completedQuizzes = 0;
      });
    } catch (e) {
      debugPrint("❌ Error resetting progress: $e");
    }
  }

  // Load dynamic stats from Firebase
Future<void> _loadUserStats() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;

  final userDoc = FirebaseFirestore.instance.collection("users").doc(uid);

  // 🔹 Get saved articles count from subcollection
  final savedSnapshot =
      await userDoc.collection("saved_articles").get();

  final streakDoc = await userDoc.get();

  setState(() {
    savedArticlesCount = savedSnapshot.docs.length; // ✅ Count auto-sync
    streak = streakDoc.data()?["learnStreak"] ?? 0;
    lastCompletedDate = streakDoc.data()?["lastCompletedDate"] ?? "";
  });
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📊 Progress Tracker"),
         flexibleSpace: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFFFE082), Color(0xFFF57C00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
         ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetProgress,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildCard(
              "Saved Articles",
              "$savedArticlesCount",
              Icons.bookmark,
              Colors.blue,
            ),
            const SizedBox(height: 20),
            _buildCard(
              "Current Streak",
              "$streak 🔥 days",
              Icons.local_fire_department,
              Colors.orange,
            ),
             const SizedBox(height: 20),
                  _buildCard(
                    "Completed Quizzes",
                    "$completedQuizzes",
                    Icons.assignment_turned_in,
                    Colors.green,
                  ),
            // const SizedBox(height: 30),
            // ElevatedButton.icon(
            //   style: ElevatedButton.styleFrom(
            //     padding: const EdgeInsets.symmetric(
            //       horizontal: 30,
            //       vertical: 15,
            //     ),
            //     shape: RoundedRectangleBorder(
            //       borderRadius: BorderRadius.circular(12),
            //     ),
            //   ),
            //   icon: const Icon(Icons.check_circle),
            //   label: const Text("Mark Article as Completed"),
            //   onPressed: _markArticleCompleted,
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          value,
          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
        ),
      ),
    );
  }
}

class DailyChallengePage extends StatefulWidget {
  const DailyChallengePage({super.key});

  @override
  State<DailyChallengePage> createState() => _DailyChallengePageState();
}

class _DailyChallengePageState extends State<DailyChallengePage> {
  // final List<String> _challenges = [
  //   "Read one article today 📖",
  //   "Write down 3 things you’re grateful for 🙏",
  //   "Take a 10-minute mindful walk 🚶‍♂️",
  //   "Complete a Pomodoro session ⏳",
  //   "Avoid social media for 1 hour 📵",
  //   "Drink 8 glasses of water 💧",
  //   "Write a small reflection in your journal ✍️",
  //   "Try a 5-minute breathing exercise 🌬️",
  // ];

  String? _todayChallenge;
  bool _isCompleted = false;
  int _streak = 0;
  String _lastCompletedDate = "";
  bool _showConfetti = false; // 👈 state for overlay animation

  @override
  void initState() {
    super.initState();
    _loadChallenge();
  }

  /// 🔹 Load challenge from Firestore or generate new
  Future<void> _loadChallenge() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final today = DateFormat("yyyy-MM-dd").format(DateTime.now());
    final userDoc =
        FirebaseFirestore.instance.collection("users").doc(uid);

    final doc = await userDoc.collection("dailyChallenges").doc(today).get();

    if (doc.exists) {
      // ✅ Already saved challenge for today
      setState(() {
        _todayChallenge = doc["challenge"];
        _isCompleted = doc["completed"] ?? false;
        _streak = doc["streak"] ?? 0;
        _lastCompletedDate = doc["lastCompletedDate"] ?? "";
      });
    } else {
      // ❌ No challenge yet → generate dynamically
      final newChallenge = await _generateChallengeWithAI();

      setState(() {
        _todayChallenge = newChallenge;
        _isCompleted = false;
      });

      await userDoc.collection("dailyChallenges").doc(today).set({
        "challenge": newChallenge,
        "completed": false,
        "streak": _streak,
        "lastCompletedDate": _lastCompletedDate,
        "timestamp": FieldValue.serverTimestamp(),
      });
    }
  }

  Future<String> _generateChallengeWithAI() async {
  // final apiKey = await loadYourHiddenApiKey(); // 🔒 your OpenRouter API key
  final prompt = "Give me a simple daily challenge for self-improvement:";

  final res = await http.post(
    Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer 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",
      // "HTTP-Referer": "com.example.ainest", // ✅ recommended by OpenRouter
      "X-Title": "AINest", // optional: your app’s name
    },
    body: jsonEncode({
      "model": "openai/gpt-3.5-turbo", // 🔹 You can change to e.g. "anthropic/claude-3-haiku" or others
      "messages": [
        {"role": "user", "content": prompt},
      ],
    }),
  );

  if (res.statusCode == 200) {
    final json = jsonDecode(res.body);
    return json['choices'][0]['message']['content'].trim();
  } else {
    throw Exception("AI generation failed: ${res.body}");
  }
}

 

  /// 🔹 Mark as completed
  Future<void> _markAsDone() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || _todayChallenge == null) return;

    final today = DateFormat("yyyy-MM-dd").format(DateTime.now());
    final userDoc =
        FirebaseFirestore.instance.collection("users").doc(uid);

    if (!_isCompleted) {
      int newStreak = _streak;
      if (_lastCompletedDate.isNotEmpty) {
        final lastDate = DateTime.parse(_lastCompletedDate);
        final diff = DateTime.now().difference(lastDate).inDays;
        if (diff == 1) {
          newStreak++;
        } else if (diff > 1) {
          newStreak = 1;
        }
      } else {
        newStreak = 1;
      }

      setState(() {
        _isCompleted = true;
        _streak = newStreak;
        _lastCompletedDate = today;
        _showConfetti = true;
      });

      await userDoc.collection("dailyChallenges").doc(today).update({
        "completed": true,
        "streak": newStreak,
        "lastCompletedDate": today,
      });

      await userDoc.update({"learnStreak": newStreak});

      // Hide confetti then go back
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() => _showConfetti = false);
          Navigator.pop(context); // 👈 Auto go back
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar( // 👈 Added back button
        title: const Text("Daily Challenge"),
         flexibleSpace: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFFFE082), Color(0xFFF57C00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
         ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          // Background gradient + content
          Container(
           
            child: _todayChallenge == null
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          FadeInDown(
                            child: Text(
                              "🔥 $_streak Day Streak",
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  const Shadow(
                                    blurRadius: 8,
                                    color: Colors.black45,
                                    offset: Offset(2, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Expanded(
                            child: ZoomIn(
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                elevation: 12,
                                shadowColor: Colors.orangeAccent.withOpacity(
                                  0.4,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Today's Challenge",
                                        style: GoogleFonts.poppins(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.orangeAccent,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        _todayChallenge!,
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 40),
                                      ElevatedButton.icon(
                                        onPressed: _isCompleted
                                            ? null
                                            : _markAsDone,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: _isCompleted
                                              ? Colors.grey
                                              : Colors.orangeAccent,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          elevation: 4,
                                        ),
                                        icon: Icon(
                                          _isCompleted
                                              ? Icons.check_circle
                                              : Icons.flag,
                                          color: Colors.white,
                                        ),
                                        label: Text(
                                          _isCompleted
                                              ? "Completed ✅"
                                              : "Mark as Done",
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),

          // 🎉 Full screen confetti overlay
          if (_showConfetti)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.2), // light overlay
                child: Lottie.asset(
                  "assets/lottie/Confetti.json", // 👈 apna confetti file ka path
                  repeat: false,
                  fit: BoxFit.cover,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LearningVideosPage extends StatefulWidget {
  const LearningVideosPage({super.key});

  @override
  State<LearningVideosPage> createState() => _LearningVideosPageState();
}

class _LearningVideosPageState extends State<LearningVideosPage> {
  final String apiKey =
      "AIzaSyCTVTNNUAPpVguX-OXVDVG2nMLj2aTVfwQ"; // Apni API key
  final String channelId = "UC8butISFwT-Wl7EV0hUK0BQ"; // freeCodeCamp

  List videos = [];
  String? nextPageToken;
  bool isLoading = true;
  bool isLoadingMore = false;
  String? uploadsPlaylistId;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    fetchUploadsPlaylistId();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // 1️⃣ Get uploads playlist ID of channel
  Future<void> fetchUploadsPlaylistId() async {
    final url =
        "https://www.googleapis.com/youtube/v3/channels?part=contentDetails&id=$channelId&key=$apiKey";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      uploadsPlaylistId =
          data["items"][0]["contentDetails"]["relatedPlaylists"]["uploads"];
      fetchVideos();
    } else {
      throw Exception("Failed to get uploads playlist ID");
    }
  }

  // 2️⃣ Fetch videos from playlist (with pagination)
  Future<void> fetchVideos() async {
    if (uploadsPlaylistId == null) return;

    if (nextPageToken == null && videos.isNotEmpty) return;

    setState(() {
      isLoadingMore = true;
    });

    final url =
        "https://www.googleapis.com/youtube/v3/playlistItems?part=snippet&playlistId=$uploadsPlaylistId&maxResults=10&pageToken=${nextPageToken ?? ''}&key=$apiKey";

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        videos.addAll(data["items"]);
        nextPageToken = data["nextPageToken"];
        isLoading = false;
        isLoadingMore = false;
      });
    } else {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
      throw Exception("Failed to load videos");
    }
  }

  // 3️⃣ Infinite scroll
  void _scrollListener() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !isLoadingMore &&
        nextPageToken != null) {
      fetchVideos();
    }
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception("Could not launch $url");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Learning Videos"),
        backgroundColor: Colors.orangeAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              controller: _scrollController,
              itemCount: videos.length + 1,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index) {
                if (index == videos.length) {
                  // Loader at bottom
                  return isLoadingMore
                      ? const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : const SizedBox.shrink();
                }

                final video = videos[index];
                final snippet = video["snippet"];
                final videoId = snippet["resourceId"]["videoId"];

                return Card(
                  elevation: 5,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    // onTap: () =>
                    //     _launchURL("https://www.youtube.com/watch?v=$videoId"),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VideoPlayerPage(videoId: videoId),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: Image.network(
                            snippet["thumbnails"]["high"]["url"],
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                snippet["title"],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                snippet["description"],
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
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
    );
  }
}

class VideoPlayerPage extends StatefulWidget {
  final String videoId;
  const VideoPlayerPage({super.key, required this.videoId});

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
      ),
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("Play Video"),
            backgroundColor: Colors.orangeAccent,
          ),
          body: Center(child: player),
        );
      },
    );
  }
}