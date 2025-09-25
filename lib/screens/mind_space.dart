import 'package:ainest/screens/upgrade_modal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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

class SplashDecisions extends StatefulWidget {
  const SplashDecisions({super.key});

  @override
  State<SplashDecisions> createState() => _SplashDecisionsState();
}

class _SplashDecisionsState extends State<SplashDecisions> {
 

  @override
  Widget build(BuildContext context) {
   return const MindSpaceOnboarding();
  }
}

class MindSpaceOnboarding extends StatelessWidget {
  const MindSpaceOnboarding({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2FFF6),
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
                      colors: [Color(0xFFB2FFB2), Color(0xFF2E7D32)],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
                Lottie.asset('assets/lottie/mind_animation.json', height: 300),

                // 🌿 Right side icon
                const Positioned(
                  top: 40,
                  right: 20,
                  child: Icon(Icons.spa, color: Colors.green, size: 36),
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
                          'Reset Your Mind,\nFind Your Calm',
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
                          'MindSpace helps you relax, reflect and\nreconnect with your inner peace.',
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
                              builder: (_) => const MindSpacePage(),
                            ),
                          );
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFFB2FFB2), Color(0xFF2E7D32)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.greenAccent,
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
                  child: Icon(
                    Icons.self_improvement,
                    color: Colors.teal,
                    size: 32,
                  ),
                ),
                const Positioned(
                  right: 20,
                  bottom: 20,
                  child: Icon(Icons.nature, color: Colors.green, size: 30),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Replace this with your main HomePage

class MindSpacePage extends StatefulWidget {
  const MindSpacePage({super.key});

  @override
  State<MindSpacePage> createState() => _MindSpacePageState();
}

class _MindSpacePageState extends State<MindSpacePage> {
  bool isDarkMode = false;
  List<String> quotes = [];

  // final List<String> quotes = [
  //   "“Your mind is a garden. Your thoughts are the seeds.” 🌱",
  //   "“Breathe. Let go. And remind yourself you’re okay.” 🧘",
  //   "“You’re stronger than your anxious thoughts.” 💪",
  //   "“Healing is not linear.” 🌈",
  //   "“Small steps every day lead to big changes.” 🚶‍♂️",
  // ];

  int currentQuoteIndex = 0;
  int streak = 0;
  late Timer _timer;

  final features = [
    {"emoji": "🌿", "title": "Emotional Reset"},
    {"emoji": "😊", "title": "Mood Tracker"},
    {"emoji": "📓", "title": "Journaling"},
    {"emoji": "🔊", "title": "Ambient Sounds"},
    {"emoji": "🧘‍♀️", "title": "Guided Meditations"},
  ];

  @override
  void initState() {
    super.initState();
    _MindStreak();
    _fetchQuotes();

    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (quotes.isNotEmpty) {
        setState(() {
          currentQuoteIndex = (currentQuoteIndex + 1) % quotes.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _MindStreak() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('mindstreaks')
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

  Future<void> _MindTask() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('mindstreaks')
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
          'https://api.quotable.io/quotes?tags=inspirational|wisdom&limit=5',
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
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [Color(0xFF0B486B), Color(0xFFF56217), Color(0xFF2C5364)]
                : [Color(0xFFA8EDB5), Color(0xFF7BC67E), Color(0xFF388E3C)],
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
                          offset: Offset(0, 6),
                        ),
                    ],
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: isDarkMode
                              ? Colors.white70
                              : Colors.green.shade700,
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
                        "Welcome to MindSpace 👋",
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                        overflow: TextOverflow.ellipsis,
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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.self_improvement,
                        size: screenWidth * 0.06,
                        color: isDarkMode
                            ? Colors.orangeAccent
                            : Colors.green.shade700,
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
                        color: isDarkMode ? Colors.white70 : Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: screenWidth * 0.04,
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _MindTask,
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
                                case "Emotional Reset":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const EmotionalResetPage(),
                                    ),
                                  );
                                  break;
                                case "Mood Tracker":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const MoodTrackerPage(),
                                    ),
                                  );
                                  break;
                                case "Journaling":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const JournalingPage(),
                                    ),
                                  );
                                  break;
                                case "Ambient Sounds":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const AmbientSoundsPage(),
                                    ),
                                  );
                                  break;
                                case "Guided Meditations":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const GuidedMeditationsPage(),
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

//...............EmotionalResetPage..............

class EmotionalResetPage extends StatefulWidget {
  const EmotionalResetPage({super.key});

  @override
  State<EmotionalResetPage> createState() => _EmotionalResetPageState();
}

class _EmotionalResetPageState extends State<EmotionalResetPage>
    with TickerProviderStateMixin {
  late Timer _timer;
  int _seconds = 0;
  bool _isRunning = false;
  String _breathingPhase = 'Inhale';

  final AudioPlayer _audioPlayer = AudioPlayer();

  late AnimationController _textController;
  late Animation<double> _textAnimation;

  late AnimationController _lottieController;

  @override
  void initState() {
    super.initState();

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _textAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(_textController);

    _lottieController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _audioPlayer.dispose();
    _textController.dispose();
    _lottieController.dispose();
    super.dispose();
  }

  void _startSession() {
    setState(() {
      _isRunning = true;
      _seconds = 0;
      _breathingPhase = 'Inhale';
    });

    _lottieController.repeat();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _seconds++;
        _breathingPhase = (_seconds % 8 < 4) ? 'Inhale' : 'Exhale';
      });
    });
  }

  void _stopSession() async {
    _timer.cancel();
    _lottieController.stop();

    setState(() {
      _isRunning = false;
      _breathingPhase = 'Inhale';
    });

    // ✅ Firebase Save Logic
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && _seconds > 0) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('breathingSession')
            .add({'duration': _seconds, 'timestamp': Timestamp.now()});
      }
    } catch (e) {
      debugPrint("Error saving session: $e");
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Session saved to Firebase")));

    setState(() {
      _seconds = 0;
    });
  }

  void _playAffirmation() async {
    await _audioPlayer.play(AssetSource('assets/sounds/affirmation.mp3'));
  }

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Ambient Sounds"),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        elevation: 4,
        foregroundColor: Colors.white,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB2FFB2), Color(0xFF2E7D32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: w * 0.08,
              vertical: h * 0.04,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                // Breathing Phase Text with animation
                ScaleTransition(
                  scale: _textAnimation,
                  child: Text(
                    _breathingPhase,
                    style: GoogleFonts.poppins(
                      fontSize: w * 0.09,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Lottie animation with controller
                Lottie.asset(
                  _breathingPhase == 'Inhale'
                      ? 'assets/lottie/Breath.json'
                      : 'assets/lottie/Breath.json',
                  controller: _lottieController,
                  onLoaded: (composition) {
                    _lottieController.duration = composition.duration;
                    if (_isRunning) {
                      _lottieController.repeat();
                    } else {
                      _lottieController.stop();
                    }
                  },
                  height: h * 0.3,
                ),

                const SizedBox(height: 30),

                // Glassmorphic-style session info box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Session Time',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: w * 0.045,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatTime(_seconds),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: w * 0.08,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.green.shade700,
                        padding: EdgeInsets.symmetric(
                          horizontal: w * 0.06,
                          vertical: h * 0.015,
                        ),
                        shadowColor: Colors.black26,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isRunning ? _stopSession : _startSession,
                      icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                      label: Text(_isRunning ? "Stop" : "Start"),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: w * 0.05,
                          vertical: h * 0.015,
                        ),
                        shadowColor: Colors.black26,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _playAffirmation,
                      icon: const Icon(Icons.headphones),
                      label: const Text("Affirmation"),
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

//.............Mood Tracker................

class MoodTrackerPage extends StatefulWidget {
  const MoodTrackerPage({super.key});

  @override
  State<MoodTrackerPage> createState() => _MoodTrackerPageState();
}

class _MoodTrackerPageState extends State<MoodTrackerPage> {
  String? selectedMood;
  final TextEditingController _noteController = TextEditingController();

  final List<Map<String, String>> moods = [
    {'emoji': '😄', 'label': 'Happy'},
    {'emoji': '😐', 'label': 'Neutral'},
    {'emoji': '😢', 'label': 'Sad'},
    {'emoji': '😡', 'label': 'Angry'},
    {'emoji': '😨', 'label': 'Anxious'},
    {'emoji': '🥱', 'label': 'Tired'},
  ];

  List<Map<String, String>> moodHistory = [];

  Future<void> _saveMood() async {
    final note = _noteController.text.trim();
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return;

    String? moodLabel = selectedMood;

    if (moodLabel == null && note.isNotEmpty) {
      moodLabel = await _predictMoodFromNote(note);
    }

    if (moodLabel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a mood or enter a note.")),
      );
      return;
    }

    final emoji = moods.firstWhere(
      (m) => m['label'] == moodLabel,
      orElse: () => {'emoji': '❓'},
    )['emoji']!;

    final now = DateTime.now();

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('moodEntries')
        .add({
      'mood': moodLabel,
      'emoji': emoji,
      'note': note,
      'timestamp': now,
    });

    setState(() {
      selectedMood = null;
      _noteController.clear();
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Mood '$moodLabel' saved!")));
  }

  void _addToHistory(String moodLabel, String note) {
    final emoji = moods.firstWhere(
      (m) => m['label'] == moodLabel,
      orElse: () => {'emoji': '❓'},
    )['emoji']!;

    final now = DateFormat('MMM d, yyyy - hh:mm a').format(DateTime.now());

    setState(() {
      moodHistory.insert(0, {
        'emoji': emoji,
        'label': moodLabel,
        'note': note,
        'time': now,
      });
      selectedMood = null;
      _noteController.clear();
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Mood '$moodLabel' saved!")));
  }

  Future<String?> _predictMoodFromNote(String note) async {
    await Future.delayed(const Duration(seconds: 2)); // simulate delay

    final text = note.toLowerCase();

    if (text.contains("happy") ||
        text.contains("great") ||
        text.contains("excited")) {
      return "Happy";
    } else if (text.contains("sad") ||
        text.contains("down") ||
        text.contains("cry")) {
      return "Sad";
    } else if (text.contains("tired") || text.contains("exhausted")) {
      return "Tired";
    } else if (text.contains("angry") || text.contains("frustrated")) {
      return "Angry";
    } else if (text.contains("anxious") ||
        text.contains("nervous") ||
        text.contains("worried")) {
      return "Anxious";
    } else {
      return "Neutral";
    }
  }

  void _showMoodHistory() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('moodEntries')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 400,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const SizedBox(
                height: 400,
                child: Center(child: Text("No moods tracked yet.")),
              );
            }

            final docs = snapshot.data!.docs;

            return SizedBox(
              height: 400,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Mood History",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (_, index) {
                        final data = docs[index].data() as Map<String, dynamic>;
                        final time = (data['timestamp'] as Timestamp).toDate();
                        return ListTile(
                          leading: Text(
                            data['emoji'] ?? '❓',
                            style: const TextStyle(fontSize: 28),
                          ),
                          title: Text(
                            data['mood'] ?? 'Unknown',
                            style: GoogleFonts.poppins(),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat(
                                  'MMM d, yyyy - hh:mm a',
                                ).format(time),
                                style: GoogleFonts.poppins(fontSize: 12),
                              ),
                              if ((data['note'] ?? '').toString().isNotEmpty)
                                Text(
                                  data['note'],
                                  style: GoogleFonts.poppins(fontSize: 12),
                                ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(uid)
                                  .collection('moodEntries')
                                  .doc(docs[index].id)
                                  .delete();

                              Navigator.pop(context);
                              _showMoodHistory(); // Reload
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    final isTablet = w > 600;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Mood Tracker"),
        backgroundColor: Colors.green.shade700,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _showMoodHistory,
            tooltip: "Mood History",
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB2FFB2), Color(0xFF2E7D32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.06),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: h * 0.02),
                Lottie.asset(
                  'assets/lottie/Emoji.json',
                  height: isTablet ? h * 0.25 : h * 0.2,
                ),
                const SizedBox(height: 10),
                Text(
                  "How are you feeling today?",
                  style: GoogleFonts.poppins(
                    fontSize: isTablet ? 24 : 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),

                // Mood Grid
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: moods.map((mood) {
                    final isSelected = selectedMood == mood['label'];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedMood = mood['label'];
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.3)
                              : Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                isSelected ? Colors.white : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              mood['emoji']!,
                              style: TextStyle(fontSize: isTablet ? 40 : 32),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              mood['label']!,
                              style: GoogleFonts.poppins(
                                fontSize: isTablet ? 18 : 14,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 25),

                // Note input
                TextField(
                  controller: _noteController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: "Write a note (optional)...",
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const Spacer(),

                // Save Button
                ElevatedButton.icon(
                  onPressed: selectedMood == null &&
                          _noteController.text.trim().isEmpty
                      ? null
                      : _saveMood,
                  icon: const Icon(Icons.check),
                  label: const Text("Save Mood"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.deepOrange,
                    padding: EdgeInsets.symmetric(
                      horizontal: w * 0.1,
                      vertical: h * 0.02,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//................. JournalingPage .................

class JournalingPage extends StatefulWidget {
  const JournalingPage({super.key});

  @override
  State<JournalingPage> createState() => _JournalingPageState();
}

class _JournalingPageState extends State<JournalingPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _entryController = TextEditingController();

  List<Map<String, dynamic>> journalEntries = [];
//   int dailyLimit = 5;
// int usedEntries = userData['daily_usage'] ?? 0;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJournalEntries();
  }

  void _saveEntry() async {
    final title = _titleController.text.trim();
    final content = _entryController.text.trim();

    if (title.isEmpty || content.isEmpty) return;

    final timestamp = DateTime.now();
    final formattedTime = DateFormat('MMM d, yyyy – hh:mm a').format(timestamp);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // 🟢 Fetch user plan info
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = userDoc.data() ?? {};
      final planType = data['plan_type'] ?? 'free_trial';
      final isPremium = data['is_premium'] ?? false;
      final trialEnd = (data['trial_end'] as Timestamp?)?.toDate();

      if (!isPremium) {
        // Agar plan trial hai aur trial period chal raha hai
        final now = DateTime.now();
        final isTrialActive = planType == 'free_trial' &&
            trialEnd != null &&
            now.isBefore(trialEnd);

        if (isTrialActive) {
          // 🔹 Free trial users can add max 5 entries per day
          final todayStart =
              DateTime(timestamp.year, timestamp.month, timestamp.day);
          final todayEnd = todayStart.add(const Duration(days: 1));

          final entriesToday = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('journalEntries')
              .where('timestamp', isGreaterThanOrEqualTo: todayStart)
              .where('timestamp', isLessThan: todayEnd)
              .get();

          if (entriesToday.docs.length >= 5) {
            // 🚨 Show upgrade alert
            _showUpgradeDialog();
            return;
          }
        } else {
          // 🚨 Trial expired: restrict entry
          _showUpgradeDialog();
          return;
        }
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .add({
        'title': title,
        'content': content,
        'time': formattedTime,
        'timestamp': Timestamp.fromDate(timestamp), // for sorting
      });

      _titleController.clear();
      _entryController.clear();
      _loadJournalEntries();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Journal entry saved!')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving entry: $e')));
    }
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Premium Feature 🔒"),
        content: const Text(
            "You've reached the free limit of 5 journal entries per day. Upgrade to Premium to unlock unlimited journaling."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            child: const Text("Upgrade Now"),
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
              Icon(Icons.book, size: 64, color: Colors.amber),
              SizedBox(height: 12),
              const Text(
                "🌟 Upgrade to Premium",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Unlock unlimited journaling and many more premium features!",
                textAlign: TextAlign.center,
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

  void _loadJournalEntries() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .orderBy('timestamp', descending: true)
          .get();

      setState(() {
        journalEntries = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'title': data['title'] ?? '',
            'content': data['content'] ?? '',
            'time': data['time'] ?? '',
            'timestamp': data['timestamp'],
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load entries: $e')));
    }
  }

  void _showEntryDetail(Map<String, dynamic> entry) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry['title']!,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  entry['time']!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  entry['content']!,
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int getTodayEntriesCount(List<Map<String, dynamic>> journalEntries) {
    final now = DateTime.now();
    return journalEntries.where((e) {
      final ts = e['timestamp'] as Timestamp?;
      if (ts == null) return false;
      final date = ts.toDate();
      return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).length;
  }

  void _deleteEntry(int index) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final entryId = journalEntries[index]['id'];
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .doc(entryId)
          .delete();

      setState(() {
        journalEntries.removeAt(index);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Deleted '${journalEntries[index]['title']}'")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete entry: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    final isTablet = w > 600;
    final dailyLimit = 5; // 👈 tum apni limit yaha set kar do
    final usedEntries = getTodayEntriesCount(journalEntries);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("My Journal"),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB2FFB2), Color(0xFF2E7D32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.06),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: h * 0.02),
                TextField(
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Entry Title",
                    hintStyle: TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _entryController,
                  maxLines: 5,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Write your thoughts...",
                    hintStyle: TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: _saveEntry,
                    icon: const Icon(Icons.save),
                    label: const Text("Save Entry"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ✨ Counter UI
                Text(
                  "You’ve used $usedEntries / $dailyLimit entries today",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: usedEntries / dailyLimit,
                  backgroundColor: Colors.white24,
                  color: Colors.orange,
                  minHeight: 8,
                ),
                const SizedBox(height: 20),

                Text(
                  "Previous Entries",
                  style: GoogleFonts.poppins(
                    fontSize: isTablet ? 22 : 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : journalEntries.isEmpty
                          ? const Center(
                              child: Text(
                                "No journal entries yet.",
                                style: TextStyle(color: Colors.white70),
                              ),
                            )
                          : ListView.builder(
                              itemCount: journalEntries.length,
                              itemBuilder: (_, index) {
                                final entry = journalEntries[index];
                                return Card(
                                  color: Colors.white.withOpacity(0.15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: ListTile(
                                    title: Text(
                                      entry['title']!,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: Text(
                                      entry['time']!,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.white,
                                      ),
                                      onPressed: () => _deleteEntry(index),
                                    ),
                                    onTap: () => _showEntryDetail(entry),
                                  ),
                                );
                              },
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


//.............. AmbientSoundsPage.......................

class AmbientSoundsPage extends StatefulWidget {
  const AmbientSoundsPage({super.key});

  @override
  State<AmbientSoundsPage> createState() => _AmbientSoundsPageState();
}

class _AmbientSoundsPageState extends State<AmbientSoundsPage> {
  final List<Map<String, dynamic>> _sounds = [];
  final AudioPlayer _player = AudioPlayer();
  String? _playingAsset;
  bool isPlaying = false;
  Set<String> _favorites = {};
  final user = FirebaseAuth.instance.currentUser;
  List<dynamic> sounds = [];
  bool isLoading = true;
  final player = AudioPlayer();
  String searchQuery = '';
  bool isDarkMode = false;
  String selectedCategory = 'All';
  String? planType;

  final List<String> _categories = ['All', 'Nature', 'Rain', 'Sleep'];

  final List<Map<String, dynamic>> _sound = [
    {
      'id': '1',
      'title': 'Ocean Breeze',
      'description': 'Feel the salty wind as ocean waves gently roll in.',
      'asset': 'sounds/ocean.mp3',
      'category': 'Nature',
      'duration': '5',
      'is_premium': false, // ✅ Free
    },
    {
      'id': '2',
      'title': 'Rainfall',
      'description': 'Hear steady raindrops on a quiet night.',
      'asset': 'sounds/rain.mp3',
      'category': 'Rain',
      'duration': '4',
      'is_premium': false, // ✅ Free
    },
    {
      'id': '3',
      'title': 'Forest Birds',
      'description': 'Morning chirps in a sunlit forest.',
      'asset': 'sounds/forest.mp3',
      'category': 'Nature',
      'duration': '6',
      'is_premium': false, // ✅ Free
    },
    {
      'id': '4',
      'title': 'Rainforest Retreat',
      'description': 'Soft rain through green leaves and distant birds.',
      'asset': 'sounds/rainforest_retreat.mp3',
      'category': 'Rain',
      'duration': '7',
      'is_premium': true, // 🔒 Premium
    },
    {
      'id': '5',
      'title': 'Ocean Waves',
      'description': 'Gentle waves under a starry sky.',
      'asset': 'sounds/ocean_waves.mp3',
      'category': 'Nature',
      'duration': '5',
      'is_premium': true, // 🔒 Premium
    },
    {
      'id': '6',
      'title': 'Mountain Breeze',
      'description': 'Cool breeze through pine trees.',
      'asset': 'sounds/mountain_breeze.mp3',
      'category': 'Nature',
      'duration': '4',
       'is_premium': true, // 🔒 Premium
    },
    {
      'id': '7',
      'title': 'Night Calm',
      'description': 'Soft tones for peaceful sleep.',
      'asset': 'sounds/night_calm.mp3',
      'category': 'Sleep',
      'duration': '8',
      'is_premium': true, // 🔒 Premium
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserPlan();
    _loadFavorites();
    _seedDefaultSounds();

    // Simulate loading (if needed)
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        isLoading = false;
      });
    });
  }

  /// 🔹 Seed default sounds into Firebase if missing
Future<void> _seedDefaultSounds() async {
  final soundsRef = FirebaseFirestore.instance.collection("sounds");

  for (var sound in _sound) {
    final docRef = soundsRef.doc(sound['id']); // static ID use karenge
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'title': sound['title'],
        'description': sound['description'],
        'asset': sound['asset'],
        'category': sound['category'],
        'duration': sound['duration'],
        'is_premium': sound['is_premium'],
      });
    }
  }
}

/// 🔹 Merge static + firebase sounds
List<Map<String, dynamic>> _mergeSounds(List<Map<String, dynamic>> firebaseSounds) {
  return [..._sound, ...firebaseSounds];
}

  Future<void> _loadUserPlan() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final userDoc = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();

  setState(() {
    planType = userDoc['plan_type'] ?? 'free_trial'; // ✅ Default
  });
}

  void playSound(String soundUrl) async {
    if (isPlaying) {
      await player.pause();
    } else {
      await player.play(UrlSource(soundUrl));
    }
    setState(() {
      isPlaying = !isPlaying;
    });
  }

void _togglePlay(String asset) async {
  String relativePath = asset.replaceFirst('assets/', '');
  if (_playingAsset == asset) {
    if (isPlaying) {
      await _player.pause();
      setState(() => isPlaying = false);
    } else {
      await _player.resume();
      setState(() => isPlaying = true);
    }
  } else {
    await _player.stop();
    await _player.play(AssetSource(relativePath));
    setState(() {
      _playingAsset = asset;
      isPlaying = true;
    });
  }
}


  Future<void> _loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .get();

    setState(() {
      _favorites = snapshot.docs.map((doc) => doc.id).toSet();
    });
  }

  Future<void> _toggleFavorite(String soundId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(soundId);

    if (_favorites.contains(soundId)) {
      await docRef.delete();
      setState(() => _favorites.remove(soundId));
    } else {
      await docRef.set({'favoritedAt': Timestamp.now()});
      setState(() => _favorites.add(soundId));
    }
  }

//   void _handleSoundTap(Map<String, dynamic> sound) async {
//   final userDoc = await FirebaseFirestore.instance
//       .collection('users')
//       .doc(user!.uid)
//       .get();

//   final planType = userDoc['plan_type'];

//   if (sound['is_premium'] == true && planType == 'free_trial') {
//     _showUpgradeDialog();
//   } else {
//     _togglePlay(sound['asset']!);
//   }
// }
void _handleSoundTap(Map<String, dynamic> sound) async {
  if (sound['is_premium'] == true && planType == 'free_trial') {
    _showUpgradeDialog();
  } else {
    _togglePlay(sound['asset']);
  }
}


void _showUpgradeDialog() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Premium Feature 🔒"),
      content: Text("Upgrade to Premium to unlock this sound."),
      actions: [
        TextButton(
          child: Text("Cancel"),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          child: Text("Upgrade Now"),
          onPressed: () {
            Navigator.pop(context);
            _showUpgradeModal();
          },
        ),
      ],
    ),
  );
}

void _showUpgradeModal() {
  showModalBottomSheet(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => Container(
      padding: EdgeInsets.all(20),
       height: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
           Icon(Icons.queue_music, size: 64, color: Colors.amber),
                SizedBox(height: 12),
          Text("🌟 Upgrade to Premium", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text("Unlock all ambient sounds and enjoy unlimited relaxation."),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
                    Navigator.pop(context); // close the current dialog first
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UpgradeModal(), // replace UpgradeModal with UpgradePage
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
    ),
  );
}

  List<Map<String, dynamic>> get _filteredSounds {
    return _sound.where((sound) {
      final matchesCategory =
          selectedCategory == 'All' || sound['category'] == selectedCategory;
      final matchesSearch =
          searchQuery.isEmpty ||
          (sound['title']?.toLowerCase().contains(searchQuery.toLowerCase()) ??
              false) ||
          (sound['description']?.toLowerCase().contains(
                searchQuery.toLowerCase(),
              ) ??
              false);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      //  extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Ambient Sounds"),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        elevation: 4,
        foregroundColor: Colors.white,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB2FFB2), Color(0xFF2E7D32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: TextField(
                      onChanged: (value) => setState(() => searchQuery = value),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.9),
                        hintText: 'Search sounds...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  // Categories
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final isSelected = selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (_) =>
                                setState(() => selectedCategory = category),
                            selectedColor: Colors.green.shade300,
                            backgroundColor: Colors.grey.shade200,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Sound List
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection("sounds").snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        // Firebase sounds list
                        final firebaseSounds = snapshot.data!.docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return {
                            'id': doc.id,
                            'title': data['title'] ?? '',
                            'description': data['description'] ?? '',
                            'asset': data['asset'] ?? '',
                            'category': data['category'] ?? 'Other',
                            'duration': data['duration'] ?? '0',
                            'is_premium': data['is_premium'] ?? false,
                          };
                        }).toList();

                        // Merge static + firebase
                        final allSounds = _mergeSounds(firebaseSounds);

                        // Apply search/category filters
                        final filteredSounds = allSounds.where((sound) {
                          final matchesCategory = selectedCategory == 'All' || sound['category'] == selectedCategory;
                          final matchesSearch = searchQuery.isEmpty ||
                              (sound['title']?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false) ||
                              (sound['description']?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false);
                          return matchesCategory && matchesSearch;
                        }).toList();

                        return filteredSounds.isEmpty
                            ? const Center(child: Text("No sounds found."))
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: filteredSounds.length,
                                itemBuilder: (context, index) {
                                  final sound = filteredSounds[index];
                                  final isThisPlaying = _playingAsset == sound['asset'] && isPlaying;

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                      title: Text(sound['title'] ?? '',
                                          style: GoogleFonts.poppins(
                                            fontSize: isTablet ? 20 : 16,
                                            fontWeight: FontWeight.w500,
                                          )),
                                      subtitle: Text(
                                        "Duration: ${sound['duration']} sec",
                                        style: GoogleFonts.poppins(fontSize: 14),
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (sound['is_premium'] == true && planType == 'free_trial')
                                            IconButton(
                                              icon: Icon(Icons.lock, color: Colors.grey, size: isTablet ? 28 : 24),
                                              onPressed: () => _showUpgradeDialog(),
                                            )
                                          else
                                            IconButton(
                                              icon: Icon(
                                                isThisPlaying ? Icons.pause_circle : Icons.play_circle,
                                                color: Colors.green,
                                                size: isTablet ? 36 : 28,
                                              ),
                                              onPressed: () => _handleSoundTap(sound),
                                            ),
                                          if (!(sound['is_premium'] == true && planType == 'free_trial'))
                                            IconButton(
                                              icon: Icon(
                                                _favorites.contains(sound['id'])
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                color: Colors.red,
                                                size: isTablet ? 28 : 24,
                                              ),
                                              onPressed: () => _toggleFavorite(sound['id']!),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

//.............. MeditationApp.......................

class MeditationApp extends StatelessWidget {
  const MeditationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guided Meditations',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade700,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const GuidedMeditationsPage(),
    );
  }
}

class GuidedMeditationsPage extends StatelessWidget {
  const GuidedMeditationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> meditations = [
      {
        'title': 'Morning Calm',
        'desc': 'A 5-minute meditation to start your day with peace.',
        'steps': [
          'Sit comfortably and close your eyes.',
          'Take a deep breath and relax your body.',
          'Feel the morning energy around you.',
          'Smile gently and breathe calmly.',
          'Think of one goal for the day.',
          'Open your eyes and feel refreshed.',
        ],
      },
      {
        'title': 'Stress Relief',
        'desc': 'A 10-minute session to release tension.',
        'steps': [
          'Find a quiet space and sit down.',
          'Inhale deeply and feel your belly expand.',
          'Exhale slowly through your mouth.',
          'Let go of any tension in your shoulders.',
          'Imagine a calming place like a beach.',
          'Let your thoughts drift like clouds.',
        ],
      },
      {
        'title': 'Gratitude Flow',
        'desc': 'A 7-minute meditation to reflect on gratitude.',
        'steps': [
          'Sit quietly and close your eyes.',
          'Think of one thing you are grateful for.',
          'Feel the warmth of that gratitude.',
          'Let it spread through your body.',
          'Say "Thank you" in your mind.',
          'Stay in this feeling for a moment.',
        ],
      },
      {
        'title': 'Nighttime Serenity',
        'desc': 'A 10-minute meditation to unwind before bed.',
        'steps': [
          'Lie down in your bed and breathe slowly.',
          'Close your eyes and relax your face.',
          'Feel your body becoming heavier.',
          'Let go of today\'s thoughts.',
          'Imagine a peaceful night sky.',
          'Fall gently into deep calmness.',
        ],
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Guided Meditations"),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        elevation: 4,
        foregroundColor: Colors.black,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB2FFB2), Color(0xFF2E7D32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          itemCount: meditations.length,
          itemBuilder: (context, index) {
            return Card(
              margin: const EdgeInsets.all(12),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(
                  meditations[index]['title']!,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  meditations[index]['desc']!,
                  style: const TextStyle(color: Colors.black),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MeditationDetailPage(
                        title: meditations[index]['title']!,
                        instructions: List<String>.from(
                          meditations[index]['steps'],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

//.............. MeditationDetailPage.......................

class MeditationDetailPage extends StatefulWidget {
  final String title;
  final List<String> instructions;

  const MeditationDetailPage({
    super.key,
    required this.title,
    required this.instructions,
  });

  @override
  State<MeditationDetailPage> createState() => _MeditationDetailPageState();
}

class _MeditationDetailPageState extends State<MeditationDetailPage> {
  int currentStep = 1;
  int secondsRemaining = 5;

  late final PageController _pageController;
  late List<String> instructions;
  late int totalSteps;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    instructions = widget.instructions;
    totalSteps = instructions.length;
    startTimer();
  }

  void startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (secondsRemaining > 0) {
        setState(() {
          secondsRemaining--;
        });
        startTimer();
      } else if (currentStep < totalSteps) {
        setState(() {
          currentStep++;
          secondsRemaining = 5;
        });
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
        startTimer();
      }
    });
  }

  Future<void> _saveMeditationProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final meditationData = {
      'title': widget.title,
      'completedAt': Timestamp.now(),
      'stepsCompleted': totalSteps,
      'duration': totalSteps * 5, // assuming 5 sec per step
    };

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('meditation_progress')
          .add(meditationData);
      debugPrint("Meditation progress saved successfully.");
    } catch (e) {
      debugPrint("Error saving meditation progress: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: AppBar(
         
          title: Text(widget.title),
         backgroundColor: Colors.green.shade700,
          elevation: 0,
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB2FFB2), Color(0xFF2E7D32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Text(
                instructions[currentStep - 1],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 120,
                    width: 120,
                    child: ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return const LinearGradient(
                          colors: [Color(0xFFB2FFB2), Color(0xFF2E7D32)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds);
                      },
                      child: CircularProgressIndicator(
                        value: secondsRemaining / 5,
                        strokeWidth: 10,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    "00:${secondsRemaining.toString().padLeft(2, '0')}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                "Step $currentStep / $totalSteps",
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
              const SizedBox(height: 24),
              if (currentStep == totalSteps)
                const TextField(
                  decoration: InputDecoration(
                    hintText: "What's one thing you're excited for today?",
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.deepOrange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: MaterialButton(
                  onPressed: () async {
                    await _saveMeditationProgress(); // ✅ Save to backend
                    if (mounted) Navigator.pop(context);
                  },
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const Text(
                    "Complete Meditation",
                    style: TextStyle(color: Colors.white),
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
