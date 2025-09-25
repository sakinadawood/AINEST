import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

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

class Splashflow extends StatefulWidget {
  const Splashflow({super.key});

  @override
  State<Splashflow> createState() => _SplashflowState();
}

class _SplashflowState extends State<Splashflow> {
 
  @override
  Widget build(BuildContext context) {
    return const FlowOnboarding();
  }
}

class FlowOnboarding extends StatelessWidget {
  const FlowOnboarding({super.key});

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
                     colors: [Color(0xFFFFE0B2), Color(0xFFF57C00)],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
             Lottie.asset('assets/lottie/flow_animation.json', height: 300),
                // 🌿 Right side icon
                const Positioned(
                  top: 40,
                  right: 20,
                  child: Icon(Icons.eco, color: Colors.green, size: 36),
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
                           'Manage Your\nDaily Todo',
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
                          'All the features of FlowZone work together\nso you can work more.',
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
                               builder: (_) => const Flowzone(),
                            ),
                          );
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                                colors: [Color(0xFFFFE0B2), Color(0xFFF57C00)],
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
                  child: Icon(
                 Icons.local_florist,
                    color: Colors.green,
                    size: 32,
                  ),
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

class Flowzone extends StatefulWidget {
  const Flowzone({super.key});

  @override
  State<Flowzone> createState() => _FlowzoneState();
}

class _FlowzoneState extends State<Flowzone> {
  bool isDarkMode = false;
  int taskStreak = 0;
  late Timer _timer;
  Timer? _tipsTimer;
  List<String> quotes = [];
  List<String> tips = [];
  String quoteIcon = '';
  String quote = '';
  DateTime? lastStreakDate;
  late SharedPreferences prefs;

  int currentQuoteIndex = 0;
  int currentTipIndex = 0;

  // final List<Map<String, String>> quotes = [
  //   {
  //     "text": "Believe you can and you're halfway there.",
  //     "icon": "assets/lottie/rocket.json",
  //   },
  //   {
  //     "text": "Push yourself, because no one else will do it for you.",
  //     "icon": "assets/lottie/target.json",
  //   },
  //   {
  //     "text": "Don’t watch the clock; do what it does. Keep going.",
  //     "icon": "assets/lottie/clock.json",
  //   },
  //   {
  //     "text": "Success is the sum of small efforts repeated daily.",
  //     "icon": "assets/lottie/steps.json",
  //   },
  // ];

 @override
void initState() {
  super.initState();
  _setFallbackTips(); // <-- ensures tips is never empty

  loadStreakFromFirestore();
  loadStreakData();
  _fetchQuotes();
  _fetchTipsFromAI();

  _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
    if (quotes.isNotEmpty) {
      setState(() {
        currentQuoteIndex = (currentQuoteIndex + 1) % quotes.length;
      });
    }
  });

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
            {"role": "system", "content": "You are a flowzone assistant."},
            {
              "role": "user",
              "content":
                  "Give me 5 short motivational tips, each under 10 words.",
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
        tips = ["Push yourself, 🥦", "because no one else will do it for you. 💡"];
      });
    }
  }

    void _setFallbackTips() {
    tips = [
       "“Believe you can and you're halfway there.” 🚀",
      "“Push yourself, because no one else will do it for you.” 🎯",
      "“Don’t watch the clock; do what it does. Keep going.” 🕰️",
      "“Success is the sum of small efforts repeated daily.” 👣",
     "“Believe you can do it.” ✊",
    ];
  }

  Future<void> _fetchQuotes() async {
  try {
    final response = await http.get(Uri.parse(
        'https://api.quotable.io/quotes?tags=motivational|wisdom&limit=5'));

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
        quotes.add("“Push yourself, because no one else will do it for you.”");
      });
    }
  } catch (e) {
    setState(() {
      quotes.add("“Success is the sum of small efforts repeated daily.”");
    });
  }
}

  void resetStreak() async {
    setState(() {
      taskStreak = 0;
      lastStreakDate = null;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('taskStreak', 0);
    await prefs.remove('lastStreakDate');
  }

  Future<void> loadStreakData() async {
    prefs = await SharedPreferences.getInstance();

    setState(() {
      taskStreak = prefs.getInt('taskStreak') ?? 0;

      String? dateStr = prefs.getString('lastStreakDate');
      lastStreakDate = DateTime.tryParse(dateStr!);
        });

    // Check for missed day and reset streak if needed
    if (lastStreakDate != null) {
      DateTime today = DateTime.now();
      DateTime last = DateTime(
        lastStreakDate!.year,
        lastStreakDate!.month,
        lastStreakDate!.day,
      );
      DateTime yesterday = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: 1));

      if (last.isBefore(yesterday)) {
        resetStreak(); // missed a day
      }
    }
  }

  // void getRandomQuote() {
  //   final random = Random();
  //   final selected = quotes[random.nextInt(quotes.length)];
  //   setState(() {
  //     quote = selected["text"]!;
  //     quoteIcon = selected["icon"]!;
  //   });
  // }

  void giveHaptic() {
    HapticFeedback.lightImpact();
  }

  Future<void> addStreakToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final uid = user.uid;
      final timestamp = Timestamp.now();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('streaks')
          .add({'value': taskStreak, 'date': timestamp});

      print('Streak saved successfully!');
    } else {
      print('User not logged in');
    }
  }

  Future<void> loadStreakFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final uid = user.uid;

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('streaks')
          .orderBy('date', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        final lastDate = (data['date'] as Timestamp?)?.toDate();
        final today = DateTime.now();
        final isSameDay =
            lastDate != null &&
            lastDate.year == today.year &&
            lastDate.month == today.month &&
            lastDate.day == today.day;

        setState(() {
          taskStreak = data['value'] ?? 0;
        });

        print('Streak loaded: $taskStreak');
      }
    }
  }

  Future<void> incrementStreak() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final uid = user.uid;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final userDocRef = FirebaseFirestore.instance
          .collection('users')
          .doc(uid);
      final streaksRef = userDocRef.collection('streaks');
      final streakDocId = "${today.year}-${today.month}-${today.day}";

      final snapshot = await streaksRef
          .orderBy('date', descending: true)
          .limit(1)
          .get();

      DateTime? lastDate;
      if (snapshot.docs.isNotEmpty) {
        final lastData = snapshot.docs.first.data();
        final lastTimestamp = lastData['date'] as Timestamp?;
        if (lastTimestamp != null) {
          lastDate = DateTime(
            lastTimestamp.toDate().year,
            lastTimestamp.toDate().month,
            lastTimestamp.toDate().day,
          );
        }
      }

      final difference = lastDate != null
          ? today.difference(lastDate).inDays
          : null;

      if (difference == null || difference == 1) {
        // ✅ New day or first time
        setState(() {
          taskStreak = (difference == 1) ? taskStreak + 1 : 1;
        });
      } else if (difference == 0) {
        // ⛔ Already recorded today
        print("Today's streak already counted.");
        return;
      } else {
        // ❌ Missed a day
        setState(() {
          taskStreak = 1;
        });
      }

      // Save updated streak with today's date
      await streaksRef.doc(streakDocId).set({
        'value': taskStreak,
        'date': Timestamp.fromDate(today),
      });

      giveHaptic();
      print("🔥 Streak updated to: $taskStreak");

      // 🎉 Show reward if 7 days
      if (taskStreak == 7) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("🏅 Congratulations!"),
            content: const Text(
              "You've unlocked the Bronze Badge for a 7-day streak!",
            ),
            actions: [
              TextButton(
                child: const Text("Awesome!"),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      }

      if (lastStreakDate != null) {
        DateTime last = DateTime(
          lastStreakDate!.year,
          lastStreakDate!.month,
          lastStreakDate!.day,
        );

        if (last == today) {
          showAlreadyCompletedDialog();
          return;
        }
      }
      setState(() {
        taskStreak++;
        lastStreakDate = now;
      });

      // Save to SharedPreferences
      prefs.setInt('taskStreak', taskStreak);
      prefs.setString('lastStreakDate', lastStreakDate!.toIso8601String());

      giveHaptic(); // optional feedback
    }

    void resetStreak() {
      setState(() {
        taskStreak = 0;
        lastStreakDate = null;
      });

      prefs.setInt('taskStreak', 0);
      prefs.remove('lastStreakDate');
    }
  }

  void showAlreadyCompletedDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.deepOrange),
            SizedBox(width: 8),
            Text("Streak Already Counted"),
          ],
        ),
        content: Text(
          "🔥 You've already added a streak for today. Come back tomorrow!",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK", style: TextStyle(color: Colors.deepOrange)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
     final screenWidth = MediaQuery.of(context).size.width;
     final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // ── Gradient Background ──
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDarkMode
                    ? [Color(0xFF141E30), Color(0xFF243B55), Color(0xFFFF5F6D)]
                    : [Color(0xFFFFF1EB), Color(0xFFFFD6A5), Color(0xFFFFA69E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // ── Optional Lottie BG Animation ──
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.15,
                child: Lottie.asset(
                  isDarkMode
                      ? 'assets/lottie/Stars.json'
                      : 'assets/lottie/Flower.json',
                  fit: BoxFit.cover,
                  repeat: true,
                ),
              ),
            ),
          ),

          // ── Foreground Content ──
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Welcome Card ──
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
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
                                : Colors.deepOrange,
                            size: 20,
                          ),
                          onPressed: () {
                            Navigator.pop(
                              context,
                            ); // or pushReplacementNamed if needed
                          },
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            "Welcome to FlowZone 👋",
                             maxLines: 1,
                            style: TextStyle(
                              fontSize: screenWidth * 0.04,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrange,
                            ),
                            //overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // const Spacer(),
                        SizedBox(width: 10),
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

                  const SizedBox(height: 20),

                  // ── Quote of the Day ──
                   // Rotating Healthy Tip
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
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                 child: Row(
                    children: [
                      if (quoteIcon.isNotEmpty)
                        Lottie.asset(
                          quoteIcon,
                          height: 60,
                          width: 60,
                          repeat: true,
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
                      // IconButton(
                      //   icon: Icon(Icons.refresh, color: Colors.deepOrange),
                      //   onPressed: () {
                      //     giveHaptic();
                      //     getRandomQuote();
                      //   },
                      // ),
                  //   ],
                  // ),

                  const SizedBox(height: 15),

                  // ── Streak Display ──
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.local_fire_department,
                                  color: Colors.orange,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Streak: $taskStreak days",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode
                                        ? Colors.white70
                                        : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "You've been consistent for $taskStreak days! Keep it up!",
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode
                                    ? Colors.white60
                                    : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          incrementStreak();
                          giveHaptic();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrangeAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text("Complete Task"),
                      ),
                    ],
                  ),

               
                  const SizedBox(height: 20),

                  // ── Feature Cards ──
                 Expanded(
  child: GridView.count(
    crossAxisCount: 2,
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
    children: [
      _FeatureCard(
        title: '✅ To-Do List',
        isDarkMode: isDarkMode, // <-- pass here
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SmartToDoPage()),
          );
        },
      ),
      _FeatureCard(
        title: '⏱️ Pomodoro Timer',
        isDarkMode: isDarkMode,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PomodoroPage()),
          );
        },
      ),
      _FeatureCard(
        title: '📊 Stats',
        isDarkMode: isDarkMode,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const StatsPage()),
          );
        },
      ),
      _FeatureCard(
        title: '💡 AI Tips',
        isDarkMode: isDarkMode,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AITipsPage()),
          );
        },
      ),
    ],
  ),
)

                ],
              ),
            ),
          ),
        ],
      ),

    );
  }

  
}

/* ───────────────────── FeatureCard Widget ───────────────────── */
class _FeatureCard extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool isDarkMode; // <-- new

  const _FeatureCard({
    required this.title,
    required this.onTap,
    required this.isDarkMode, // <-- new
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: isDarkMode ? Colors.black.withOpacity(0.8) : Colors.white, // ✅ works now
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(20),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black.withOpacity(0.8), // ✅ text adapts
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}




//...........SmartToDoPage.............

class SmartToDoPage extends StatefulWidget {
  const SmartToDoPage({super.key});

  @override
  State<SmartToDoPage> createState() => _SmartToDoPageState();
}

class _SmartToDoPageState extends State<SmartToDoPage>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> tasks = [];
  TextEditingController taskController = TextEditingController();
  DateTime? selectedDateTime;
  String selectedCategory = 'All';

  // int _selectedIndex = 1;

  // void _onNavItemTapped(int index) {
  //   if (index == _selectedIndex) return;
  //   setState(() => _selectedIndex = index);

  //   switch (index) {
  //     case 0:
  //       Navigator.pushReplacementNamed(context, '/Home');
  //       break;
  //     case 1:
  //       Navigator.pushReplacementNamed(context, '/To-Do');
  //       break;
  //     case 2:
  //       Navigator.pushReplacementNamed(context, '/Pomodoro');
  //       break;
  //     case 3:
  //       Navigator.pushReplacementNamed(context, '/Stats');
  //       break;
  //     case 4:
  //       Navigator.pushReplacementNamed(context, '/AiTips');
  //       break;
  //     case 5:
  //       _confirmLogout(context);
  //       break;
  //   }
  // }

  final List<String> categories = [
    'All',
    'Work',
    'Personal',
    'Study',
    'Fitness',
  ];
  final Map<String, String> categoryEmojis = {
    'Work': '💼',
    'Personal': '🏠',
    'Study': '📚',
    'Fitness': '💪',
  };

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  // void _confirmLogout(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext dialogContext) {
  //       return AlertDialog(
  //         title: const Text("Logout"),
  //         content: const Text("Are you sure you want to log out?"),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.of(dialogContext).pop(), // Cancel
  //             child: const Text("Cancel"),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(dialogContext).pop(); // Close dialog
  //               _logoutUser(context); // Proceed to logout
  //             },
  //             child: const Text("Logout"),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // void _logoutUser(BuildContext context) async {
  //   // Example: Firebase logout (uncomment if using)
  //   await FirebaseAuth.instance.signOut();

  //   // Navigate to login and clear stack
  //   Navigator.pushNamedAndRemoveUntil(
  //     context,
  //     '/signin', // Change this to your login route
  //     (route) => false, // Remove all routes
  //   );
  // }

  // Future<void> loadTasks() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final String? savedTasks = prefs.getString('smart_tasks');
  //   if (savedTasks != null) {
  //     setState(() {
  //       tasks = List<Map<String, dynamic>>.from(json.decode(savedTasks));
  //     });
  //   }
  // }

  Future<void> loadTasks() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final uid = user.uid;
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('smart_tasks')
          .get();

      setState(() {
        tasks = snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            'text': doc['text'],
            'done': doc['done'],
            'category': doc['category'],
            'dateTime': doc['dateTime']?.toDate().toIso8601String(),
          };
        }).toList();
      });
    }
  }

  // Future<void> saveTasks() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.setString('smart_tasks', json.encode(tasks));
  // }

  // void addTask(String text, String category, DateTime? dateTime) {
  //   setState(() {
  //     tasks.insert(0, {
  //       'text': text,
  //       'done': false,
  //       'category': category,
  //       'dateTime': dateTime?.toIso8601String(),
  //     });
  //   });
  //   saveTasks();
  //   taskController.clear();
  //   selectedDateTime = null;
  // }

  Future<void> addTask(String text, String category, DateTime? dateTime) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final uid = user.uid;
      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('smart_tasks')
          .add({
            'text': text,
            'done': false,
            'category': category,
            'dateTime': dateTime != null ? Timestamp.fromDate(dateTime) : null,
          });

      setState(() {
        tasks.insert(0, {
          'id': docRef.id,
          'text': text,
          'done': false,
          'category': category,
          'dateTime': dateTime?.toIso8601String(),
        });
      });
    }
    taskController.clear();
    selectedDateTime = null;
  }

  Future<void> deleteTask(int index) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final uid = user.uid;
      final taskId = tasks[index]['id'];
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('smart_tasks')
          .doc(taskId)
          .delete();

      setState(() {
        tasks.removeAt(index);
      });
    }
  }

  Future<void> toggleDone(int index) async {
    HapticFeedback.lightImpact();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final uid = user.uid;
      final task = tasks[index];
      final taskId = task['id'];
      final updatedDone = !(task['done'] as bool);

      setState(() {
        tasks[index]['done'] = updatedDone;
      });

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('smart_tasks')
          .doc(taskId)
          .update({'done': updatedDone});
    }
  }

  void showAddTaskDialog() {
    String selected = categories[1];
    DateTime? tempSelectedDateTime = selectedDateTime; // use local var
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text('Add Task'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: taskController,
                    decoration: const InputDecoration(hintText: 'Enter task'),
                  ),
                  DropdownButton<String>(
                    value: selected,
                    items: categories.where((c) => c != 'All').map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() {
                        selected = value!;
                      });
                    },
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: const Text("Pick Date & Time"),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time != null) {
                          setModalState(() {
                            tempSelectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    if (taskController.text.trim().isNotEmpty) {
                      setState(() {
                        selectedDateTime = tempSelectedDateTime;
                      });
                      addTask(
                        taskController.text.trim(),
                        selected,
                        selectedDateTime,
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget buildTaskListForCategory(String category) {
    final List<Map<String, dynamic>> categoryTasks = category == 'All'
        ? tasks
        : tasks.where((task) => task['category'] == category).toList();

    if (categoryTasks.isEmpty) {
      return const SizedBox.shrink();
    }

    return ExpansionTile(
      title: Text(
        '${categoryEmojis[category] ?? ''} $category',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      children: categoryTasks.map((task) {
        final int realIndex = tasks.indexOf(task);
        return FadeInUp(
          duration: const Duration(milliseconds: 300),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: ListTile(
              leading: Checkbox(
                value: task['done'],
                onChanged: (_) => toggleDone(realIndex),
              ),
              title: Text(
                task['text'],
                style: TextStyle(
                  decoration: task['done'] ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task['category']),
                  if (task['dateTime'] != null)
                    Text(
                      DateFormat(
                        'yyyy-MM-dd – kk:mm',
                      ).format(DateTime.parse(task['dateTime'])),
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => deleteTask(realIndex),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFF1EB), Color(0xFFFFD6A5), Color(0xFFFFA69E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            "Smart To-Do List 📝",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color.fromARGB(255, 224, 93, 54),
          elevation: 0,
        ),
        body: Column(
          children: [
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) =>
                          setState(() => selectedCategory = category),
                      selectedColor: Colors.deepOrange,
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: tasks.isEmpty
                  ? Center(
                      child: Lottie.asset(
                        'assets/lottie/empty.json',
                        width: 200,
                      ),
                    )
                  : ListView(
                      children: selectedCategory == 'All'
                          ? categories
                                .where((cat) => cat != 'All')
                                .map((cat) => buildTaskListForCategory(cat))
                                .toList()
                          : [buildTaskListForCategory(selectedCategory)],
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: showAddTaskDialog,
          label: const Text('Add Task'),
          icon: const Icon(Icons.add),
          backgroundColor: Colors.deepOrange,
        ),
        // bottomNavigationBar: _buildBottomNav(),
        // bottomNavigationBar: Container(
        //   decoration: BoxDecoration(
        //     color: Colors.black.withOpacity(0.5),
        //     borderRadius: const BorderRadius.only(
        //       topLeft: Radius.circular(30),
        //       topRight: Radius.circular(30),
        //     ),
        //     boxShadow: [
        //       BoxShadow(
        //         color: Colors.black.withOpacity(0.2),
        //         blurRadius: 20,
        //         offset: const Offset(0, -4),
        //       ),
        //     ],
        //   ),
        //   child: ClipRRect(
        //     borderRadius: const BorderRadius.only(
        //       topLeft: Radius.circular(30),
        //       topRight: Radius.circular(30),
        //     ),
        //     child: BackdropFilter(
        //       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        //       child: BottomNavigationBar(
        //         currentIndex: _selectedIndex,
        //         onTap: _onNavItemTapped,
        //         backgroundColor: Colors.transparent,
        //         elevation: 0,
        //         type: BottomNavigationBarType.fixed,
        //         selectedItemColor: Colors.cyan,
        //         unselectedItemColor: const Color(0xB388B4FF),
        //         selectedLabelStyle: const TextStyle(
        //           fontWeight: FontWeight.bold,
        //         ),
        //         unselectedLabelStyle: const TextStyle(
        //           fontWeight: FontWeight.w400,
        //         ),
        //         items: const [
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.home),
        //             label: 'Home',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.check_circle_outline),
        //             label: 'To-Do',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.timer),
        //             label: 'Pomodoro',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.bar_chart),
        //             label: 'Stats',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.tips_and_updates),
        //             label: 'AITips',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.logout),
        //             label: 'Logout',
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
        // ),
      ),
    );
  }

  //   Widget _buildBottomNav() {
  //     final isDark = Theme.of(context).brightness == Brightness.dark;

  //    final List<Color> selectedColors = [
  //       Colors.deepOrange,
  //       Colors.cyan,
  //       Colors.green,
  //       Colors.purple,
  //       Colors.orange,
  //       Colors.redAccent,
  //     ];

  //     final icons = [
  //       Icons.home,
  //       Icons.check_circle_outline,
  //       Icons.timer,
  //       Icons.bar_chart,
  //       Icons.tips_and_updates,
  //       Icons.logout,
  //     ];

  //     final labels = [
  //       'Home',
  //       'To-Do',
  //       'Pomodoro',
  //       'Stats',
  //       'AI Tips',
  //       'Logout'
  //     ];

  //     return Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
  //     child: Container(
  //        decoration: BoxDecoration(
  //         gradient: LinearGradient(
  //           colors: isDark
  //               ? [Colors.black87, Colors.black54]
  //               : [Colors.grey.shade100, Colors.white],
  //           begin: Alignment.topLeft,
  //           end: Alignment.bottomRight,
  //         ),
  //         borderRadius: BorderRadius.circular(35),
  //         boxShadow: [
  //           BoxShadow(
  //             color: isDark
  //                 ? Colors.black.withOpacity(0.3)
  //                 : Colors.grey.withOpacity(0.15),
  //             blurRadius: 12,
  //             offset: const Offset(0, 6),
  //           ),
  //         ],
  //       ),
  //       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceAround,
  //         children: List.generate(icons.length, (index) {
  //           final isSelected = _selectedIndex == index;
  //           return GestureDetector(
  //             onTap: () {
  //               if (index == 5) {
  //                 _confirmLogout(context); // Show dialog before logging out
  //               } else {
  //                _onNavItemTapped(index);
  //               }
  //             },
  //             child: AnimatedContainer(
  //                     duration: const Duration(milliseconds: 300),
  //                     padding: const EdgeInsets.symmetric(
  //                       horizontal: 12,
  //                       vertical: 6,
  //                     ),
  //                     decoration: isSelected
  //                         ? BoxDecoration(
  //                             color: selectedColors[index].withOpacity(0.15),
  //                             borderRadius: BorderRadius.circular(16),
  //                             boxShadow: [
  //                               BoxShadow(
  //                                 color: selectedColors[index].withOpacity(0.3),
  //                                 blurRadius: 8,
  //                                 offset: const Offset(0, 3),
  //                               ),
  //                             ],
  //                           )
  //                         : null,
  //                     child: AnimatedSwitcher(
  //                       duration: const Duration(milliseconds: 400),
  //                       switchInCurve: Curves.easeOut,
  //                       switchOutCurve: Curves.easeIn,
  //                       transitionBuilder: (child, animation) {
  //                         return SlideTransition(
  //                           position: Tween<Offset>(
  //                             begin: const Offset(0.0, 0.3),
  //                             end: Offset.zero,
  //                           ).animate(animation),
  //                           child: ScaleTransition(
  //                             scale: animation,
  //                             child: child,
  //                           ),
  //                         );
  //                       },
  //                       child: Column(
  //                         key: ValueKey<bool>(isSelected),
  //                         mainAxisSize: MainAxisSize.min,
  //                         children: [
  //                           Icon(
  //                             icons[index],
  //                             color: isSelected
  //                                 ? selectedColors[index]
  //                                 : const Color(0xFF222222),
  //                             size: isSelected ? 28 : 24,
  //                           ),
  //                           if (isSelected)
  //                             Padding(
  //                               padding: const EdgeInsets.only(top: 4),
  //                               child: Text(
  //                                 labels[index],
  //                                 style: TextStyle(
  //                                   fontSize: 12,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: selectedColors[index],
  //                                ),
  //                         ),
  //                       ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           );
  //         }),
  //       ),
  //     ),
  //   );
  // }
}

//...........PomodoroTimerPage.............

class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage>
    with TickerProviderStateMixin {
  int workDuration = 25 * 60;
  int shortBreak = 5 * 60;
  int longBreak = 15 * 60;
  int remainingSeconds = 25 * 60;
  bool isRunning = false;
  bool isBreak = false;
  bool isMuted = false;
  bool autoStart = false;
  int completedRounds = 0;
  Timer? timer;
  final player = AudioPlayer();

  late AnimationController _quoteController;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DocumentReference get pomodoroDoc => _firestore
      .collection('users')
      .doc(uid)
      .collection('pomodoro')
      .doc('today');

  // int _selectedIndex = 2;

  // void _onNavItemTapped(int index) {
  //   if (index == _selectedIndex) return;
  //   setState(() => _selectedIndex = index);

  //   switch (index) {
  //     case 0:
  //       Navigator.pushReplacementNamed(context, '/Home');
  //       break;
  //     case 1:
  //       Navigator.pushReplacementNamed(context, '/To-Do');
  //       break;
  //     case 2:
  //       Navigator.pushReplacementNamed(context, '/Pomodoro');
  //       break;
  //     case 3:
  //       Navigator.pushReplacementNamed(context, '/Stats');
  //       break;
  //     case 4:
  //       Navigator.pushReplacementNamed(context, '/AiTips');
  //       break;
  //     case 5:
  //       _confirmLogout(context);
  //       break;
  //   }
  // }

  @override
  void initState() {
    super.initState();
    _quoteController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    loadPomodoroData();
  }

  void _showTimerPicker(
    String label,
    int initialValue,
    Function(int) onSelected,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        int selectedValue = initialValue ~/ 60;

        return Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Set $label Duration (minutes)',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(
                    initialItem: selectedValue,
                  ),
                  itemExtent: 40,
                  onSelectedItemChanged: (int value) {
                    selectedValue = value;
                  },
                  children: List<Widget>.generate(
                    121, // 0 to 120 minutes
                    (index) => Center(child: Text('$index min')),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onSelected(selectedValue * 60);
                },
                child: const Text('Set Timer'),
              ),
            ],
          ),
        );
      },
    );
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        setState(() {
          remainingSeconds--;
        });
      } else {
        timer.cancel();
        if (!isBreak) {
          completedRounds++;
          savePomodoroData();
          isBreak = true;
          remainingSeconds = completedRounds % 4 == 0 ? longBreak : shortBreak;
        } else {
          isBreak = false;
          remainingSeconds = workDuration;
        }
        if (autoStart) {
          startTimer();
        } else {
          setState(() {
            isRunning = false;
          });
        }
      }
    });
  }

  Future<void> savePomodoroData() async {
    await pomodoroDoc.set({
      'completedRounds': completedRounds,
      'autoStart': autoStart,
      'isMuted': isMuted,
      'workDuration': workDuration,
      'shortBreak': shortBreak,
      'longBreak': longBreak,
      'timestamp': FieldValue.serverTimestamp(), // Optional
    });
  }

  Future<void> loadPomodoroData() async {
    final doc = await pomodoroDoc.get();
    if (doc.exists) {
      final data = doc.data()! as Map<String, dynamic>;
      setState(() {
        completedRounds = data['completedRounds'] ?? 0;
        autoStart = data['autoStart'] ?? false;
        isMuted = data['isMuted'] ?? false;
        workDuration = data['workDuration'] ?? 1500;
        shortBreak = data['shortBreak'] ?? 300;
        longBreak = data['longBreak'] ?? 900;
        remainingSeconds = workDuration;
      });
    }
  }

  void stopTimer() {
    timer?.cancel();
    setState(() => isRunning = false);
  }

  void resetTimer() {
    stopTimer();
    setState(() {
      isRunning = false;
      remainingSeconds = isBreak
          ? (completedRounds % 4 == 0 ? longBreak : shortBreak)
          : workDuration;
    });
  }

  void resetToDefaultDurations() {
    setState(() {
      workDuration = 1500;
      shortBreak = 300;
      longBreak = 900;
      remainingSeconds = workDuration;
      savePomodoroData();
    });
  }

  // void _confirmLogout(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext dialogContext) {
  //       return AlertDialog(
  //         title: const Text("Logout"),
  //         content: const Text("Are you sure you want to log out?"),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.of(dialogContext).pop(), // Cancel
  //             child: const Text("Cancel"),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(dialogContext).pop(); // Close dialog
  //               _logoutUser(context); // Proceed to logout
  //             },
  //             child: const Text("Logout"),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // void _logoutUser(BuildContext context) async {
  //   // Example: Firebase logout (uncomment if using)
  //   await FirebaseAuth.instance.signOut();

  //   // Navigate to login and clear stack
  //   Navigator.pushNamedAndRemoveUntil(
  //     context,
  //     '/signin', // Change this to your login route
  //     (route) => false, // Remove all routes
  //   );
  // }

  void playSound() async {
    await player.play(AssetSource('assets/sounds/alert.wav'));
  }

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    timer?.cancel();
    player.dispose();
    _quoteController.dispose();
    super.dispose();
  }

  Widget _buildTimePicker(
    String label,
    int valueInSeconds,
    Function(int) onChanged,
  ) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 14)),
        DropdownButton<int>(
          value: valueInSeconds ~/ 60,
          items: List.generate(60, (index) => (index + 1)).map((min) {
            return DropdownMenuItem(value: min, child: Text('$min min'));
          }).toList(),
          onChanged: (val) {
            if (val != null) onChanged(val * 60);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress =
        1 -
        (remainingSeconds /
            (isBreak
                ? (completedRounds % 4 == 0 ? longBreak : shortBreak)
                : workDuration));

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFF1EB), Color(0xFFFFD6A5), Color(0xFFFFA69E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            "Pomodoro Timer",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color.fromARGB(255, 224, 93, 54),
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(isMuted ? Icons.volume_off : Icons.volume_up),
              onPressed: () => setState(() => isMuted = !isMuted),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isBreak ? '🌴 Break Time' : '🎯 Focus Time',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              // Text(
              //   formatTime(remainingSeconds),
              //   style: const TextStyle(fontSize: 60),
              // ),
              // const SizedBox(height: 20),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 200,
                    width: 200,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.deepOrange,
                      ),
                    ),
                  ),
                  Text(
                    formatTime(remainingSeconds),
                    style: GoogleFonts.robotoMono(
                      fontSize: 50,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // ElevatedButton.icon(
              //   onPressed: () async {
              //     final picked = await showTimePicker(
              //       context: context,
              //       initialTime: TimeOfDay(
              //         hour: workDuration ~/ 3600,
              //         minute: (workDuration % 3600) ~/ 60,
              //       ),
              //     );
              //     if (picked != null) {
              //       setState(() {
              //         workDuration = picked.hour * 3600 + picked.minute * 60;
              //         if (!isBreak) remainingSeconds = workDuration;
              //       });
              //     }
              //   },
              //   icon: const Icon(Icons.access_time),
              //   label: const Text("Set Work Duration"),
              // ),
              const SizedBox(height: 20),
              const Text(
                "Set Timer Durations",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      _showTimerPicker("Work", workDuration, (value) {
                        setState(() {
                          workDuration = value;
                          remainingSeconds = workDuration;
                          savePomodoroData();
                          if (!isBreak) remainingSeconds = value;
                        });
                      });
                    },
                    child: const Text("Work"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      _showTimerPicker("Short Break", shortBreak, (value) {
                        setState(() {
                          shortBreak = value;
                          savePomodoroData();
                          if (isBreak && (completedRounds % 4 != 0)) {
                            remainingSeconds = value;
                          }
                        });
                      });
                    },
                    child: const Text("Short Break"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      _showTimerPicker("Long Break", longBreak, (value) {
                        setState(() {
                          longBreak = value;
                          savePomodoroData();
                          if (isBreak && (completedRounds % 4 == 0)) {
                            remainingSeconds = value;
                          }
                        });
                      });
                    },
                    child: const Text("Long Break"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: isRunning
                        ? stopTimer
                        : () {
                            setState(() => isRunning = true);
                            startTimer();
                          },
                    icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
                    label: Text(isRunning ? 'Pause' : 'Start'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton.icon(
                    onPressed: resetTimer,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                '✅ Pomodoro Rounds Completed: $completedRounds',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              FadeTransition(
                opacity: _quoteController,
                child: Text(
                  '"Discipline is the bridge between goals and accomplishment."',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: Colors.brown.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Switch(
                    value: autoStart,
                    onChanged: (value) => setState(() => autoStart = value),
                    activeThumbColor: Colors.green,
                  ),
                  Text(
                    'Auto-Start Next Round',
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
              const Divider(),

              const SizedBox(height: 20),
              if (!isRunning && completedRounds > 0)
                Lottie.asset('assets/lottie/celebrate.json', height: 120),
            ], // 🎉 Add celebratory animation
          ),
        ),
        // bottomNavigationBar: _buildBottomNav(),
        // bottomNavigationBar: Container(
        //   decoration: BoxDecoration(
        //     color: Colors.black.withOpacity(0.5),
        //     borderRadius: const BorderRadius.only(
        //       topLeft: Radius.circular(30),
        //       topRight: Radius.circular(30),
        //     ),
        //     boxShadow: [
        //       BoxShadow(
        //         color: Colors.black.withOpacity(0.2),
        //         blurRadius: 20,
        //         offset: const Offset(0, -4),
        //       ),
        //     ],
        //   ),
        //   child: ClipRRect(
        //     borderRadius: const BorderRadius.only(
        //       topLeft: Radius.circular(30),
        //       topRight: Radius.circular(30),
        //     ),
        //     child: BackdropFilter(
        //       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        //       child: BottomNavigationBar(
        //         currentIndex: _selectedIndex,
        //         onTap: _onNavItemTapped,
        //         backgroundColor: Colors.transparent,
        //         elevation: 0,
        //         type: BottomNavigationBarType.fixed,
        //         selectedItemColor: Colors.green,
        //         unselectedItemColor: const Color(0xB388B4FF),
        //         selectedLabelStyle: const TextStyle(
        //           fontWeight: FontWeight.bold,
        //         ),
        //         unselectedLabelStyle: const TextStyle(
        //           fontWeight: FontWeight.w400,
        //         ),
        //         items: const [
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.home),
        //             label: 'Home',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.check_circle_outline),
        //             label: 'To-Do',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.timer),
        //             label: 'Pomodoro',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.bar_chart),
        //             label: 'Stats',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.tips_and_updates),
        //             label: 'AITips',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.logout),
        //             label: 'Logout',
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
        // ),
      ),
    );
  }

  //   Widget _buildBottomNav() {
  //     final isDark = Theme.of(context).brightness == Brightness.dark;

  //    final List<Color> selectedColors = [
  //       Colors.deepOrange,
  //       Colors.cyan,
  //       Colors.green,
  //       Colors.purple,
  //       Colors.orange,
  //       Colors.redAccent,
  //     ];

  //     final icons = [
  //       Icons.home,
  //       Icons.check_circle_outline,
  //       Icons.timer,
  //       Icons.bar_chart,
  //       Icons.tips_and_updates,
  //       Icons.logout,
  //     ];

  //     final labels = [
  //       'Home',
  //       'To-Do',
  //       'Pomodoro',
  //       'Stats',
  //       'AI Tips',
  //       'Logout'
  //     ];

  //     return Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
  //       child: Container(
  //        decoration: BoxDecoration(
  //         gradient: LinearGradient(
  //           colors: isDark
  //               ? [Colors.black87, Colors.black54]
  //               : [Colors.grey.shade100, Colors.white],
  //           begin: Alignment.topLeft,
  //           end: Alignment.bottomRight,
  //         ),
  //         borderRadius: BorderRadius.circular(35),
  //         boxShadow: [
  //           BoxShadow(
  //             color: isDark
  //                 ? Colors.black.withOpacity(0.3)
  //                 : Colors.grey.withOpacity(0.15),
  //             blurRadius: 12,
  //             offset: const Offset(0, 6),
  //           ),
  //         ],
  //       ),
  //       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceAround,
  //         children: List.generate(icons.length, (index) {
  //           final isSelected = _selectedIndex == index;
  //           return GestureDetector(
  //             onTap: () {
  //               if (index == 5) {
  //                 _confirmLogout(context); // Show dialog before logging out
  //               } else {
  //                _onNavItemTapped(index);
  //               }
  //             },
  //             child: AnimatedContainer(
  //                     duration: const Duration(milliseconds: 300),
  //                     padding: const EdgeInsets.symmetric(
  //                       horizontal: 12,
  //                       vertical: 6,
  //                     ),
  //                     decoration: isSelected
  //                         ? BoxDecoration(
  //                             color: selectedColors[index].withOpacity(0.15),
  //                             borderRadius: BorderRadius.circular(16),
  //                             boxShadow: [
  //                               BoxShadow(
  //                                 color: selectedColors[index].withOpacity(0.3),
  //                                 blurRadius: 8,
  //                                 offset: const Offset(0, 3),
  //                               ),
  //                             ],
  //                           )
  //                         : null,
  //                     child: AnimatedSwitcher(
  //                       duration: const Duration(milliseconds: 400),
  //                       switchInCurve: Curves.easeOut,
  //                       switchOutCurve: Curves.easeIn,
  //                       transitionBuilder: (child, animation) {
  //                         return SlideTransition(
  //                           position: Tween<Offset>(
  //                             begin: const Offset(0.0, 0.3),
  //                             end: Offset.zero,
  //                           ).animate(animation),
  //                           child: ScaleTransition(
  //                             scale: animation,
  //                             child: child,
  //                           ),
  //                         );
  //                       },
  //                       child: Column(
  //                         key: ValueKey<bool>(isSelected),
  //                         mainAxisSize: MainAxisSize.min,
  //                         children: [
  //                           Icon(
  //                             icons[index],
  //                             color: isSelected
  //                                 ? selectedColors[index]
  //                                 : const Color(0xFF222222),
  //                             size: isSelected ? 28 : 24,
  //                           ),
  //                           if (isSelected)
  //                             Padding(
  //                               padding: const EdgeInsets.only(top: 4),
  //                               child: Text(
  //                                 labels[index],
  //                                 style: TextStyle(
  //                                   fontSize: 12,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: selectedColors[index],
  //                                ),
  //                         ),
  //                       ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           );
  //         }),
  //       ),
  //     ),
  //   );
  // }
}

Widget _buildTimePicker(
  String label,
  int valueInSeconds,
  Function(int) onChanged,
) {
  return Column(
    children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 14)),
      DropdownButton<int>(
        value: valueInSeconds ~/ 60,
        items: List.generate(60, (index) => (index + 1)).map((min) {
          return DropdownMenuItem(value: min, child: Text('$min min'));
        }).toList(),
        onChanged: (val) {
          if (val != null) onChanged(val * 60);
        },
      ),
    ],
  );
}

//..........StatsPage...........
enum StatsRange { today, week, month }

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> with TickerProviderStateMixin {
  int workDuration = 25 * 60;
int shortBreak = 5 * 60;
int longBreak = 15 * 60;
int remainingSeconds = 25 * 60;
bool isBreak = false;
bool isMuted = false;
bool autoStart = false;
int completedRounds = 0;
  int completedTasks = 0;
  int pomodoroSessions = 0;
  int streakDays = 0;
  int streakCount = 0;
  int taskStreak = 0;
  DateTime? lastStreakDate;
  late SharedPreferences prefs;

  bool isLoading = true;
  bool showBarChart = false;
  String selectedFilter = 'This Week';

  late AnimationController _streakController;

  // int _selectedIndex = 3;

  // void _onNavItemTapped(int index) {
  //   if (index == _selectedIndex) return;
  //   setState(() => _selectedIndex = index);

  //   switch (index) {
  //     case 0:
  //       Navigator.pushReplacementNamed(context, '/Home');
  //       break;
  //     case 1:
  //       Navigator.pushReplacementNamed(context, '/To-Do');
  //       break;
  //     case 2:
  //       Navigator.pushReplacementNamed(context, '/Pomodoro');
  //       break;
  //     case 3:
  //       Navigator.pushReplacementNamed(context, '/Stats');
  //       break;
  //     case 4:
  //       Navigator.pushReplacementNamed(context, '/AiTips');
  //       break;
  //     case 5:
  //       _confirmLogout(context);
  //       break;
  //   }
  // }

  StatsRange get selectedRange {
    switch (selectedFilter) {
      case 'Today':
        return StatsRange.today;
      case 'This Week':
        return StatsRange.week;
      case 'This Month':
        return StatsRange.month;
      default:
        return StatsRange.today;
    }
  }

  List<FlSpot> chartData = [];
  // List<Map<String, dynamic>> weeklyRounds = [];
  List<int> weeklyRounds = List.filled(7, 0);
  Map<String, int> chartPomodoros = {};
  Map<String, int> weeklyPomodoros = {};
  Map<String, int> weeklyTasks = {};

  final List<String> timeFilters = ['Today', 'This Week', 'This Month'];

  final List<String> motivationalQuotes = [
    "Keep pushing forward! ▶️💪",
    "Small steps every day! 🚶‍♂️📈",
    "Discipline creates freedom! 🧠🔓",
    "You're doing great—don’t stop now! 👍🔥",
    "Focus and finish strong! 🎯🏁",
    "Consistency is the key! 🔑📆",
    "Believe in yourself! 🌟🙌",
    "Dream big. Start small. Act now! ✨🚀",
    "One day or day one—your choice! ⏳🗓️",
    "Progress over perfection! 📊✅",
    "Doubt kills more dreams than failure ever will. ❌💭",
    "Turn your can't into a can! 🛠️🙌",
    "Success starts with self-belief! 🪞🏆",
    "You got this! 💥👏",
    "Stay focused. Stay humble. 💡🙏",
    "Great things take time! ⌛🌱",
    "Every step counts! 🐾📍",
    "Make today count! ⏰✅",
    "Push yourself, no one else will! 💯🚴",
    "Start where you are. Use what you have. Do what you can. 🧭🛠️",
  ];

  @override
  void initState() {
    super.initState();
    // _streakController = AnimationController(
    //   vsync: this,
    //   duration: const Duration(seconds: 1),
    // );
    _initAll();
  }

  void _initAll() async {
    print("Fetching stats...");
    await _getCompletedTasks(); // tasks
    await _getPomodoroSessions(); // today's pomodoro
    await _loadStreakData(); // streak
    await _loadWeeklyRounds(); 
    await loadStreakData();// weekly rounds

    if (!mounted) return;

    // These might override existing values (be careful)
    // await _fetchStats(); // aggregated stats (optional)
    // await fetchWeeklyStats(); // chart data
    await loadChartData();

    print("Completed Tasks: $completedTasks");
    print("Pomodoro Sessions: $pomodoroSessions");
    print("Streak: $streakCount");
    print("Weekly Rounds: $weeklyRounds");

    _streakController.forward(from: 0.0);
  }

  // void _confirmLogout(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext dialogContext) {
  //       return AlertDialog(
  //         title: const Text("Logout"),
  //         content: const Text("Are you sure you want to log out?"),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.of(dialogContext).pop(), // Cancel
  //             child: const Text("Cancel"),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(dialogContext).pop(); // Close dialog
  //               _logoutUser(context); // Proceed to logout
  //             },
  //             child: const Text("Logout"),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // void _logoutUser(BuildContext context) async {
  //   // Example: Firebase logout (uncomment if using)
  //   await FirebaseAuth.instance.signOut();

  //   // Navigate to login and clear stack
  //   Navigator.pushNamedAndRemoveUntil(
  //     context,
  //     '/signin', // Change this to your login route
  //     (route) => false, // Remove all routes
  //   );
  // }

  Future<void> _getCompletedTasks() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('smart_tasks')
        .where('done', isEqualTo: true)
        .get();

    setState(() {
      completedTasks = snapshot.docs.length;
    });
  }

  @override
  void dispose() {
    // saveStatsToFirebase();
    // _streakController.dispose();
    super.dispose();
  }

  // Future<void> _fetchStats() async {
  //   setState(() {
  //     isLoading = true;
  //   });

  //   final connectivity = await Connectivity().checkConnectivity();
  //   if (connectivity == ConnectivityResult.none) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(const SnackBar(content: Text("No internet connection")));
  //     setState(() => isLoading = false);
  //     return;
  //   }

  //   try {
  //     final now = DateTime.now();
  //     DateTime startDate;
  //     DateTime endDate = now;

  //     if (selectedRange == StatsRange.today) {
  //       startDate = DateTime(now.year, now.month, now.day);
  //     } else if (selectedRange == StatsRange.week) {
  //       startDate = now.subtract(Duration(days: now.weekday - 1));
  //     } else {
  //       startDate = DateTime(now.year, now.month, 1);
  //     }

  //     final uid = FirebaseAuth.instance.currentUser!.uid;

  //     final querySnapshot = await FirebaseFirestore.instance
  //         .collection('users')
  //         .doc(uid)
  //         .collection('stats')
  //         .get();

  //     int tasks = 0;
  //     int pomodoros = 0;
  //     int streak = 0;

  //     Map<int, int> dailyData = {};

  //     for (final doc in querySnapshot.docs) {
  //       final data = doc.data();
  //       final dateStr = data['date'];
  //       final date = DateTime.tryParse(dateStr ?? '');
  //       if (date == null) continue;

  //       if (date.isAfter(startDate.subtract(const Duration(days: 1))) &&
  //           date.isBefore(endDate.add(const Duration(days: 1)))) {
  //         tasks += int.tryParse(data['completedTasks'].toString()) ?? 0;
  //         pomodoros += int.tryParse(data['pomodoroSessions'].toString()) ?? 0;
  //         streak += int.tryParse(data['streakDays'].toString()) ?? 0;

  //         int dayIndex = date.difference(startDate).inDays;
  //         dailyData[dayIndex] =
  //             (dailyData[dayIndex] ?? 0) +
  //             ((data['pomodoroSessions'] ?? 0) as num).toInt();
  //       }
  //     }

  //     setState(() {
  //       completedTasks = tasks;
  //       // pomodoroSessions = pomodoros;
  //       // streakDays = streak;
  //       streakDays = streak > 0 ? streak : streakDays;
  //       chartData = dailyData.entries
  //           .map(
  //             (entry) => FlSpot(entry.key.toDouble(), entry.value.toDouble()),
  //           )
  //           .toList();
  //     });
  //   } catch (e) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("Error fetching stats: $e")));
  //   } finally {
  //     setState(() => isLoading = false);
  //   }
  // }

  // Future<void> fetchWeeklyStats() async {
  //   final uid = FirebaseAuth.instance.currentUser?.uid;
  //   if (uid == null) return;

  //   final now = DateTime.now();
  //   final sevenDaysAgo = now.subtract(const Duration(days: 6));

  //   final statsQuery = await FirebaseFirestore.instance
  //       .collection('users')
  //       .doc(uid)
  //       .collection('stats')
  //       .where(
  //         'date',
  //         isGreaterThanOrEqualTo: DateFormat('yyyy-MM-dd').format(sevenDaysAgo),
  //       )
  //       .get();

  //   final Map<String, int> pomodoros = {};
  //   final Map<String, int> tasks = {};

  //   for (var doc in statsQuery.docs) {
  //     final date = doc['date'];
  //     pomodoros[date] = doc['pomodoroSessions'] ?? 0;
  //     tasks[date] = doc['completedTasks'] ?? 0;
  //   }

  //   setState(() {
  //     weeklyPomodoros = pomodoros;
  //     weeklyTasks = tasks;
  //   });
  // }

  Future<void> saveStatsToFirebase() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final today = DateTime.now();
    final docId = DateFormat('yyyy-MM-dd').format(today);

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('stats')
        .doc(docId);

    await docRef.set({
      'date': docId,
      'completedTasks': completedTasks,
      'pomodoroSessions': pomodoroSessions,
      'streakDays': streakDays,
    }, SetOptions(merge: true));
  }

  Future<void> loadChartData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final now = DateTime.now();
    DateTime startDate;

    if (selectedRange == StatsRange.today) {
      startDate = DateTime(now.year, now.month, now.day);
    } else if (selectedRange == StatsRange.week) {
      startDate = now.subtract(Duration(days: now.weekday - 1));
    } else {
      startDate = DateTime(now.year, now.month, 1);
    }

    final query = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('stats')
        .where(
          'date',
          isGreaterThanOrEqualTo: DateFormat('yyyy-MM-dd').format(startDate),
        )
        .get();

    Map<String, int> temp = {};
    for (var doc in query.docs) {
      final data = doc.data();
      final date = data['date'];
      final sessions = data['pomodoroSessions'] ?? 0;
      temp[date] = sessions;
    }

    List<int> points = [];

    if (selectedRange == StatsRange.week) {
      final start = now.subtract(Duration(days: now.weekday - 1));
      for (int i = 0; i < 7; i++) {
        final d = start.add(Duration(days: i));
        final key = DateFormat('yyyy-MM-dd').format(d);
        points.add(temp[key] ?? 0);
      }
    } else if (selectedRange == StatsRange.month) {
      final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
      for (int i = 1; i <= daysInMonth; i++) {
        final d = DateTime(now.year, now.month, i);
        final key = DateFormat('yyyy-MM-dd').format(d);
        points.add(temp[key] ?? 0);
      }
    } else {
      final key = DateFormat('yyyy-MM-dd').format(now);
      points = [temp[key] ?? 0];
    }

    setState(() {
      weeklyRounds = points;
      chartPomodoros = temp;
    });
  }

Future<void> _loadWeeklyRounds() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final today = DateTime.now();
  final startOfWeek = DateTime(today.year, today.month, today.day)
      .subtract(Duration(days: today.weekday - 1)); // Monday start

  weeklyRounds = List.filled(7, 0);

  final logsSnapshot = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('smart_tasks')
      .where('done', isEqualTo: true)
      .get();

  print('📄 Found ${logsSnapshot.docs.length} documents');

  for (var doc in logsSnapshot.docs) {
    final timestamp = doc['dateTime']; // update field name if needed
    if (timestamp == null) continue;

    final date = (timestamp as Timestamp).toDate();
    final dateOnly = DateTime(date.year, date.month, date.day);
    final diff = dateOnly.difference(startOfWeek).inDays;

    if (diff >= 0 && diff < 7) {
      weeklyRounds[diff] += 1;
    }
  }

  print('✅ Weekly Rounds: $weeklyRounds');

  setState(() {});
}

  Future<void> _getPomodoroSessions() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final uid = user.uid;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('pomodoro')
        .doc('today')
        .get();

    if (userDoc.exists) {
      final data = userDoc.data()!;
      final sessions = data['totalSessions'] ?? 0;
      print("✅ totalSessions = $sessions");

     setState(() {
        completedRounds = data['completedRounds'] ?? 0;
        autoStart = data['autoStart'] ?? false;
        isMuted = data['isMuted'] ?? false;
        workDuration = data['workDuration'] ?? 1500;
        shortBreak = data['shortBreak'] ?? 300;
        longBreak = data['longBreak'] ?? 900;
        remainingSeconds = workDuration;
      });
    } else {
      print("❌ Pomodoro document not found.");
      setState(() {
        pomodoroSessions = 0;
      });
    }
  }

 Future<void> loadStreakData() async {
    prefs = await SharedPreferences.getInstance();

    setState(() {
      taskStreak = prefs.getInt('taskStreak') ?? 0;

      String? dateStr = prefs.getString('lastStreakDate');
      lastStreakDate = DateTime.tryParse(dateStr!);
        });

    // Check for missed day and reset streak if needed
    if (lastStreakDate != null) {
      DateTime today = DateTime.now();
      DateTime last = DateTime(
        lastStreakDate!.year,
        lastStreakDate!.month,
        lastStreakDate!.day,
      );
      DateTime yesterday = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: 1));

      if (last.isBefore(yesterday)) {
        resetStreak(); // missed a day
      }
    }
  }

   void resetStreak() async {
    setState(() {
      taskStreak = 0;
      lastStreakDate = null;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('taskStreak', 0);
    await prefs.remove('lastStreakDate');
  }

  Future<void> _loadStreakData() async {
   final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final uid = user.uid;

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('streaks')
          .orderBy('date', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        final lastDate = (data['date'] as Timestamp?)?.toDate();
        final today = DateTime.now();
        final isSameDay =
            lastDate != null &&
            lastDate.year == today.year &&
            lastDate.month == today.month &&
            lastDate.day == today.day;

        setState(() {
          taskStreak = data['value'] ?? 0;
        });

        print('Streak loaded: $taskStreak');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quote = (motivationalQuotes..shuffle()).first;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFF1EB), Color(0xFFFFD6A5), Color(0xFFFFA69E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            "Your Progress",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color.fromARGB(255, 224, 93, 54),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatCard(
                'Completed Tasks',
                completedTasks,
                Icons.check_circle,
                Colors.teal,
                motivationalQuotes[0],
              ),
              const SizedBox(height: 12),
              _buildStatCard(
                'Pomodoro Sessions',
                completedRounds,
                Icons.timer,
                Colors.orange,
                motivationalQuotes[1],
              ),
              const SizedBox(height: 12),
              _buildStatCard(
                'Streak Days',
                taskStreak,
                Icons.local_fire_department,
                Colors.redAccent,
                motivationalQuotes[2],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DropdownButton<String>(
                    value: selectedFilter,
                    items: timeFilters
                        .map(
                          (e) => DropdownMenuItem<String>(
                            value: e,
                            child: Text(
                              e,
                              style: GoogleFonts.poppins(fontSize: 14),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedFilter = val!;
                      });
                      _initAll();
                    },
                  ),
                  Row(
                    children: [
                      Text(
                        'Bar Chart',
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                      Switch(
                        value: showBarChart,
                        onChanged: (val) {
                          setState(() {
                            showBarChart = val;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.25,
                child: showBarChart
                    ? _buildBarChart(weeklyRounds)
                    : _buildLineChart(weeklyRounds),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  '"$quote"',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: Colors.deepOrange,
                  ),
                ),
              ),
            ],
          ),
        ),
        // bottomNavigationBar: _buildBottomNav(),
        // bottomNavigationBar: Container(
        //   decoration: BoxDecoration(
        //     color: Colors.black.withOpacity(0.5),
        //     borderRadius: const BorderRadius.only(
        //       topLeft: Radius.circular(30),
        //       topRight: Radius.circular(30),
        //     ),
        //     boxShadow: [
        //       BoxShadow(
        //         color: Colors.black.withOpacity(0.2),
        //         blurRadius: 20,
        //         offset: const Offset(0, -4),
        //       ),
        //     ],
        //   ),
        //   child: ClipRRect(
        //     borderRadius: const BorderRadius.only(
        //       topLeft: Radius.circular(30),
        //       topRight: Radius.circular(30),
        //     ),
        //     child: BackdropFilter(
        //       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        //       child: BottomNavigationBar(
        //         currentIndex: _selectedIndex,
        //         onTap: _onNavItemTapped,
        //         backgroundColor: Colors.transparent,
        //         elevation: 0,
        //         type: BottomNavigationBarType.fixed,
        //         selectedItemColor: Colors.purple,
        //         unselectedItemColor: const Color(0xB388B4FF),
        //         selectedLabelStyle: const TextStyle(
        //           fontWeight: FontWeight.bold,
        //         ),
        //         unselectedLabelStyle: const TextStyle(
        //           fontWeight: FontWeight.w400,
        //         ),
        //         items: const [
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.home),
        //             label: 'Home',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.check_circle_outline),
        //             label: 'To-Do',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.timer),
        //             label: 'Pomodoro',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.bar_chart),
        //             label: 'Stats',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.tips_and_updates),
        //             label: 'AITips',
        //           ),
        //           BottomNavigationBarItem(
        //             icon: Icon(Icons.logout),
        //             label: 'Logout',
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
        // ),
      ),
    );
  }

  //   Widget _buildBottomNav() {
  //     final isDark = Theme.of(context).brightness == Brightness.dark;

  //    final List<Color> selectedColors = [
  //       Colors.deepOrange,
  //       Colors.cyan,
  //       Colors.green,
  //       Colors.purple,
  //       Colors.orange,
  //       Colors.redAccent,
  //     ];

  //     final icons = [
  //       Icons.home,
  //       Icons.check_circle_outline,
  //       Icons.timer,
  //       Icons.bar_chart,
  //       Icons.tips_and_updates,
  //       Icons.logout,
  //     ];

  //     final labels = [
  //       'Home',
  //       'To-Do',
  //       'Pomodoro',
  //       'Stats',
  //       'AI Tips',
  //       'Logout'
  //     ];

  //   return Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
  //     child: Container(
  //        decoration: BoxDecoration(
  //         gradient: LinearGradient(
  //           colors: isDark
  //               ? [Colors.black87, Colors.black54]
  //               : [Colors.grey.shade100, Colors.white],
  //           begin: Alignment.topLeft,
  //           end: Alignment.bottomRight,
  //         ),
  //         borderRadius: BorderRadius.circular(35),
  //         boxShadow: [
  //           BoxShadow(
  //             color: isDark
  //                 ? Colors.black.withOpacity(0.3)
  //                 : Colors.grey.withOpacity(0.15),
  //             blurRadius: 12,
  //             offset: const Offset(0, 6),
  //           ),
  //         ],
  //       ),
  //       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceAround,
  //         children: List.generate(icons.length, (index) {
  //           final isSelected = _selectedIndex == index;
  //           return GestureDetector(
  //             onTap: () {
  //               if (index == 5) {
  //                 _confirmLogout(context); // Show dialog before logging out
  //               } else {
  //                _onNavItemTapped(index);
  //               }
  //             },
  //             child: AnimatedContainer(
  //                     duration: const Duration(milliseconds: 300),
  //                     padding: const EdgeInsets.symmetric(
  //                       horizontal: 12,
  //                       vertical: 6,
  //                     ),
  //                     decoration: isSelected
  //                         ? BoxDecoration(
  //                             color: selectedColors[index].withOpacity(0.15),
  //                             borderRadius: BorderRadius.circular(16),
  //                             boxShadow: [
  //                               BoxShadow(
  //                                 color: selectedColors[index].withOpacity(0.3),
  //                                 blurRadius: 8,
  //                                 offset: const Offset(0, 3),
  //                               ),
  //                             ],
  //                           )
  //                         : null,
  //                     child: AnimatedSwitcher(
  //                       duration: const Duration(milliseconds: 400),
  //                       switchInCurve: Curves.easeOut,
  //                       switchOutCurve: Curves.easeIn,
  //                       transitionBuilder: (child, animation) {
  //                         return SlideTransition(
  //                           position: Tween<Offset>(
  //                             begin: const Offset(0.0, 0.3),
  //                             end: Offset.zero,
  //                           ).animate(animation),
  //                           child: ScaleTransition(
  //                             scale: animation,
  //                             child: child,
  //                           ),
  //                         );
  //                       },
  //                       child: Column(
  //                         key: ValueKey<bool>(isSelected),
  //                         mainAxisSize: MainAxisSize.min,
  //                         children: [
  //                           Icon(
  //                             icons[index],
  //                             color: isSelected
  //                                 ? selectedColors[index]
  //                                 : const Color(0xFF222222),
  //                             size: isSelected ? 28 : 24,
  //                           ),
  //                           if (isSelected)
  //                             Padding(
  //                               padding: const EdgeInsets.only(top: 4),
  //                               child: Text(
  //                                 labels[index],
  //                                 style: TextStyle(
  //                                   fontSize: 12,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: selectedColors[index],
  //                                ),
  //                         ),
  //                       ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           );
  //         }),
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildAnimatedStreak() {
  //   return AnimatedBuilder(
  //     animation: _streakController,
  //     builder: (context, child) {
  //       final $taskStreak = (streakDays * _streakController.value).toInt();
  //       return _buildStatCard(
  //         'Streak Days',
  //         $taskStreak,
  //         Icons.local_fire_department,
  //         Colors.redAccent,
  //         motivationalQuotes[2],
  //       );
  //     },
  //   );
  // }

  Widget _buildStatCard(
    String label,
    int value,
    IconData icon,
    Color color,
    String quote,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 28, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value.toString(),
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(List<int> data) {
    //    final weekDates = List.generate(7, (i) {
    //   final day = DateTime.now().subtract(Duration(days: 6 - i));
    //   return DateFormat('yyyy-MM-dd').format(day);
    // });

    final spots = data.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.toDouble());
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                );
              },
              interval: 1,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            // spots: const [
            //   FlSpot(0, 3),
            //   FlSpot(1, 4),
            //   FlSpot(2, 2),
            //   FlSpot(3, 5),
            //   FlSpot(4, 3),
            //   FlSpot(5, 6),
            //   FlSpot(6, 4),
            // ],
            isCurved: true,
            color: Colors.deepOrange,
            barWidth: 4,
            belowBarData: BarAreaData(
              show: true,
              color: Colors.deepOrange.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildBarChart() {
  Widget _buildBarChart(List<int> data) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barGroups: List.generate(7, (index) {
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: weeklyRounds[index].toDouble(),
                color: Colors.deepOrange,
              ),
            ],
          );
        }),

        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) {
                final index = value.toInt();
                return Text(
                  days[index % 7],
                  style: const TextStyle(fontSize: 12),
                );
              },
              interval: 1,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(show: true),
      ),
    );
  }
}

//.............AiTips.................

class AITipsPage extends StatefulWidget {
  const AITipsPage({super.key});

  @override
  State<AITipsPage> createState() => _AITipsPageState();
}

class _AITipsPageState extends State<AITipsPage> {
  String tip = "Loading tip...";
  IconData icon = Icons.tips_and_updates_outlined;
  bool isLoading = true;
  List<String> favoriteTips = [];
  bool _isCurrentFavorite = false;

  final List<IconData> icons = [
    Icons.lightbulb_outline,
    Icons.tips_and_updates_outlined,
    Icons.check_circle_outline,
    Icons.self_improvement_outlined,
    Icons.timer_outlined,
    Icons.task_alt,
    Icons.emoji_events_outlined,
  ];

  // int _selectedIndex = 4;

  // void _onNavItemTapped(int index) {
  //   if (index == _selectedIndex) return;
  //   setState(() => _selectedIndex = index);

  //   switch (index) {
  //     case 0:
  //       Navigator.pushReplacementNamed(context, '/Home');
  //       break;
  //     case 1:
  //       Navigator.pushReplacementNamed(context, '/To-Do');
  //       break;
  //     case 2:
  //       Navigator.pushReplacementNamed(context, '/Pomodoro');
  //       break;
  //     case 3:
  //       Navigator.pushReplacementNamed(context, '/Stats');
  //       break;
  //     case 4:
  //       Navigator.pushReplacementNamed(context, '/AiTips');
  //       break;
  //     case 5:
  //       _confirmLogout(context);
  //       break;
  //   }
  // }

  @override
  void initState() {
    super.initState();
    _fetchTipFromFirestore();
    _fetchTip();
    _initialize();
  }

  Future<void> _initialize() async {
    setState(() => isLoading = true);
    _fetchTipFromAPI();
    await _loadFavoritesFromFirestore();
    await _fetchTipBasedOnMood();
    _isCurrentFavorite = favoriteTips.contains(tip);
    setState(() => isLoading = false);
  }

  // void _confirmLogout(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext dialogContext) {
  //       return AlertDialog(
  //         title: const Text("Logout"),
  //         content: const Text("Are you sure you want to log out?"),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.of(dialogContext).pop(), // Cancel
  //             child: const Text("Cancel"),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(dialogContext).pop(); // Close dialog
  //               _logoutUser(context); // Proceed to logout
  //             },
  //             child: const Text("Logout"),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // void _logoutUser(BuildContext context) async {
  //   // Example: Firebase logout (uncomment if using)
  //   await FirebaseAuth.instance.signOut();

  //   // Navigate to login and clear stack
  //   Navigator.pushNamedAndRemoveUntil(
  //     context,
  //     '/signin', // Change this to your login route
  //     (route) => false, // Remove all routes
  //   );
  // }

  Future<void> _fetchTipFromFirestore() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => isLoading = true);

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final mood = userDoc['mood'] ?? 'neutral';

      final tipsSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('ai_tips')
          .where('mood', isEqualTo: mood)
          .get();

      if (tipsSnapshot.docs.isNotEmpty) {
        final random = Random();
        final doc = tipsSnapshot.docs[random.nextInt(tipsSnapshot.docs.length)];
        setState(() {
          tip = doc['content'];
          icon = _getIconFromString(doc['icon']);
        });
      } else {
        _useFallbackTip();
      }
    } catch (e) {
      _useFallbackTip();
    }

    setState(() => isLoading = false);
  }

  Future<void> _loadFavoritesFromFirestore() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorite_tips')
        .get();

    favoriteTips = snapshot.docs.map((doc) => doc['tip'] as String).toList();
  }

  Future<void> _fetchTipBasedOnMood() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final moodSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('moods')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      String mood = 'neutral';
      String energy = 'medium';

      if (moodSnap.docs.isNotEmpty) {
        mood = moodSnap.docs.first['mood'] ?? 'neutral';
        energy = moodSnap.docs.first['energy'] ?? 'medium';
      }

      final tipsSnap = await FirebaseFirestore.instance
          .collection('ai_tips')
          .where('mood', isEqualTo: mood)
          .get();

      if (tipsSnap.docs.isNotEmpty) {
        final random = Random();
        final selected = tipsSnap.docs[random.nextInt(tipsSnap.docs.length)];
        tip = selected['tip'];
        icon = _getIconFromString(selected['icon']);
      } else {
        await _fetchTipFromAPI();
        icon = icons[Random().nextInt(icons.length)];
      }
    } catch (e) {
      _useFallbackTip();
    }
  }

  // Future<String> getTipFromAI(String mood, String energy) async {
  //   final response = await http.post(
  //     Uri.parse('https://api.openrouter.ai/v1/chat/completions'),
  //     headers: {
  //       'Content-Type': 'application/json',
  //       'Authorization': 'Bearer YOUR_API_KEY',
  //       'HTTP-Referer': 'https://yourapp.com',
  //       'X-Title': 'MoodTipAI',
  //     },
  //     body: jsonEncode({
  //       "model": "mistralai/mistral-7b-instruct",
  //       "messages": [
  //         {
  //           "role": "user",
  //           "content":
  //               "Suggest a short productivity or wellness tip for someone who is feeling $mood and has $energy energy."
  //         }
  //       ]
  //     }),
  //   );

  //   final data = jsonDecode(response.body);
  //   return data['choices'][0]['message']['content'];
  // }

  Future<void> _fetchTipFromAPI() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse('https://type.fit/api/quotes'));

      if (response.statusCode == 200) {
        final List<dynamic> quotes = jsonDecode(response.body);

        final int randomIndex = Random().nextInt(quotes.length);
        final Map<String, dynamic> selectedQuote = quotes[randomIndex];

        final String text = selectedQuote['text'] ?? "Stay motivated!";
        final String author = selectedQuote['author'] ?? "Unknown";

        setState(() {
          tip = "$text\n\n— $author";
          icon = icons[Random().nextInt(icons.length)];
        });
      } else {
        _useFallbackTip();
      }
    } catch (e) {
      _useFallbackTip();
    } finally {
      setState(() => isLoading = false);
    }
  }

  IconData _getIconFromString(String iconName) {
    switch (iconName) {
      case 'lightbulb_outline':
        return Icons.lightbulb_outline;
      case 'tips_and_updates_outlined':
        return Icons.tips_and_updates_outlined;
      case 'check_circle_outline':
        return Icons.check_circle_outline;
      case 'self_improvement_outlined':
        return Icons.self_improvement_outlined;
      case 'timer_outlined':
        return Icons.timer_outlined;
      case 'task_alt':
        return Icons.task_alt;
      case 'emoji_events_outlined':
        return Icons.emoji_events_outlined;
      default:
        return Icons.tips_and_updates_outlined;
    }
  }

  IconData _iconForAuthor(String author) {
    switch (author.toLowerCase()) {
      case 'robin sharma':
        return Icons.emoji_events_outlined;
      case 'productivity pro':
      case 'focus monk':
        return Icons.timer_outlined;
      case 'goal guru':
        return Icons.task_alt;
      default:
        return Icons.tips_and_updates_outlined;
    }
  }

  void _useFallbackTip() {
    final fallbackTips = [
      "Break big tasks into smaller steps.\n\n— Productivity Pro",
      "Use the Pomodoro technique for deep focus.\n\n— Time Hacker",
      "Avoid multitasking — focus on one thing.\n\n— Focus Monk",
      "Start your day with 3 key goals.\n\n— Goal Guru",
      "Celebrate small wins.\n\n— Mindset Mentor",
      "Discipline is doing what needs to be done, even when you don't feel like it.\n\n— Unknown",
      "Small daily improvements are the key to staggering long-term results.\n\n— Robin Sharma",
      "Your only limit is your mind.\n\n— Self Belief",
    ];
    final randomIndex = Random().nextInt(fallbackTips.length);

    setState(() {
      tip = fallbackTips[randomIndex];
      icon = icons[Random().nextInt(icons.length)];
    });
  }

  Future<void> _toggleFavorite() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorite_tips');

    final isAlreadyFav = favoriteTips.contains(tip);

    if (isAlreadyFav) {
      favoriteTips.remove(tip);
      final snapshot = await ref.where('tip', isEqualTo: tip).get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } else {
      favoriteTips.add(tip);
      await ref.add({'tip': tip, 'created_at': FieldValue.serverTimestamp()});
    }

    setState(() {
      _isCurrentFavorite = !isAlreadyFav;
    });
  }

  Future<bool> _isFavorite() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;

    final query = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('ai_tips')
        .where('content', isEqualTo: tip)
        .where('isFavorite', isEqualTo: true)
        .get();

    return query.docs.isNotEmpty;
  }

  Future<void> _fetchTip() async {
    setState(() => isLoading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      // Fetch latest mood
      final moodSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('moods')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      String userMood = 'general';
      if (moodSnap.docs.isNotEmpty) {
        userMood = moodSnap.docs.first['mood'] ?? 'general';
      }

      // Fetch tips based on mood
      final tipsSnap = await FirebaseFirestore.instance
          .collection('ai_tips')
          .where('mood', isEqualTo: userMood)
          .get();

      if (tipsSnap.docs.isNotEmpty) {
        final random = Random();
        final selectedTip = tipsSnap.docs[random.nextInt(tipsSnap.docs.length)];
        setState(() {
          tip = selectedTip['tip'] ?? "Keep going.";
          icon = icons[random.nextInt(icons.length)];
        });
      } else {
        _useFallbackTip(); // If no tips for mood
      }
    } catch (e) {
      _useFallbackTip(); // On error
    }
    setState(() => isLoading = false);
  }

  //  void _goToFavoritesModal(BuildContext context) {
  //     showModalBottomSheet(
  //       context: context,
  //       isScrollControlled: true,
  //       backgroundColor: Colors.white,
  //       shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //       ),
  //       builder: (context) {
  //         return ListView.builder(
  //           itemCount: favoriteTips.length,
  //           itemBuilder: (context, index) {
  //             final favTip = favoriteTips[index];
  //             return ListTile(
  //               title: Text(favTip),
  //               trailing: IconButton(
  //                 icon: const Icon(Icons.delete),
  //                 onPressed: () => _removeFavorite(favTip),
  //               ),
  //             );
  //           },
  //         );
  //       },
  //     );
  //   }

  void _goToFavoritesModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.only(top: 12),
          child: (favoriteTips.isEmpty)
              ? const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(child: Text("No favorites yet!")),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: favoriteTips.length,
                  itemBuilder: (context, index) {
                    final favTip = favoriteTips[index];
                    return ListTile(
                      title: Text(favTip),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeFavorite(favTip),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _removeFavorite(String tipContent) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorite_tips');

    final query = await ref.where('tip', isEqualTo: tipContent).limit(1).get();

    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.delete();
      await _loadFavoritesFromFirestore();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('AI Tips'),
       backgroundColor: const Color.fromARGB(255, 224, 93, 54),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            tooltip: "View Favorites",
            onPressed: () => _goToFavoritesModal(context),
          ),
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                _isCurrentFavorite ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(_isFavorite()),
                color: Colors.redAccent,
              ),
            ),
            tooltip: _isCurrentFavorite
                ? "Remove from Favorites"
                : "Add to Favorites",
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF1EB), Color(0xFFFFD6A5), Color(0xFFFFA69E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : FadeIn(
                    duration: const Duration(milliseconds: 600),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Lottie.asset(
                            'assets/lottie/ai_tip.json',
                            height: 120,
                          ),
                          const SizedBox(height: 16),
                          Icon(icon, size: 60, color: Colors.deepOrange),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 500),
                              child: Text(
                                tip,
                                key: ValueKey(tip),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                          ElevatedButton.icon(
                            onPressed: _fetchTip,
                            icon: const Icon(Icons.refresh),
                            label: const Text("New Tip"),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              backgroundColor: Colors.deepOrange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
      // bottomNavigationBar: _buildBottomNav(),
  //     bottomNavigationBar: Container(
  //       decoration: BoxDecoration(
  //         color: Colors.black.withOpacity(0.5),
  //         borderRadius: const BorderRadius.only(
  //           topLeft: Radius.circular(30),
  //           topRight: Radius.circular(30),
  //         ),
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.black.withOpacity(0.2),
  //             blurRadius: 20,
  //             offset: const Offset(0, -4),
  //           ),
  //         ],
  //       ),
  //       child: ClipRRect(
  //         borderRadius: const BorderRadius.only(
  //           topLeft: Radius.circular(30),
  //           topRight: Radius.circular(30),
  //         ),
  //         child: BackdropFilter(
  //           filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
  //           child: BottomNavigationBar(
  //             currentIndex: _selectedIndex,
  //             onTap: _onNavItemTapped,
  //             backgroundColor: Colors.transparent,
  //             elevation: 0,
  //             type: BottomNavigationBarType.fixed,
  //             selectedItemColor: Colors.orange,
  //             unselectedItemColor: const Color(0xB388B4FF),
  //             selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
  //             unselectedLabelStyle: const TextStyle(
  //               fontWeight: FontWeight.w400,
  //             ),
  //             items: const [
  //               BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
  //               BottomNavigationBarItem(
  //                 icon: Icon(Icons.check_circle_outline),
  //                 label: 'To-Do',
  //               ),
  //               BottomNavigationBarItem(
  //                 icon: Icon(Icons.timer),
  //                 label: 'Pomodoro',
  //               ),
  //               BottomNavigationBarItem(
  //                 icon: Icon(Icons.bar_chart),
  //                 label: 'Stats',
  //               ),
  //               BottomNavigationBarItem(
  //                 icon: Icon(Icons.tips_and_updates),
  //                 label: 'AITips',
  //               ),
  //               BottomNavigationBarItem(
  //                 icon: Icon(Icons.logout),
  //                 label: 'Logout',
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  //   Widget _buildBottomNav() {
  //     final isDark = Theme.of(context).brightness == Brightness.dark;

  //     final List<Color> selectedColors = [
  //       Colors.deepOrange,
  //       Colors.cyan,
  //       Colors.green,
  //       Colors.purple,
  //       Colors.orange,
  //       Colors.redAccent,
  //     ];

  //     final icons = [
  //       Icons.home,
  //       Icons.check_circle_outline,
  //       Icons.timer,
  //       Icons.bar_chart,
  //       Icons.tips_and_updates,
  //       Icons.logout,
  //     ];

  //     final labels = [
  //       'Home',
  //       'To-Do',
  //       'Pomodoro',
  //       'Stats',
  //       'AI Tips',
  //       'Logout'
  //     ];

  //    return Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
  //     child: Container(
  //        decoration: BoxDecoration(
  //         gradient: LinearGradient(
  //           colors: isDark
  //               ? [Color(0xFF1F1C2C), Color(0xFF928DAB)]
  //               : [Color(0xFFE0C3FC), Color(0xFF8EC5FC)],
  //           begin: Alignment.topLeft,
  //           end: Alignment.bottomRight,
  //         ),
  //         borderRadius: BorderRadius.circular(35),
  //         boxShadow: [
  //           BoxShadow(
  //             color: isDark
  //                 ? Colors.black.withOpacity(0.3)
  //                 : Colors.grey.withOpacity(0.15),
  //             blurRadius: 12,
  //             offset: const Offset(0, 6),
  //           ),
  //         ],
  //       ),
  //       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceAround,
  //         children: List.generate(icons.length, (index) {
  //           final isSelected = _selectedIndex == index;
  //           return GestureDetector(
  //             onTap: () {
  //               if (index == 5) {
  //                 _confirmLogout(context); // Show dialog before logging out
  //               } else {
  //                _onNavItemTapped(index);
  //               }
  //             },
  //             child: AnimatedContainer(
  //                     duration: const Duration(milliseconds: 300),
  //                     padding: const EdgeInsets.symmetric(
  //                       horizontal: 12,
  //                       vertical: 6,
  //                     ),
  //                     decoration: isSelected
  //                         ? BoxDecoration(
  //                             color: selectedColors[index].withOpacity(0.15),
  //                             borderRadius: BorderRadius.circular(16),
  //                             boxShadow: [
  //                               BoxShadow(
  //                                 color: selectedColors[index].withOpacity(0.3),
  //                                 blurRadius: 8,
  //                                 offset: const Offset(0, 3),
  //                               ),
  //                             ],
  //                           )
  //                         : null,
  //                     child: AnimatedSwitcher(
  //                       duration: const Duration(milliseconds: 400),
  //                       switchInCurve: Curves.easeOut,
  //                       switchOutCurve: Curves.easeIn,
  //                       transitionBuilder: (child, animation) {
  //                         return SlideTransition(
  //                           position: Tween<Offset>(
  //                             begin: const Offset(0.0, 0.3),
  //                             end: Offset.zero,
  //                           ).animate(animation),
  //                           child: ScaleTransition(
  //                             scale: animation,
  //                             child: child,
  //                           ),
  //                         );
  //                       },
  //                       child: Column(
  //                         key: ValueKey<bool>(isSelected),
  //                         mainAxisSize: MainAxisSize.min,
  //                         children: [
  //                           Icon(
  //                             icons[index],
  //                             color: isSelected
  //                                 ? selectedColors[index]
  //                                 : const Color(0xFF222222),
  //                             size: isSelected ? 28 : 24,
  //                           ),
  //                           if (isSelected)
  //                             Padding(
  //                               padding: const EdgeInsets.only(top: 4),
  //                               child: Text(
  //                                 labels[index],
  //                                 style: TextStyle(
  //                                   fontSize: 12,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: selectedColors[index],
  //                                ),
  //                         ),
  //                       ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           );
  //         }),
  //       ),
  //     ),
    );
  }
}

class FavoriteTipsBottomSheet extends StatefulWidget {
  final List<String> favoriteTips;
  final Function(List<String>) onDelete;

  const FavoriteTipsBottomSheet({
    super.key,
    required this.favoriteTips,
    required this.onDelete,
  });

  @override
  State<FavoriteTipsBottomSheet> createState() =>
      _FavoriteTipsBottomSheetState();
}

class _FavoriteTipsBottomSheetState extends State<FavoriteTipsBottomSheet> {
  late List<String> _favorites;
  bool _isLoading = true;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _favorites = List.from(widget.favoriteTips);
    _loadFavoriteTips();
  }

  Future<void> _loadFavoriteTips() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      final data = doc.data();
      if (data != null && data.containsKey('favoriteTips')) {
        setState(() {
          _favorites = List<String>.from(data['favoriteTips']);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading favorites: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmDelete(int index) async {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No internet connection")));
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Favorite?"),
        content: const Text(
          "Are you sure you want to remove this tip from your favorites?",
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    final deletedTip = _favorites[index];
    setState(() {
      _favorites.removeAt(index);
    });

    widget.onDelete(_favorites);

    // Update Firestore
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'favoriteTips': _favorites,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Tip deleted"),
            action: SnackBarAction(
              label: "UNDO",
              onPressed: () => _undoDelete(index, deletedTip),
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to update: $e")));
    }
  }

  Future<void> _undoDelete(int index, String tip) async {
    setState(() {
      _favorites.insert(index, tip);
    });

    widget.onDelete(_favorites);

    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'favoriteTips': _favorites,
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to undo: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Favorite Tips",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _favorites.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          "No favorites yet!",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: _favorites.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: const Icon(
                            Icons.favorite,
                            color: Colors.pink,
                          ),
                          title: Text(_favorites[index]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(index),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}