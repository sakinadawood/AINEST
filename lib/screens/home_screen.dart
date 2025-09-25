import 'package:ainest/screens/circle_community.dart';
import 'package:ainest/screens/eatright.dart';
import 'package:ainest/screens/flowzone.dart';
import 'package:ainest/screens/art.dart';
import 'package:ainest/screens/growhub.dart';
import 'package:ainest/screens/mind_space.dart';
import 'package:ainest/screens/upgrade_modal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:ui';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:lottie/lottie.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wellness App',
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFF2F3F7),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1E1E2C),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: HomeScreen(
        toggleTheme: () => setState(() => isDarkMode = !isDarkMode),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const HomeScreen({super.key, required this.toggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final TextEditingController journalController = TextEditingController();
String _emotion = '';
String _suggestion = '';

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();

    // Start from bottom left
    path.moveTo(0, 40);

    // First curve
    var firstControlPoint = Offset(size.width / 4, 0);
    var firstEndPoint = Offset(size.width / 2, 30);

    // Second curve
    var secondControlPoint = Offset(3 * size.width / 4, 90);
    var secondEndPoint = Offset(size.width, 40);

    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );
    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondEndPoint.dx,
      secondEndPoint.dy,
    );

    // Complete the rectangle below the wave
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool isDarkMode = false;
  String _emotion = '';
  String _suggestion = '';
  List<Map<String, dynamic>> checkins = [];

  Future<String> getUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName;

    if (displayName != null && displayName.isNotEmpty) return displayName;
    final uid = user?.uid;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    return doc['name'] ?? 'Guest';
  }

  int _selectedIndex = 0;

  void _onNavItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/about');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/faq');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/feedback');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/policy');
        break;
      case 5:
        Navigator.pushReplacementNamed(context, '/Profile');
        break;
    }
  }

  late Future<String> _userNameFuture;

  @override
  void initState() {
    super.initState();
    _userNameFuture = getUserName();
    _loadLastCheckIn();
  }

 Future<void> _loadLastCheckIn() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('checkins')
      .orderBy('timestamp', descending: true)
      .limit(1)
      .get();

  if (snapshot.docs.isNotEmpty) {
    final data = snapshot.docs.first.data();
    setState(() {
      _suggestion = data['ai_suggestion'] ?? 'No suggestion';
      _emotion = data['mood'] ?? 'Unknown';
    });
  }
}

Future<void> _showCheckinHistoryDialog(BuildContext context) async {
  final user = FirebaseAuth.instance.currentUser;
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .doc(user?.uid)
      .collection('checkins')
      .orderBy('timestamp', descending: true)
      .get();

  final checkins = snapshot.docs.map((doc) => doc.data()).toList();

   // Mood → Emoji Map
  final moodEmoji = {
    'happy': '😄',
    'sad': '😢',
    'angry': '😠',
    'anxious': '😟',
    'excited': '🤩',
    'tired': '😴',
    'confused': '😕',
    'calm': '😌',
    'motivated': '💪',
    'unknown': '🙂',
  };

  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.white,
        // backgroundColor: Colors.transparent,
       child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "📝 Your Check-In History",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 4,
                          offset: Offset(1, 1),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: checkins.isEmpty
               ? const Center(
                            child: Text(
                              "No check-ins found.",
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                        : Scrollbar(
                            child: ListView.builder(
                              itemCount: checkins.length,
                              itemBuilder: (context, index) {
                                final checkin = checkins[index];
                                final mood =
                                    (checkin['mood'] ?? 'unknown').toLowerCase();
                                final suggestion =
                                    checkin['ai_suggestion'] ?? 'No tip';
                                final timestamp =
                                    checkin['timestamp'] as Timestamp;
                                final date = timestamp.toDate();
                                final emoji = moodEmoji[mood] ?? '🙂';

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            emoji,
                                            style: const TextStyle(fontSize: 24),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            mood.toUpperCase(),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            date.toLocal().toString().split(' ')[0],
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        "💡 $suggestion",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.white,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.deepPurpleAccent.withOpacity(0.7),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Close"),
                  )
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Logout"),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(), // Cancel
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close dialog
                _logoutUser(context); // Proceed to logout
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  void _logoutUser(BuildContext context) async {
    // Example: Firebase logout (uncomment if using)
    await FirebaseAuth.instance.signOut();

    // Navigate to login and clear stack
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/signin', // Change this to your login route
      (route) => false, // Remove all routes
    );
  }

  String getLottieForEmotion(String emotion) {
    switch (emotion) {
      case 'happy':
        return 'assets/lottie/happy.json';
      case 'sad':
        return 'assets/lottie/sad.json';
      case 'angry':
        return 'assets/lottie/angry.json';
      case 'tired':
        return 'assets/lottie/tired.json';
      default:
        return ''; // fallback
    }
  }

  String analyzeEmotion(String text) {
    text = text.toLowerCase();
    if (text.contains('happy') ||
        text.contains('grateful') ||
        text.contains('excited')) {
      return 'happy';
    } else if (text.contains('sad') ||
        text.contains('depressed') ||
        text.contains('cry')) {
      return 'sad';
    } else if (text.contains('angry') ||
        text.contains('mad') ||
        text.contains('frustrated')) {
      return 'angry';
    } else if (text.contains('tired') ||
        text.contains('lazy') ||
        text.contains('exhausted')) {
      return 'tired';
    } else {
      return 'neutral';
    }
  }

  Future<int> getCheckInCount(String uid) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('checkins')
      .get();
  return snapshot.docs.length;
}

  Future<String> generateAISuggestion(String mood, String reason) async {
  
    final apiKey =
        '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'; // 🛑 Use your OpenRouter API key here

    final url = Uri.parse('https://openrouter.ai/api/v1/chat/completions');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': '', // optional
          'X-Title': 'ainest', // optional
        },
        body: jsonEncode({
          "model":
              "openai/gpt-3.5-turbo", // or other model like "mistralai/mixtral-8x7b"
          "messages": [
            {
              "role": "system",
              "content":
                  "You're a helpful assistant. Respond only with a short motivational quote (1–2 lines max) for emotional wellness."
            },
            {
              "role": "user",
              "content":
                "I'm feeling $mood because $reason. Give me a short 1-2 line motivational qoute for mental wellness based on my mood and reason only",
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final suggestion = json['choices'][0]['message']['content'];
        print("AI Suggestion: $suggestion");
        return suggestion.trim();
      } else {
        print("OpenRouter API error: ${response.body}");
        return "Keep going! You are not alone.";
      }
    } catch (e) {
      print("API call failed: $e");
      return "Stay strong and take care of yourself! 💪";
    }
  }

  String getEmoji(String emotion) {
    switch (emotion) {
      case 'happy':
        return '😊';
      case 'angry':
        return '😠';
      case 'sad':
        return '😢';
      case 'tired':
        return '😴';
      default:
        return '😶';
    }
  }

 void openCheckInModal(
  BuildContext context,
  TextEditingController journalController,
  Function(String, String) onCheckInComplete,
) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
  final data = userDoc.data()!;
  final isPremium = data['is_premium'] ?? false;
  final planType = data['plan_type'] ?? 'free_trial';

  final checkInCount = await getCheckInCount(user.uid);

  if (!isPremium && checkInCount >= 10) {
    // 🚨 Show upgrade alert if free user already used 10 check-ins
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
         title: const Text("Premium Feature 🔒"),
        content: const Text("You have reached your 10 free check-ins. Upgrade to Premium to continue using this feature."),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Upgrade"),
            onPressed: () {
              Navigator.pop(ctx);
              _showUpgradeModal(context); // 🔹 Open upgrade form
            },
          ),
        ],
      ),
    );
    return;
  }

  // ✅ If allowed, continue with normal check-in flow
  _showCheckInBottomSheet(context, journalController, onCheckInComplete);
}

void _showCheckInBottomSheet(
  BuildContext context,
  TextEditingController journalController,
  Function(String, String) onCheckInComplete,
) {
  String emotion = '';
  final reasonController = TextEditingController();
  int step = 1;
  bool isLoading = false;
   _loadLastCheckIn();

showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(builder: (context, setModalState) {
        return ClipPath(
          clipper: WaveClipper(),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(74),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withOpacity(0.2)),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFFB6C1),
                    Color(0xFFD1C4E9),
                    Color(0xFFB3E5FC),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "✨ Daily Check-In",
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (step == 1) ...[
                      TextField(
                        controller: journalController,
                        maxLines: 4,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "How are you feeling today?",
                          hintStyle: const TextStyle(color: Colors.white70),
                          filled: true,
                          fillColor: Colors.deepPurple.withOpacity(0.15),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Colors.white24),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (journalController.text.trim().isEmpty) return;
                          setModalState(() {
                            emotion = analyzeEmotion(journalController.text);
                            step = 2;
                          });
                        },
                        icon: const Icon(Icons.arrow_forward, color: Colors.white),
                        label: const Text("Next"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurpleAccent,
                          foregroundColor: Colors.white,
                          elevation: 6,
                          shadowColor: Colors.deepPurpleAccent.withOpacity(0.5),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ] else if (step == 2) ...[
                      TextField(
                        controller: reasonController,
                        maxLines: 4,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "What is the reason for this mood?",
                          hintStyle: const TextStyle(color: Colors.white70),
                          filled: true,
                          fillColor: Colors.deepPurple.withOpacity(0.15),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Colors.white24),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      if (isLoading) const CircularProgressIndicator(color: Colors.white),

                      if (!isLoading)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: () {
                                setModalState(() {
                                  step = 1;
                                });
                              },
                              child: const Text(
                                "Back",
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () async {
                                if (reasonController.text.trim().isEmpty) return;

                                setModalState(() => isLoading = true);

                                final aiSuggestion = await generateAISuggestion(
                                  emotion,
                                  reasonController.text.trim(),
                                );

                                final user = FirebaseAuth.instance.currentUser;
                                if (user != null) {
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(user.uid)
                                      .collection('checkins')
                                      .add({
                                    'mood': emotion,
                                    'reason': reasonController.text.trim(),
                                    'ai_suggestion': aiSuggestion,
                                    'timestamp': FieldValue.serverTimestamp(),
                                  });
                                }

                                setModalState(() => isLoading = false);

                                await showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text("✅ Check-In Successful"),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.emoji_emotions,
                                          size: 48,
                                          color: emotion == 'happy'
                                              ? Colors.yellow
                                              : emotion == 'sad'
                                                  ? Colors.blue
                                                  : emotion == 'angry'
                                                      ? Colors.red
                                                      : emotion == 'tired'
                                                          ? Colors.grey
                                                          : Colors.grey.shade400,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          aiSuggestion,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          "Reason: ${reasonController.text}",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontStyle: FontStyle.italic,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(ctx).pop(),
                                        child: const Text("OK"),
                                      ),
                                    ],
                                  ),
                                );

                                Navigator.pop(context);
                                onCheckInComplete(
                                  emotion,
                                  reasonController.text.trim(),
                                );
                              },
                              icon: const Icon(Icons.check_circle, color: Colors.green, size: 16),
                              label: const Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Check-In Completed!',
                                    style: TextStyle(fontSize: 14), // Thoda readable size
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurpleAccent,
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shadowColor: Colors.deepPurpleAccent.withOpacity(0.4),
                                 padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)
                                ),
                                minimumSize: const Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      });
    },
  );
}

void _showUpgradeModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "🌟 Upgrade to Premium",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              "Unlimited daily check-ins, AI-powered wellness tips, and more.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;
                if (user != null) {
                  await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
                    'plan_type': 'premium',
                    'is_premium': true,
                    'upgraded_at': Timestamp.now(),
                  });
                }
               Navigator.pop(context); // close the current dialog first
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const UpgradeModal(), // replace UpgradeModal with UpgradePage
      ),
    );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✅ Successfully upgraded to Premium!")),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Upgrade Now"),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Maybe Later"),
            )
          ],
        ),
      );
    },
  );
}

  Widget _buildAppBox(int index) {
    const data = [
      [
        "MindSpace",
        "Mood Journal",
        0xFFF8EAFE,
        Icons.auto_awesome,
        SplashDecisions(),
      ],
      [
        "FlowZone",
        "To‑Do List",
        0xFFE0FAFF,
        Icons.check_circle,
        Splashflow(),
      ],
      [
        "ArtGallery",
        "Sketchbook",
        0xFFFFF4DE,
        Icons.brush,
        ArtSplash(),
      ],
      [
        "GrowHub", 
        "Quiz, Learn", 
        0xFFFFE1D5, 
        Icons.school, 
        LearnOnboarding(),
      ],
      [
        "EatRight", 
        "Smart Meal",
        0xFFDFF9FB, 
        Icons.fastfood, 
        SplashEatRight(),
       ],
      [
        "Circle",
        "Buddy Chat",
        0xFFE4D1F7,
        Icons.chat_bubble,
        SplashCircle(),
      ],
    ];

    return GestureDetector(
      onTap: () {
        final page = data[index][4];
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page as Widget),
        );
            },
      child: HomeBox(
        icon: data[index][3] as IconData,
        label: data[index][0] as String,
        sub: data[index][1] as String,
        color: data[index][2] as int,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth < 600 ? 20.0 : 40.0;

    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName;

    return Scaffold(
      extendBody: true, 
      backgroundColor: Colors.transparent,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        decoration: BoxDecoration(
          gradient: isDark
              ? LinearGradient(
                  colors: [Colors.deepPurple.shade900, Colors.black],
                )
              : const LinearGradient(
                  colors: [
                    Color(0xFFFFB6C1),
                    Color(0xFFD1C4E9),
                    Color(0xFFB3E5FC),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Greeting Card
                FadeInDown(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.98, end: 1),
                    duration: const Duration(milliseconds: 800),
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white10.withOpacity(0.2)
                                : Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.deepPurple.withOpacity(0.3),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Transform.scale(
                                    scale: 3.0,
                                    child: Lottie.asset(
                                      'assets/lottie/hello.json',
                                      height: 60,
                                      width: 60,
                                    ),
                                  ),
                                  const SizedBox(width: 30),
                                  FutureBuilder<String>(
                                    future: getUserName(),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return Text("Loading...");
                                      } else if (snapshot.hasError) {
                                        return Text("Error");
                                      } else {
                                        return Text(
                                          snapshot.data ?? "Guest",
                                          style: GoogleFonts.poppins(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.brightness_6,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                onPressed: widget.toggleTheme,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Motivation & Check-in Button
                FadeInUp(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE3F2FD), Color(0xFFF3E5F5)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.deepPurple.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/weather.png',
                          height: 40,
                          width: 40,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            "You're doing great today!",
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            openCheckInModal(context, TextEditingController(), (
                              String mood,
                              String reason,
                            ) async {
                              final suggestion = await generateAISuggestion(
                                mood,
                                reason,
                              ); // ✅ wait for AI suggestion

                              setState(() {
                                _emotion = mood;
                                _suggestion =
                                    suggestion; // ✅ assign after awaiting
                              });

                              // Save to Firebase
                              final uid =
                                  FirebaseAuth.instance.currentUser?.uid;
                              if (uid != null) {
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(uid)
                                    .collection('checkins')
                                    .add({
                                      'mood': mood,
                                      'reason': reason,
                                      'ai_suggestion': suggestion,
                                      'timestamp': Timestamp.now(),
                                    });
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.deepPurple,
                                  Colors.purpleAccent,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Check-In",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Mood Feedback / Sleep Music Card
                GestureDetector(
                  onTap: () {
                    if (_emotion.isNotEmpty && _suggestion.isNotEmpty) {
                      _showCheckinHistoryDialog(context); // Show check-in history popup
                    } else {
                      _player.play(
                        UrlSource(
                          'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
                        ),
                      );
                    }
                  },
                  child: SlideInRight(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEDE7F6), Colors.white],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurpleAccent.withOpacity(0.08),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 14),
                          Expanded(
                            child: _emotion.isNotEmpty
                                ? Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Lottie.asset(
                                        getLottieForEmotion(_emotion),
                                        height: 50,
                                        width: 50,
                                        repeat: true,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Emotion: ${_emotion.toUpperCase()}",
                                              style: GoogleFonts.poppins(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.deepPurple,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                           if (_suggestion.isNotEmpty)
                                            Text(
                                              "💡 Tip: $_suggestion",
                                              style: GoogleFonts.poppins(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.grey.shade800,
                                              ),
                                            )
                                          else
                                            const Text("No tip available right now."),
                                        ],
                                      ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    "You’ve been super focused this week! Want a relaxing sleep sound tonight?",
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: Colors.deepPurple,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // App Boxes
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: List.generate(
                    6,
                    (i) => FadeInUp(
                      delay: Duration(milliseconds: 100 * (i + 1)),
                      child: _buildAppBox(i),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      // bottomNavigationBar: _buildBottomNav(),
       bottomNavigationBar: Container(
        decoration: BoxDecoration(
          // color: Colors.black.withOpacity(0.5),
          color: Colors.white.withOpacity(0.6),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          // child: BackdropFilter(
          //   filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onNavItemTapped,
              backgroundColor: Colors.transparent,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Colors.deepPurple,
              unselectedItemColor: const Color(0xB3010B1D),
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.info_outline_rounded),
                  label: 'AboutUs',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.help_outline_rounded),
                  label: 'FAQs',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.feedback_outlined),
                  label: 'Feedback',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.privacy_tip_outlined),
                  label: 'Privacy',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'You',
                ),
              ],
            ),
             ),
        ),
      // ),
    );
  }
}

// HomeBox Widget
class HomeBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final int color;

  const HomeBox({
    super.key,
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(color),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 30, color: Colors.deepPurple),
          const SizedBox(height: 10),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black,
            ),
          ),
          Text(
            sub,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class AIChatPage extends StatefulWidget {
  final VoidCallback toggleTheme;
  const AIChatPage({super.key, required this.toggleTheme});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Chat'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _messages.length,
              itemBuilder: (context, i) => Align(
                alignment: i.isEven
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: i.isEven
                        ? Colors.deepPurple.withOpacity(0.2)
                        : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _messages[i],
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 22),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "What's on your mind today?",
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (_controller.text.trim().isEmpty) return;
                    setState(() {
                      _messages.add(_controller.text.trim());
                      _messages.add(
                        "🤖 AI Response to: ${_controller.text.trim()}",
                      );
                      _controller.clear();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.all(14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
