import 'dart:math' as math;
import 'dart:ui';

import 'package:ainest/screens/upgrade_modal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart' as fm;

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
//       home: const SplashDecisionsEatRight(),
//     );
//   }
// }

class SplashEatRight extends StatefulWidget {
  const SplashEatRight({super.key});

  @override
  State<SplashEatRight> createState() => _SplashEatRightState();
}

class _SplashEatRightState extends State<SplashEatRight> {
  

  @override
  Widget build(BuildContext context) {
     return const EatRightOnboarding();
  }
}

class EatRightOnboarding extends StatelessWidget {
  const EatRightOnboarding({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F2), // light cream background
      body: Column(
        children: [
          // Top Section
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
                        Color(0xFFF8E1C4),
                        Color(0xFF8B4513),
                      ], // cream to brown
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
                Lottie.asset(
                  'assets/lottie/eatright_animation.json',
                  height: 300,
                ),
                const Positioned(
                  top: 40,
                  right: 20,
                  child: Icon(
                    Icons.restaurant_menu,
                    color: Colors.brown,
                    size: 36,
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
          // Bottom Section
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
                          'Eat Well,\nLive Better',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.brown.shade800,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      FadeInUp(
                        delay: const Duration(milliseconds: 600),
                        child: Text(
                          'EatRight suggests meals, plans your week,\nand helps you make healthy choices.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),

                      const Spacer(),

                      InkWell(
                        onTap: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('seenEatRightOnboarding', true);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EatRightPage(),
                            ),
                          );
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFFF8E1C4), Color(0xFF8B4513)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFFE6C28B),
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
                    Icons.local_dining,
                    color: Colors.orange,
                    size: 32,
                  ),
                ),
                const Positioned(
                  right: 20,
                  bottom: 20,
                  child: Icon(Icons.eco, color: Colors.green, size: 30),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//............... Home Page ..............

class EatRightPage extends StatefulWidget {
  const EatRightPage({super.key});

  @override
  State<EatRightPage> createState() => _EatRightHomePageState();
}

class _EatRightHomePageState extends State<EatRightPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  List<FallingFood> foods = [];
  bool isDarkMode = false;
  int currentTipIndex = 0;
  int streak = 0;
  List<String> tips = [];
  late Timer _tipTimer;
  bool is_premium = false;

  final _foodEmojis = [
    "🍎",
    "🍊",
    "🍌",
    "🍓",
    "🥦",
    "🥕",
    "🍇",
    "🍉",
    "🌽",
    "🥬",
  ];

  final List<Map<String, String>> features = [
    {"emoji": "🥗", "title": "Meal Planner"},
    {"emoji": "🍽", "title": "Nearby Restaurants"},
    {"emoji": "🛒", "title": "Smart Grocery List"},
    {"emoji": "📖", "title": "Recipes"},
    {"emoji": "📊", "title": "Track Food & Mood"},
    {"emoji": "🌿", "title": "Nutrition Tips"},
  ];

  // final List<String> tips = [
  //   "Eat fresh, eat healthy 🥦",
  //   "Hydration is key – drink enough water 💧",
  //   "Whole foods > processed foods 🍏",
  //   "Plan your meals to avoid junk cravings 🥗",
  //   "Listen to your body's hunger signals 🍽",
  // ];

  @override
  void initState() {
    super.initState();
 _setFallbackTips(); // <-- ensures tips is never empty
    // Animation for falling food
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generateFoods();
    });

    _loadStreak();
    _fetchTipsFromAI();
    _checkPremiumStatus();

    final random = Random();
    foods = List.generate(12, (index) {
      return FallingFood(
        left: random.nextDouble() * 400,
        size: 30 + random.nextDouble() * 20,
        emoji: _foodEmojis[random.nextInt(_foodEmojis.length)],
        speed: 0.2 + random.nextDouble() * 0.4,
      );
    });

    // Tip rotation
    _tipTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (tips.isNotEmpty) {
        setState(() {
          currentTipIndex = (currentTipIndex + 1) % tips.length;
        });
      }
    });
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

  void _generateFoods() {
    final random = Random();
    foods = List.generate(12, (index) {
      return FallingFood(
        left: random.nextDouble() * MediaQuery.of(context).size.width,
        size: 30 + random.nextDouble() * 20,
        emoji: _foodEmojis[random.nextInt(_foodEmojis.length)],
        speed: 0.3 + random.nextDouble() * 0.4,
      );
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
            {"role": "system", "content": "You are a nutrition assistant."},
            {
              "role": "user",
              "content":
                  "Give me 5 short healthy eating tips, each under 10 words.",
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
        tips = ["Eat fresh, eat healthy 🥦", "Drink enough water 💧"];
      });
    }
  }

  void _setFallbackTips() {
    tips = [
      "Eat fresh, eat healthy 🥦",
      "Hydration is key 💧",
      "Whole foods > processed foods 🍏",
      "Plan your meals 🥗",
      "Listen to your body's hunger signals 🍽",
    ];
  }

  Future<void> _loadStreak() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('eatstreaks')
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

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Premium Feature 🔒"),
        content: const Text(
          "Upgrade to Premium to unlock Nearby Restaurants feature!",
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
              Icon(Icons.restaurant, size: 64, color: Colors.amber),
                SizedBox(height: 12),
              const Text(
                "🌟 Upgrade to Premium",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Get access to exclusive features like Nearby Restaurants.",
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

  Future<void> _complete() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('eatstreaks')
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

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _tipTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // 🍏 Falling food animation background
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                children: foods.map((food) {
                  double progress =
                      (_controller.value * screenHeight * food.speed) %
                      screenHeight;
                  double sway =
                      math.sin(
                        (_controller.value * 2 * math.pi * food.speed) +
                            food.left,
                      ) *
                      10;
                  return Positioned(
                    top: progress,
                    left: food.left + sway,
                    child: Transform.rotate(
                      angle: _controller.value * 2 * math.pi * food.speed,
                      child: Text(
                        food.emoji,
                        style: TextStyle(fontSize: food.size),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          // 📱 Main UI
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDarkMode
                    ? [
                        // const Color(0xFF6D9B7B),
                        const Color(0xFF4E7D5A), // soft dark green
                        // const Color(0xFFFFB75E),
                        const Color(0xFFF8E1C4), // warm beige
                        // const Color(0xFF4E7D5A),
                        const Color(0xFF6D4C41), // soft brown
                      ]
                    : [
                        // const Color(0xFFFFE0B2),
                        const Color(0xFFFFF9F2), // light cream
                        // const Color(0xFFFFB75E),
                        const Color(0xFFF8E1C4), // warm beige
                        // const Color(0xFF6D9B7B),
                        const Color(0xFF8B4513), // medium brown
                      ],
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
                    // Header Card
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
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: isDarkMode
                                  ? Colors.white70
                                  : Colors.green.shade700,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            "Welcome to EatRight 🍏",
                            style: GoogleFonts.poppins(
                              fontSize: screenWidth * 0.045,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode
                                  ? Colors.orangeAccent
                                  : Colors.brown.shade700,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Icon(
                              isDarkMode ? Icons.dark_mode : Icons.light_mode,
                              color: Colors.black54,
                            ),
                            onPressed: () {
                              setState(() => isDarkMode = !isDarkMode);
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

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
                          Icon(
                            Icons.local_dining,
                            size: screenWidth * 0.06,
                            color: isDarkMode
                                ? Colors.orangeAccent
                                : Colors.green.shade700,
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

                    // Streak Counter
                    Row(
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          color: isDarkMode ? Colors.orangeAccent : Colors.red,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            "Streak: $streak days",
                            style: GoogleFonts.poppins(
                              color: isDarkMode
                                  ? Colors.white70
                                  : Colors.black87,
                              fontWeight: FontWeight.w500,
                              fontSize: screenWidth * 0.03,
                            ),
                          ),
                        ),
                        const Spacer(),
                        // const SizedBox(width: 14),
                        ElevatedButton(
                          onPressed: _complete,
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

                    // Features Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: features.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: screenWidth > 900
                            ? 4
                            : screenWidth > 600
                            ? 3
                            : 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.95,
                      ),
                      itemBuilder: (context, index) {
                        final item = features[index];
                        final isLocked =
                            item["title"] == "Nearby Restaurants" &&
                            !is_premium;

                        return ZoomIn(
                          delay: Duration(milliseconds: 100 * index),
                          child: GestureDetector(
                            onTap: () {
                              switch (item["title"]) {
                                case "Meal Planner":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => MealPlannerPage(),
                                    ),
                                  );
                                  break;
                                case "Nearby Restaurants":
                                  if (is_premium) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            NearbyRestaurantsPage(),
                                      ),
                                    );
                                  } else {
                                    _showUpgradeDialog(); // 👈 Show alert if not premium
                                  }
                                  break;
                                case "Smart Grocery List":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => GroceryListPage(),
                                    ),
                                  );
                                  break;
                                case "Recipes":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => RecipesPage(),
                                    ),
                                  );
                                  break;
                                case "Track Food & Mood":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => TrackFoodMoodPage(),
                                    ),
                                  );
                                  break;
                                case "Nutrition Tips":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => NutritionTipsPage(),
                                    ),
                                  );
                                  break;
                              }
                            },
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: isDarkMode
                                        ? Colors.black.withOpacity(0.8)
                                        : const Color(
                                            0xFFFFF9F2,
                                          ).withOpacity(0.95),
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
                                          fontSize: screenWidth * 0.08,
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
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FallingFood {
  final double left;
  final double size;
  final String emoji;
  final double speed;

  FallingFood({
    required this.left,
    required this.size,
    required this.emoji,
    required this.speed,
  });
}

class MealPlannerPage extends StatefulWidget {
  const MealPlannerPage({super.key});

  @override
  State<MealPlannerPage> createState() => _MealPlannerPageState();
}

class _MealPlannerPageState extends State<MealPlannerPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = false;
  bool isDarkMode = false;

  final List<String> _days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  Map<String, Map<String, Map<String, dynamic>>> meals = {};
  int _dailyCalorieGoal = 2000;

  // Map<String, Map<String, String>> meals = {
  //   "Mon": {
  //     "Breakfast": "Oatmeal with fruits",
  //     "Lunch": "Grilled chicken salad",
  //     "Dinner": "Salmon with veggies",
  //     "Snacks": "Almonds & Yogurt",
  //   },
  // };

  @override
  void initState() {
    super.initState();
    // Initialize meals with empty values so UI doesn't crash
    for (var day in _days) {
      meals[day] = {
        "Breakfast": {"item": "", "calories": 0},
        "Lunch": {"item": "", "calories": 0},
        "Dinner": {"item": "", "calories": 0},
        "Snacks": {"item": "", "calories": 0},
      };
    }

    _tabController = TabController(length: _days.length, vsync: this);
    _fetchMealPlanFromFirebase();
    _initializeMealPlan();
  }

  Future<void> _initializeMealPlan() async {
    await _fetchMealPlanFromFirebase();
    if (meals.values.every(
      (dayMeals) => dayMeals.values.every((m) => (m["item"] as String).isEmpty),
    )) {
      // Firebase me kuch nahi hai to AI se generate karo
      await _generateMealPlanFromAI();
    }
  }

  Future<void> _fetchMealPlanFromFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('mealPlans')
        .doc('current')
        .get();

    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        meals = (data['meals'] as Map).map((day, mealMap) {
          return MapEntry(
            day,
            (mealMap as Map).map((mealType, mealData) {
              return MapEntry(mealType, Map<String, dynamic>.from(mealData));
            }),
          );
        });
        _dailyCalorieGoal = data['dailyCalorieGoal'] ?? 2000;
      });
    } else {
      for (var day in _days) {
        meals[day] = {
          "Breakfast": {"item": "", "calories": 0},
          "Lunch": {"item": "", "calories": 0},
          "Dinner": {"item": "", "calories": 0},
          "Snacks": {"item": "", "calories": 0},
        };
      }
    }
  }

  Future<void> _saveMealPlanToFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('mealPlans')
        .doc('current')
        .set({
          'meals': meals,
          'dailyCalorieGoal': _dailyCalorieGoal,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> _generateMealPlanFromAI() async {
    setState(() => _loading = true);
    try {
      final res = await http.post(
        Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
        headers: {
          "Authorization":
              "Bearer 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", // Replace securely
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "model": "openai/gpt-3.5-turbo",
          "messages": [
            {
              "role": "system",
              "content":
                  "You are a nutrition planner AI. Respond in valid JSON only.",
            },
            {
              "role": "user",
              "content": """
Generate a healthy 7-day meal plan with Breakfast, Lunch, Dinner, and Snacks for each day.  
For each meal, include:
- "item": string description
- "calories": integer value only (no units, no quotes, no extra text)

Return strictly valid JSON like:
{
 "Mon": {
    "Breakfast": {"item": "Oatmeal with fruits", "calories": 350},
    "Lunch": {"item": "Grilled chicken salad", "calories": 500},
    "Dinner": {"item": "Salmon with veggies", "calories": 600},
    "Snacks": {"item": "Almonds & Yogurt", "calories": 250}
  },
  "Tue": { ... }
}
""",
            },
          ],
          "max_tokens": 1000, // Increased to fit calories
        }),
      );

      if (res.statusCode == 200) {
        final text = jsonDecode(res.body)["choices"][0]["message"]["content"];

        final parsed = Map<String, dynamic>.from(jsonDecode(text));

        setState(() {
          meals = parsed.map((day, mealMap) {
            final mealMapCast = Map<String, dynamic>.from(mealMap);
            return MapEntry(
              day,
              mealMapCast.map((mealType, mealData) {
                final data = Map<String, dynamic>.from(mealData);
                return MapEntry(mealType, {
                  "item": data["item"] ?? "",
                  "calories": data["calories"] is int
                      ? data["calories"]
                      : int.tryParse(data["calories"].toString()) ?? 0,
                });
              }),
            );
          });
        });

        await _saveMealPlanToFirebase();
      } else {
        print("API Error: ${res.body}");
      }
    } catch (e) {
      print("AI Generation Error: $e");
    }
    setState(() => _loading = false);
  }

  Future<int> _getCaloriesFromAI(String item) async {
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
              "content":
                  "You are a nutrition AI. Respond with only a number (integer) for calories.",
            },
            {"role": "user", "content": "Estimate the calories for: $item"},
          ],
          "max_tokens": 10,
        }),
      );

      if (res.statusCode == 200) {
        final text = jsonDecode(res.body)["choices"][0]["message"]["content"];
        return int.tryParse(text.trim()) ?? 0;
      }
    } catch (e) {
      print("AI Calories Error: $e");
    }
    return 0;
  }

  Future<void> _editMeal(String day, String mealType) async {
    final itemController = TextEditingController(
      text: meals[day]?[mealType]?['item'] ?? "",
    );
    final calController = TextEditingController(
      text: meals[day]?[mealType]?['calories']?.toString() ?? "0",
    );

    final inputDecoration = InputDecoration(
      hintStyle: TextStyle(
        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: isDarkMode ? Colors.grey : Colors.grey.shade400,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: isDarkMode ? const Color(0xFF8B6B61) : const Color(0xFF8B4513),
        ),
      ),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDarkMode
            ? const Color(0xFF2E2A27)
            : const Color(0xFFFFF9F2),
        title: Text(
          "Edit $mealType",
          style: GoogleFonts.poppins(
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: itemController,
              decoration: inputDecoration.copyWith(labelText: "Meal"),
              onChanged: (val) async {
                if (val.trim().isNotEmpty) {
                  int cal = await _getCaloriesFromAI(val);
                  calController.text = cal.toString();
                }
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: calController,
              decoration: inputDecoration.copyWith(labelText: "Calories"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(
                color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B4513), // medium brown
            ),
            onPressed: () {
              setState(() {
                meals[day]![mealType] = {
                  "item": itemController.text,
                  "calories": int.tryParse(calController.text) ?? 0,
                };
              });
              _saveMealPlanToFirebase();
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _deleteMeal(String day, String mealType) {
    setState(() {
      meals[day]?[mealType] = {"item": "", "calories": 0};
    });
    _saveMealPlanToFirebase();
  }

  Widget _buildMealCard(String day, String mealType, IconData icon) {
    return Card(
      color: isDarkMode
          ? const Color(0xFF3E342F)
          : const Color(0xFFFFF9F2).withOpacity(0.95),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isDarkMode
              ? const Color(0xFFF8E1C4).withOpacity(0.2) // warm beige
              : const Color(0xFF8B4513).withOpacity(0.2), // brown tint
          child: Icon(
            icon,
            color: isDarkMode
                ? const Color(0xFFF8E1C4) // warm beige
                : const Color(0xFF8B4513), // brown
          ),
        ),
        title: Text(
          meals[day]?[mealType]?['item']?.toString().isNotEmpty == true
              ? meals[day]![mealType]!['item']
              : "Tap to add $mealType",
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              color: isDarkMode ? Colors.orangeAccent : Colors.green.shade700,
              onPressed: () => _editMeal(day, mealType),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              color: isDarkMode ? Colors.redAccent : Colors.red.shade700,
              onPressed: () => _deleteMeal(day, mealType),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalorieTracker(String day) {
    int totalCalories = meals[day]!.values.fold(0, (sum, mealData) {
      return sum + ((mealData['calories'] ?? 0) as int);
    });
    double progress = totalCalories / _dailyCalorieGoal;
    if (progress > 1) progress = 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Calorie Intake",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 10,
          backgroundColor: isDarkMode ? Colors.grey[800] : Colors.grey[300],
          valueColor: AlwaysStoppedAnimation(
            isDarkMode ? const Color(0xFF8B6B61) : const Color(0xFF8B4513),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "$totalCalories / $_dailyCalorieGoal kcal",
          style: TextStyle(
            fontSize: 13,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDarkMode
              ? [
                  const Color(0xFF4E7D5A), // deep green
                  const Color(0xFFF8E1C4), // warm orange
                  const Color(0xFF6D4C41),
                ]
              : [
                  const Color(0xFFFFF9F2),
                  const Color(0xFFF8E1C4), // warm orange
                  const Color(0xFF8B4513),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            "Meal Planner",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _generateMealPlanFromAI,
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: _days.map((day) {
                  if (meals[day] == null) {
                    return const Center(child: Text("No meal data available"));
                  }
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: ListView(
                      children: [
                        Text(
                          day, // <-- yahan day ka label
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildCalorieTracker(day),
                        const SizedBox(height: 20),
                        _buildMealCard(day, "Breakfast", Icons.free_breakfast),
                        _buildMealCard(day, "Lunch", Icons.lunch_dining),
                        _buildMealCard(day, "Dinner", Icons.dinner_dining),
                        _buildMealCard(day, "Snacks", Icons.cookie),
                      ],
                    ),
                  );
                }).toList(),
              ),
        bottomNavigationBar: TabBar(
          controller: _tabController,
          indicatorColor: isDarkMode
              ? Colors.orangeAccent
              : Colors.green.shade700,
          labelColor: isDarkMode ? Colors.white : Colors.brown.shade800,
          unselectedLabelColor: isDarkMode ? Colors.white70 : Colors.black54,
          isScrollable: true,
          tabs: _days.map((d) => Tab(text: d)).toList(),
        ),
      ),
    );
  }
}

class NearbyRestaurantsPage extends StatefulWidget {
  const NearbyRestaurantsPage({super.key});

  @override
  State<NearbyRestaurantsPage> createState() => _NearbyRestaurantsPageState();
}

class _NearbyRestaurantsPageState extends State<NearbyRestaurantsPage> {
  bool _isLoading = true;
  bool isDarkMode = false;
  String _searchQuery = '';
  String _error = '';
  List<Map<String, dynamic>> _restaurants = [];
  List<Map<String, dynamic>> _filteredRestaurants = [];
  bool _isMapView = false;
  String _selectedCuisine = 'All';
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    _fetchRestaurants();
  }

  Future<void> _fetchRestaurants() async {
    try {
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _error = "Location permission denied.";
          _isLoading = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _currentLocation = LatLng(position.latitude, position.longitude);

      final url = Uri.parse(
        'https://overpass-api.de/api/interpreter?data=[out:json];node["amenity"="restaurant"](around:2000,${position.latitude},${position.longitude});out;',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        List<Map<String, dynamic>> restaurants = [];

        for (var element in data["elements"]) {
          // Declare lat/lon here
          double? lat = element["lat"];
          double? lon = element["lon"];

          if (lat != null && lon != null) {
            // Filter only Karachi coordinates
            if (lat >= 24.8 && lat <= 25.1 && lon >= 66.9 && lon <= 67.3) {
              restaurants.add({
                "name": element["tags"]?["name"] ?? "Unnamed Restaurant",
                "cuisine": element["tags"]?["cuisine"] ?? "Unknown",
                "lat": lat,
                "lon": lon,
                "location":
                    "${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}",
              });
            }
          }
        }

        setState(() {
          _restaurants = restaurants;
          _filteredRestaurants = List.from(_restaurants);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = "Failed to fetch restaurants.";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "Error: $e";
        _isLoading = false;
      });
    }
  }

  void _filterRestaurants(String cuisine) {
    setState(() {
      _selectedCuisine = cuisine;
      _filteredRestaurants = _restaurants.where((r) {
        final matchesCuisine = cuisine == 'All' || r["cuisine"] == cuisine;
        final matchesSearch = r["name"].toString().toLowerCase().contains(
          _searchQuery.toLowerCase(),
        );
        return matchesCuisine && matchesSearch;
      }).toList();
    });
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      _filterRestaurants(_selectedCuisine);
    });
  }

  void _showRestaurantDetails(Map<String, dynamic> restaurant) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // Glassmorphism ke liye
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.4)
                    : Colors.white.withOpacity(0.4),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant["name"] ?? "Unknown Restaurant",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Cuisine: ${restaurant["cuisine"] ?? "Not specified"}",
                    style: TextStyle(
                      fontSize: 16,
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Location: ${restaurant["location"] ?? '${restaurant["lat"]}, ${restaurant["lon"]}'}",
                    style: TextStyle(
                      fontSize: 14,
                      color: isDarkMode ? Colors.grey[300] : Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDarkMode
                          ? const Color(0xFF6D9B7B).withOpacity(0.8)
                          : const Color(0xFFFFB75E).withOpacity(0.8),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.directions),
                    label: const Text("Get Directions"),
                    onPressed: () {
                      final lat = restaurant["lat"];
                      final lon = restaurant["lon"];
                      final url =
                          "https://www.google.com/maps/dir/?api=1&destination=$lat,$lon";
                      launchUrl(Uri.parse(url));
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryGradient = isDarkMode
        ? [
            const Color(0xFF4E7D5A), // deep green
            const Color(0xFFF8E1C4), // warm orange
            const Color(0xFF6D4C41), // darker green
          ]
        : [
            const Color(0xFFFFF9F2),
            const Color(0xFFF8E1C4), // warm orange
            const Color(0xFF8B4513), // light green
          ];

    final accentColor = isDarkMode
        ? const Color(0xFFFFB75E)
        : const Color(0xFF4E7D5A);

    final textColor = isDarkMode ? Colors.white : Colors.black87;

    final cardColor = isDarkMode
        ? const Color(0xFF2A2A2A)
        : Colors.white.withOpacity(0.9);

    final cuisines = ['All', ..._restaurants.map((r) => r["cuisine"]).toSet()];

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'Nearby Restaurants',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),

        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
            color: accentColor,
            onPressed: () {
              setState(() {
                isDarkMode = !isDarkMode;
              });
            },
          ),
          IconButton(
            icon: Icon(_isMapView ? Icons.list : Icons.map),
            color: accentColor,
            onPressed: () => setState(() => _isMapView = !_isMapView),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: primaryGradient,
            // colors: isDarkMode
            //     ? [
            //         const Color(0xFF4E7D5A),
            //         const Color(0xFF6D9B7B),
            //         const Color(0xFFFFB75E),
            //       ]
            //     : [
            //         const Color(0xFFFFE0B2),
            //         const Color(0xFFFFB75E),
            //         const Color(0xFF6D9B7B),
            //       ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          // 🔹 Avoid AppBar overlap
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error.isNotEmpty
              ? Center(
                  child: Text(_error, style: TextStyle(color: textColor)),
                )
              : Column(
                  children: [
                    // Cuisine Filter
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: cuisines.map((cuisine) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(
                                cuisine,
                                style: TextStyle(
                                  color: _selectedCuisine == cuisine
                                      ? Colors.white
                                      : textColor,
                                ),
                              ),
                              selected: _selectedCuisine == cuisine,
                              selectedColor: accentColor,
                              backgroundColor: cardColor,
                              onSelected: (_) => _filterRestaurants(cuisine),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? Colors.white.withOpacity(0.08)
                                  : Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDarkMode
                                    ? Colors.white.withOpacity(0.08)
                                    : Colors.black.withOpacity(0.05),
                              ),
                            ),
                            child: TextField(
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                hintText: "Search restaurants...",
                                hintStyle: TextStyle(
                                  color: isDarkMode
                                      ? Colors.white54
                                      : Colors.black54,
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: accentColor,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(14),
                              ),
                              onChanged: _onSearchChanged,
                            ),
                          ),
                        ),
                      ),
                    ),

                    Expanded(
                      child: _isMapView ? _buildMapView() : _buildListView(),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      itemCount: _filteredRestaurants.length,
      itemBuilder: (context, index) {
        final restaurant = _filteredRestaurants[index];
        return GestureDetector(
          onTap: () => _showRestaurantDetails(restaurant),
          child: Card(
            color: isDarkMode
                ? const Color(0xFF4E7D5A).withOpacity(0.85) // dark green tone
                : const Color(0xFFFFF9F2), // cream white
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: Icon(
                Icons.restaurant,
                color: isDarkMode ? Colors.orangeAccent : Colors.green.shade700,
              ),
              title: Text(
                restaurant["name"],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.brown.shade800,
                ),
              ),
              subtitle: Text(
                "Cuisine: ${restaurant["cuisine"]}\n"
                "Location: ${restaurant["location"] ?? '${restaurant["lat"]}, ${restaurant["lon"]}'}",
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.black87,
                ),
              ),
              isThreeLine: true,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMapView() {
    return fm.FlutterMap(
      options: fm.MapOptions(
        center: _currentLocation ?? LatLng(0, 0),
        zoom: 15,
      ),
      children: [
        fm.TileLayer(
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          userAgentPackageName: 'com.example.app',
        ),
        fm.MarkerLayer(
          markers: [
            // Current Location Marker
            if (_currentLocation != null)
              fm.Marker(
                point: _currentLocation!,
                width: 40,
                height: 40,
                builder: (context) => Icon(
                  Icons.my_location,
                  color: isDarkMode
                      ? Colors.orangeAccent
                      : Colors.green.shade700,
                  size: 30,
                ),
              ),

            // Restaurant Markers
            ..._filteredRestaurants.map((r) {
              return fm.Marker(
                point: LatLng(r["lat"], r["lon"]),
                width: 40,
                height: 40,
                builder: (context) => GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor:
                          Colors.transparent, // Make it transparent
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (_) {
                        return ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                            child: Container(
                              color: isDarkMode
                                  ? const Color(0xFF4E7D5A).withOpacity(0.8)
                                  : Colors.white.withOpacity(0.85),
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r["name"] ?? "Unknown Restaurant",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: isDarkMode
                                          ? Colors.white
                                          : Colors.brown.shade800,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Cuisine: ${r["cuisine"] ?? "Not specified"}",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: isDarkMode
                                          ? Colors.white70
                                          : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isDarkMode
                                          ? Colors.orangeAccent.withOpacity(0.8)
                                          : Colors.green.shade700,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: const Icon(Icons.directions),
                                    label: const Text("Get Directions"),
                                    onPressed: () {
                                      final lat = r["lat"];
                                      final lon = r["lon"];
                                      final url =
                                          "https://www.google.com/maps/dir/?api=1&destination=$lat,$lon";
                                      launchUrl(Uri.parse(url));
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  child: Icon(
                    Icons.location_on,
                    color: isDarkMode ? Colors.orangeAccent : Colors.redAccent,
                    size: 30,
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    );
  }
}

class GroceryListPage extends StatefulWidget {
  const GroceryListPage({super.key});

  @override
  State<GroceryListPage> createState() => _GroceryListPageState();
}

class _GroceryListPageState extends State<GroceryListPage> {
  List<Map<String, dynamic>> groceries = [];
  bool isDarkMode = false;
  TextEditingController nameController = TextEditingController();
  TextEditingController qtyController = TextEditingController();
  String selectedCategory = 'All';
  List<String> aiSuggestions = [];
  bool isLoadingSuggestions = true;

  final List<String> categories = [
    'All',
    'Vegetables',
    'Fruits',
    'Dairy',
    'Meat',
    'Snacks',
    'Beverages',
  ];

  final Map<String, String> categoryEmojis = {
    'Vegetables': '🥦',
    'Fruits': '🍎',
    'Dairy': '🧀',
    'Meat': '🥩',
    'Snacks': '🍪',
    'Beverages': '🥤',
  };

  @override
  void initState() {
    super.initState();
    loadGroceries();
    fetchAISuggestions();
  }

  Future<void> fetchAISuggestions() async {
    setState(() {
      isLoadingSuggestions = true;
    });

    try {
      final apiKey =
          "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"; // apni key rakhein
      final response = await http.post(
        Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $apiKey",
        },
        body: jsonEncode({
          "model": "gpt-3.5-turbo",
          "messages": [
            {
              "role": "system",
              "content":
                  "You are a nutritionist suggesting healthy grocery items.",
            },
            {
              "role": "user",
              "content":
                  "Give me 6 short healthy grocery suggestions with emojis.",
            },
          ],
          "max_tokens": 100,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']?['content'] ?? '';

        if (content.isNotEmpty) {
          aiSuggestions = content
              .split("\n")
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        } else {
          aiSuggestions = ["🥬 Fresh Spinach", "🍎 Apples", "🥕 Carrots"];
        }
      } else {
        print("API Error: ${response.statusCode} - ${response.body}");
        aiSuggestions = ["🥬 Fresh Spinach", "🍎 Apples", "🥕 Carrots"];
      }
    } catch (e) {
      print("Error fetching AI suggestions: $e");
      aiSuggestions = ["🥬 Fresh Spinach", "🍎 Apples", "🥕 Carrots"];
    }

    setState(() {
      isLoadingSuggestions = false;
    });
  }

  Future<void> loadGroceries() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('grocery_list')
          .get();

      setState(() {
        groceries = snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            'name': doc['name'],
            'quantity': doc['quantity'],
            'category': doc['category'],
            'bought': doc['bought'],
          };
        }).toList();
      });
    }
  }

  Future<void> addGrocery(String name, String qty, String category) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('grocery_list')
          .add({
            'name': name,
            'quantity': qty,
            'category': category,
            'bought': false,
          });

      setState(() {
        groceries.insert(0, {
          'id': docRef.id,
          'name': name,
          'quantity': qty,
          'category': category,
          'bought': false,
        });
      });
    }
  }

  Future<void> toggleBought(int index) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final updatedBought = !groceries[index]['bought'];
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('grocery_list')
          .doc(groceries[index]['id'])
          .update({'bought': updatedBought});

      setState(() {
        groceries[index]['bought'] = updatedBought;
      });
    }
  }

  void showEditGroceryDialog(int index) {
    // Pre-fill controllers with existing values
    nameController.text = groceries[index]['name'];
    qtyController.text = groceries[index]['quantity'];
    String selected = groceries[index]['category'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: isDarkMode
                  ? const Color(0xFF2E4735)
                  : const Color(0xFFFFF9F2),
              title: Text(
                'Edit Grocery Item',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.brown.shade800,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'Item name',
                      filled: true,
                      fillColor: isDarkMode
                          ? Colors.white.withOpacity(0.08)
                          : Colors.green.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: qtyController,
                    decoration: InputDecoration(
                      hintText: 'Quantity',
                      filled: true,
                      fillColor: isDarkMode
                          ? Colors.white.withOpacity(0.08)
                          : Colors.green.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selected,
                    items: categories.where((c) => c != 'All').map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() {
                        selected = value!;
                      });
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: isDarkMode
                          ? Colors.white.withOpacity(0.08)
                          : Colors.green.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: isDarkMode
                        ? Colors.orangeAccent
                        : Colors.green.shade700,
                  ),
                  onPressed: () {
                    setState(() {
                      groceries[index] = {
                        'name': nameController.text.trim(),
                        'quantity': qtyController.text.trim(),
                        'category': selected,
                        'bought': groceries[index]['bought'],
                      };
                    });
                    nameController.clear();
                    qtyController.clear();
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteGrocery(int index) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('grocery_list')
          .doc(groceries[index]['id'])
          .delete();

      setState(() {
        groceries.removeAt(index);
      });
    }
  }

  void showAddGroceryDialog() {
    String selected = categories[1];
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: isDarkMode
                  ? const Color(0xFF2E4735) // Dark green tone
                  : const Color(0xFFFFF9F2), // Cream white
              title: Text(
                'Add Grocery Item',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.brown.shade800,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'Item name',
                      filled: true,
                      fillColor: isDarkMode
                          ? Colors.white.withOpacity(0.08)
                          : Colors.green.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: qtyController,
                    decoration: InputDecoration(
                      hintText: 'Quantity',
                      filled: true,
                      fillColor: isDarkMode
                          ? Colors.white.withOpacity(0.08)
                          : Colors.green.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selected,
                    items: categories.where((c) => c != 'All').map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() {
                        selected = value!;
                      });
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: isDarkMode
                          ? Colors.white.withOpacity(0.08)
                          : Colors.green.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: isDarkMode
                        ? Colors.orangeAccent
                        : Colors.green.shade700,
                  ),
                  onPressed: () {
                    if (nameController.text.trim().isNotEmpty) {
                      addGrocery(
                        nameController.text.trim(),
                        qtyController.text.trim(),
                        selected,
                      );
                      nameController.clear();
                      qtyController.clear();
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

  Widget buildCategoryList(String category) {
    final filtered = category == 'All'
        ? groceries
        : groceries.where((g) => g['category'] == category).toList();

    if (filtered.isEmpty) return const SizedBox.shrink();

    return ExpansionTile(
      title: Text(
        '${categoryEmojis[category] ?? ''} $category',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isDarkMode ? Colors.white : Colors.brown.shade800,
        ),
      ),
      children: filtered.map((g) {
        final index = groceries.indexOf(g);
        return Card(
          color: isDarkMode
              ? const Color(0xFF3E5C48) // Softer dark green
              : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: Checkbox(
              value: g['bought'],
              activeColor: isDarkMode
                  ? Colors.orangeAccent
                  : Colors.green.shade700,
              onChanged: (_) => toggleBought(index),
            ),
            title: Text(
              g['name'],
              style: TextStyle(
                decoration: g['bought'] ? TextDecoration.lineThrough : null,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            subtitle: Text(
              'Qty: ${g['quantity']}',
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.edit,
                    color: isDarkMode
                        ? Colors.orangeAccent
                        : Colors.green.shade700,
                  ),
                  onPressed: () => showEditGroceryDialog(index),
                ),
                IconButton(
                  icon: Icon(
                    Icons.delete,
                    color: isDarkMode ? Colors.redAccent : Colors.red.shade400,
                  ),
                  onPressed: () => deleteGrocery(index),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // Healthy Suggestions Widget
  Widget _buildHealthySuggestions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.green.withOpacity(0.15)
            : Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Healthy Suggestions (AI-powered) 🤖",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isDarkMode ? Colors.greenAccent : Colors.green.shade800,
            ),
          ),
          const SizedBox(height: 8),
          isLoadingSuggestions
              ? const Center(child: CircularProgressIndicator())
              : SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: aiSuggestions.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return Chip(
                        label: Text(aiSuggestions[index]),
                        backgroundColor: isDarkMode
                            ? Colors.green.withOpacity(0.25)
                            : Colors.green.shade100,
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgGradient = isDarkMode
        ? const LinearGradient(
            colors: [Color(0xFF4E7D5A), Color(0xFFF8E1C4), Color(0xFF6D4C41)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFFFFF9F2), Color(0xFFF8E1C4), Color(0xFF8B4513)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    return Container(
      decoration: BoxDecoration(gradient: bgGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            "Grocery List 🛒",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.brown.shade800,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: isDarkMode ? Colors.orangeAccent : Colors.green,
              ),
              onPressed: () {
                setState(() {
                  isDarkMode = !isDarkMode;
                });
              },
            ),
          ],
        ),
        body: Column(
          children: [
            _buildHealthySuggestions(),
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
                      label: Text(
                        category,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isDarkMode
                                    ? Colors.white70
                                    : Colors.brown.shade800),
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (_) =>
                          setState(() => selectedCategory = category),
                      selectedColor: isDarkMode
                          ? Colors.orangeAccent.withOpacity(0.8)
                          : Colors.green.shade700.withOpacity(0.8),
                      backgroundColor: isDarkMode
                          ? Colors.white.withOpacity(0.08)
                          : Colors.green.shade50,
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: groceries.isEmpty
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
                                .map((cat) => buildCategoryList(cat))
                                .toList()
                          : [buildCategoryList(selectedCategory)],
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: showAddGroceryDialog,
          backgroundColor: isDarkMode
              ? Colors.orangeAccent
              : Colors.green.shade700,
          label: const Text('Add Item', style: TextStyle(color: Colors.white)),
          icon: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  String selectedCategory = "All";
  String searchQuery = "";
  bool isDarkMode = false;
  bool isLoading = false;

  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  List<String> categories = ["All"];
  List<Map<String, dynamic>> recipes = [];
  Set<String> favoriteIds = {};
  List<Map<String, dynamic>> favoriteRecipes = [];
  bool is_premium = false;

  @override
  void initState() {
    super.initState();
    _loadUserPlan();
    _loadFavorites();
    _fetchCategories();
    _fetchRecipes();
  }

  Future<void> _loadUserPlan() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final doc = await _firestore.collection("users").doc(uid).get();
    setState(() {
      is_premium = doc.data()?["is_premium"] ?? false;
    });
  }

  Future<void> _loadFavorites() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('favoriteMeals')
        .get();

    setState(() {
      favoriteIds = snapshot.docs.map((doc) => doc.id).toSet();
      favoriteRecipes = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Future<void> _toggleFavorite(
    String id, {
    Map<String, dynamic>? recipe,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final favRef = _firestore
        .collection('users')
        .doc(uid)
        .collection('favoriteMeals')
        .doc(id);

    if (favoriteIds.contains(id)) {
      // Remove favorite
      await favRef.delete();
      setState(() {
        favoriteIds.remove(id);
        favoriteRecipes.removeWhere((r) => r["id"] == id);
      });
    } else {
      // Add favorite — require recipe data
      if (recipe != null) {
        await favRef.set(recipe);
        setState(() {
          favoriteIds.add(id);
          favoriteRecipes.add(recipe);
        });
      } else {
        debugPrint("⚠ Cannot add favorite without recipe data");
      }
    }
  }

  Future<void> _saveRating(String mealId, double rating) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('ratings')
        .doc(mealId)
        .set({'rating': rating});
  }

  Future<double?> _getRating(String mealId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('ratings')
        .doc(mealId)
        .get();

    if (doc.exists) {
      return (doc.data()?['rating'] as num?)?.toDouble();
    }
    return null;
  }

  Future<void> _fetchCategories() async {
    try {
      final url = "https://www.themealdb.com/api/json/v1/1/list.php?c=list";
      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);

      if (data["meals"] != null) {
        setState(() {
          categories =
              ["All"] +
              List<String>.from(data["meals"].map((c) => c["strCategory"]));
        });
      }
    } catch (e) {
      debugPrint("Error fetching categories: $e");
    }
  }

  Future<void> _fetchRecipes() async {
    setState(() => isLoading = true);

    try {
      String url;
      if (searchQuery.isNotEmpty) {
        url =
            "https://www.themealdb.com/api/json/v1/1/search.php?s=$searchQuery";
      } else if (selectedCategory == "All") {
        url = "https://www.themealdb.com/api/json/v1/1/search.php?s=";
      } else {
        url =
            "https://www.themealdb.com/api/json/v1/1/filter.php?c=$selectedCategory";
      }

      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);

      if (data["meals"] != null) {
        setState(() {
          recipes = List<Map<String, dynamic>>.from(
            data["meals"].map((meal) {
              return {
                "id": meal["idMeal"] ?? "",
                "title": meal["strMeal"] ?? "No title",
                "image": meal["strMealThumb"] ?? "",
                "category": meal["strCategory"] ?? selectedCategory,
                "is_premium":
                    int.tryParse(meal["idMeal"] ?? "0")! % 3 ==
                    0, // 🔒 every 3rd recipe locked
              };
            }),
          );
        });
      } else {
        setState(() => recipes = []);
      }
    } catch (e) {
      debugPrint("Error fetching recipes: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Premium Feature"),
          content: const Text(
            "This recipe is available only for Premium users. Upgrade now to unlock it!",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showUpgradeModal(); // custom bottomsheet/modal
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
          height: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt, size: 64, color: Colors.amber),
                SizedBox(height: 12),
              const Text(
                "Upgrade to Premium",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Unlock exclusive recipes and features by upgrading to Premium.",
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
                child: const Text("Upgrade Now",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openRecipeDetail(String id) async {
    final url = "https://www.themealdb.com/api/json/v1/1/lookup.php?i=$id";
    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    if (data["meals"] != null) {
      final meal = data["meals"][0];
      final recipe = {
        "id": meal["idMeal"],
        "title": meal["strMeal"],
        "image": meal["strMealThumb"],
        "calories": "N/A",
        "time": "N/A",
        "category": meal["strCategory"],
        "ingredients": _extractIngredients(meal),
        "steps": [meal["strInstructions"] ?? ""],
      };

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RecipeDetailsPage(
            recipeId: recipe["id"],
            recipe: recipe,
            isFavorite: favoriteIds.contains(recipe["id"]),
            onToggleFavorite: () => _toggleFavorite(recipe["id"]),
          ),
        ),
      );
    }
  }

  List<String> _extractIngredients(Map meal) {
    List<String> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final ingredient = meal["strIngredient$i"];
      final measure = meal["strMeasure$i"];
      if ((ingredient?.toString().trim().isNotEmpty ?? false) &&
          (measure?.toString().trim().isNotEmpty ?? false)) {
        ingredients.add("$ingredient - $measure");
      }
    }
    return ingredients;
  }

  void _showFavoritesModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.3)
                  : Colors.white.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: favoriteRecipes.isEmpty
                    ? Center(
                        child: Text(
                          "No favorites yet",
                          style: TextStyle(
                            color: isDarkMode ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: favoriteRecipes.length,
                        itemBuilder: (context, index) {
                          final fav = favoriteRecipes[index];
                          return Card(
                            color: isDarkMode ? Colors.grey[900] : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  fav["image"],
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              title: Text(
                                fav["title"],
                                style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                color: Colors.redAccent,
                                onPressed: () => _toggleFavorite(fav["id"]),
                              ),
                              onTap: () => _openRecipeDetail(fav["id"]),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final cardColor = isDarkMode ? Colors.grey[850]! : Colors.white;
    final selectedChipColor = isDarkMode
        ? Colors.orange.shade400
        : Colors.deepOrange.shade300;

    // Filter recipes by category and search query
    final filteredRecipes = recipes.where((r) {
      return r["title"].toString().toLowerCase().contains(
        searchQuery.toLowerCase(),
      );
    }).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          "Recipes",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: textColor),
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.redAccent),
            onPressed: () {
              _showFavoritesModal();
            },
          ),
          // if (widget.toggleTheme != null)
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: textColor,
            ),
            onPressed: () {
              setState(() {
                isDarkMode = !isDarkMode;
              });
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? const LinearGradient(
                  colors: [
                    Color(0xFF4E7D5A), // deep green
                    Color(0xFFF8E1C4), // warm orange
                    Color(0xFF6D4C41),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : const LinearGradient(
                  colors: [
                    Color(0xFFFFF9F2),
                    Color(0xFFF8E1C4), // warm orange
                    Color(0xFF8B4513),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Search Box
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.08)
                            : Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Search recipes...",
                          hintStyle: TextStyle(
                            color: isDarkMode ? Colors.white70 : Colors.black54,
                          ),
                          prefixIcon: Icon(Icons.search, color: textColor),
                          filled: true,
                          fillColor: Colors.transparent,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.all(14),
                        ),
                        style: TextStyle(color: textColor),
                        onChanged: (val) {
                          setState(() => searchQuery = val);
                          _fetchRecipes();
                        },
                      ),
                    ),
                  ),
                ),
              ),
              // Categories
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    String cat = categories[index];
                    bool isSelected = selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected ? Colors.white : textColor,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: selectedChipColor,
                      backgroundColor: isDarkMode
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.05),
                      onSelected: (_) {
                        setState(() => selectedCategory = cat);
                        _fetchRecipes();
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Recipe List
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : recipes.isEmpty
                    ? Center(
                        child: Text(
                          "No recipes found",
                          style: TextStyle(color: textColor),
                        ),
                      )
                    : ListView.builder(
                        itemCount: recipes.length,
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          final isFav = favoriteIds.contains(recipe["id"]);
                          final locked = recipe["is_premium"] && !is_premium;

                          return GestureDetector(
                            onTap: () {
                              if (locked) {
                                _showUpgradeDialog();
                              } else {
                                _openRecipeDetail(recipe["id"]);
                              }
                            },
                            child: Opacity(
                              opacity: locked
                                  ? 0.6
                                  : 1, // grey-out locked recipes
                              child: Stack(
                                children: [
                                  Card(
                                    color: cardColor,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(12),
                                            bottomLeft: Radius.circular(12),
                                          ),
                                          child: Image.network(
                                            recipe["image"],
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Expanded(
                                          child: ListTile(
                                            title: Text(
                                              recipe["title"],
                                              style: TextStyle(
                                                color: textColor,
                                              ),
                                            ),
                                            trailing: IconButton(
                                              icon: Icon(
                                                isFav
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                              ),
                                              color: isFav
                                                  ? Colors.red
                                                  : Colors.grey,
                                              onPressed: () => _toggleFavorite(
                                                recipe["id"],
                                                recipe: recipe,
                                              ),
                                            ),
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
            ],
          ),
        ),
      ),
    );
  }
}

class RecipeDetailsPage extends StatefulWidget {
  final String recipeId;
  final Map<String, dynamic> recipe;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const RecipeDetailsPage({
    super.key,
    required this.recipeId,
    required this.recipe,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<RecipeDetailsPage> createState() => _RecipeDetailsPageState();
}

class _RecipeDetailsPageState extends State<RecipeDetailsPage> {
  double _rating = 0;
  bool isDarkMode = false;
  late Future<double?> _futureRating;

  @override
  void initState() {
    super.initState();
    _futureRating = _getRating(widget.recipe["id"]);
  }

  Future<void> _saveRating(String mealId, double rating) async {
    await FirebaseFirestore.instance
        .collection('recipes')
        .doc(mealId)
        .collection('ratings')
        .add({'rating': rating, 'timestamp': FieldValue.serverTimestamp()});
  }

  Future<double?> _getRating(String mealId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('recipes')
        .doc(mealId)
        .collection('ratings')
        .get();

    if (snapshot.docs.isEmpty) return 0;

    final ratings = snapshot.docs
        .map((doc) => (doc['rating'] as num).toDouble())
        .toList();

    final avg = ratings.reduce((a, b) => a + b) / ratings.length;
    return avg;
  }

  @override
  Widget build(BuildContext context) {
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.recipe["title"] ?? "Recipe",
          style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: Icon(
              widget.isFavorite ? Icons.favorite : Icons.favorite_border,
            ),
            color: widget.isFavorite ? Colors.redAccent : Colors.white,
            onPressed: widget.onToggleFavorite,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? const LinearGradient(
                  colors: [
                    Color(0xFF4E7D5A), // deep green
                    Color(0xFFF8E1C4), // warm orange
                    Color(0xFF6D4C41), // fresh green
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : const LinearGradient(
                  colors: [
                    Color(0xFFFFF9F2),
                    Color(0xFFF8E1C4), // warm orange
                    Color(0xFF8B4513), // fresh green
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(widget.recipe["image"]),
              ),
              const SizedBox(height: 10),
              Text(
                "Category: ${widget.recipe["category"]}",
                style: TextStyle(color: textColor),
              ),
              const SizedBox(height: 8),
              Text(
                "Calories: ${widget.recipe["calories"]}",
                style: TextStyle(color: textColor),
              ),
              const SizedBox(height: 8),
              Text(
                "Time: ${widget.recipe["time"]}",
                style: TextStyle(color: textColor),
              ),
              const SizedBox(height: 20),
              Text(
                "Ingredients",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: textColor,
                ),
              ),
              ...widget.recipe["ingredients"]
                  .map<Widget>(
                    (ing) => ListTile(
                      title: Text(ing, style: TextStyle(color: textColor)),
                    ),
                  )
                  .toList(),
              const SizedBox(height: 20),
              Text(
                "Instructions",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: textColor,
                ),
              ),
              ...widget.recipe["steps"]
                  .map<Widget>(
                    (step) => ListTile(
                      title: Text(step, style: TextStyle(color: textColor)),
                    ),
                  )
                  .toList(),
              const SizedBox(height: 20),
              Divider(color: textColor.withOpacity(0.5)),
              const SizedBox(height: 10),
              Text(
                "Rate this recipe:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              FutureBuilder<double?>(
                future: _futureRating,
                builder: (context, snapshot) {
                  final initialRating = snapshot.data ?? 0;

                  return RatingBar.builder(
                    initialRating: initialRating,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: true,
                    itemCount: 5,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
                    itemBuilder: (context, _) =>
                        const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (rating) {
                      setState(() => _rating = rating);
                      _saveRating(widget.recipe["id"], rating);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrackFoodMoodPage extends StatefulWidget {
  const TrackFoodMoodPage({super.key});

  @override
  State<TrackFoodMoodPage> createState() => _TrackFoodMoodPageState();
}

class _TrackFoodMoodPageState extends State<TrackFoodMoodPage> {
  final TextEditingController _foodController = TextEditingController();
  final _caloriesController = TextEditingController();
  final double _moodValue = 3;
  String _selectedMood = '😊 Happy';
  final List<Map<String, dynamic>> _entries = [];
  final List<Map<String, dynamic>> _logs = [];
  List<Map<String, dynamic>> _tips = [];
  bool isLoading = false;
  String? _latestMood;
  List<String> _suggestedFoods = [];
  bool isDarkMode = false;

  // final List<String> queries = [
  //   'apple',
  //   'banana',
  //   'salmon',
  //   'spinach',
  //   'quinoa',
  // ];

  @override
  void initState() {
    super.initState();
    _fetchLatestMood();
    _fetchRandomTipsFromAI();
    //  _caloriesController.text = widget.meal['calories'].toString();
  }

  Future<int> _getCaloriesFromAI(String item) async {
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
              "content":
                  "You are a nutrition AI. Respond with only a number (integer) for calories.",
            },
            {"role": "user", "content": "Estimate the calories for: $item"},
          ],
          "max_tokens": 10,
        }),
      );

      if (res.statusCode == 200) {
        final text = jsonDecode(res.body)["choices"][0]["message"]["content"];
        return int.tryParse(text.trim()) ?? 0;
      }
    } catch (e) {
      print("AI Calories Error: $e");
    }
    return 0;
  }

  Future<void> _fetchRandomTipsFromAI() async {
    setState(() => isLoading = true);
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
            {"role": "system", "content": "You are a helpful nutritionist."},
            {
              "role": "user",
              "content":
                  "Give me 5 short, friendly, healthy eating tips under 12 words.",
            },
          ],
          "max_tokens": 150,
        }),
      );

      if (res.statusCode == 200) {
        final content =
            jsonDecode(res.body)["choices"][0]["message"]["content"] ?? "";
        final tipsList = content
            .split(RegExp(r'\n|,|;|- '))
            .map((e) => e.replaceAll(RegExp(r'^\d+[\.\)]\s*'), '').trim())
            .where((e) => e.isNotEmpty)
            .map(
              (t) => {
                'title': 'Nutrition Tip',
                'category': 'General',
                'dietician': 'AI Nutritionist',
                'description': t,
                'icon': '🍏',
              },
            )
            .toList();

        setState(() {
          _tips = tipsList;
        });
      }
    } catch (e) {
      print("AI Tips Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchLatestMood() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('checkins')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          _latestMood = snapshot.docs.first.data()['mood'] ?? '😊 Happy';
          _selectedMood = _latestMood!;
        });

        // After fetching mood, trigger AI tips
        _fetchRandomTipsFromAI();
      }
    } catch (e) {
      debugPrint("Error fetching latest mood: $e");
    }
  }

  //  Future<void> _fetchTipsFromAPI() async {
  //   setState(() {
  //     isLoading = true;
  //     _tips.clear();
  //   });

  //   final user = FirebaseAuth.instance.currentUser;
  //   if (user == null) return;

  //   try {
  //     // 1️⃣ Fetch latest mood first
  //     final moodSnapshot = await FirebaseFirestore.instance
  //         .collection('users')
  //         .doc(user.uid)
  //         .collection('checkins')
  //         .orderBy('timestamp', descending: true)
  //         .limit(1)
  //         .get();

  //     if (moodSnapshot.docs.isNotEmpty) {
  //       _latestMood = moodSnapshot.docs.first.data()['mood'] ?? '😊 Happy';
  //       _selectedMood = _latestMood!;
  //     } else {
  //       _latestMood = '😊 Happy';
  //       _selectedMood = '😊 Happy';
  //     }

  //     // 2️⃣ Get suggested foods based on mood
  //     final suggestedFoods = _getFoodsForMood(_latestMood!);

  //     // 3️⃣ For each suggested food, get nutrition info
  //     List<Map<String, dynamic>> fetchedTips = [];

  //     for (String food in suggestedFoods) {
  //       final response = await http.get(
  //         Uri.parse('https://api.api-ninjas.com/v1/nutrition?query=$food'),
  //         headers: {'X-Api-Key': 'TxfN4kA7RNf4hXAjxKnDIw==KPy9sNJXAkXsQ24o'},
  //       );

  //       if (response.statusCode == 200) {
  //         final List data = jsonDecode(response.body);
  //         if (data.isNotEmpty) {
  //           final item = data[0];
  //           fetchedTips.add({
  //             'title': '$food for ${_latestMood!}',
  //             'description':
  //                 'Calories: ${item['calories'] ?? '0'}, Protein: ${item['protein_g'] ?? '0'}g, Fat: ${item['fat_total_g'] ?? '0'}g\nMood Benefit: ${_getMoodBenefitText(_latestMood!, food)}',
  //             'icon': _getIconForQuery(food),
  //           });
  //         }
  //       }
  //     }

  //     setState(() {
  //       _tips = fetchedTips;
  //     });
  //   } catch (e) {
  //     debugPrint("Error fetching mood-based tips: $e");
  //   } finally {
  //     setState(() => isLoading = false);
  //   }
  // }

  String _getMoodBenefitText(String mood, String food) {
    final benefits = {
      '😔 Sad': {
        'salmon': 'Rich in omega-3s to boost serotonin.',
        'spinach': 'High in folate to improve mood.',
        'banana': 'Contains tryptophan for serotonin production.',
      },
      '😡 Angry': {
        'chamomile tea': 'Helps reduce stress & calm nerves.',
        'blueberries': 'Packed with antioxidants to reduce stress.',
        'oats': 'Stabilizes blood sugar for calmer mood.',
      },
      '😊 Happy': {
        'apple': 'Keeps energy steady throughout the day.',
        'quinoa': 'Provides complex carbs for stable energy.',
        'avocado': 'Supports brain health with healthy fats.',
      },
    };

    return benefits[mood]?[food.toLowerCase()] ??
        'A healthy choice to support your wellbeing.';
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
      filled: true,
      fillColor: isDarkMode
          ? Colors.white.withOpacity(0.1)
          : Colors.brown.shade50,
    );
  }

  Future<void> _fetchMoodAndSuggestFoods() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final moodSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('checkins')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();

    if (moodSnapshot.docs.isNotEmpty) {
      final mood = moodSnapshot.docs.first['mood'] as String;
      setState(() {
        _latestMood = mood;
        _suggestedFoods = _getFoodsForMood(mood);
      });
    }
  }

  List<String> _getFoodsForMood(String mood) {
    switch (mood) {
      case '😔 Sad':
        return ['Salmon', 'Spinach', 'Banana']; // boosts serotonin & energy
      case '😡 Angry':
        return [
          'Chamomile Tea',
          'Blueberries',
          'Oats',
        ]; // calming & stabilizing
      case '😊 Happy':
        return ['Apple', 'Quinoa', 'Avocado']; // maintain energy
      default:
        return ['Apple', 'Spinach', 'Quinoa']; // general healthy foods
    }
  }

  String _getIconForQuery(String query) {
    final icons = {
      'apple': '🍏',
      'banana': '🍌',
      'salmon': '🐟',
      'spinach': '🥬',
      'quinoa': '🌾',
      'chamomile tea': '🍵',
      'blueberries': '🫐',
      'oats': '🥣',
      'avocado': '🥑',
    };
    return icons[query.toLowerCase()] ?? '🍎';
  }

  Future<void> _addEntry() async {
    if (_foodController.text.trim().isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // If calories not filled yet, fetch from AI
      String caloriesText = _caloriesController.text.trim();
      if (caloriesText.isEmpty) {
        final aiCalories = await _getCaloriesFromAI(
          _foodController.text.trim(),
        );
        caloriesText = aiCalories.toString();
      }

      final entry = {
        'food': _foodController.text.trim(),
        'mood': _selectedMood,
        'calories': caloriesText,
        'date': DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
        'timestamp': FieldValue.serverTimestamp(),
      };

      // Save to Firestore — no local _entries update
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('mealtrack')
          .add(entry);

      // Clear inputs for new entry
      _foodController.clear();
      _caloriesController.clear();

      // Keep mood selection for next entry
      _selectedMood = _latestMood ?? '😊 Happy';

      // Trigger AI tips refresh (optional)
      _fetchRandomTipsFromAI();
    } catch (e) {
      debugPrint("Error saving meal entry: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            "Track Food & Mood",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.brown.shade800,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: IconThemeData(
            color: isDarkMode ? Colors.white : Colors.brown.shade800,
          ),
          surfaceTintColor: Colors.transparent,
          actions: [
            IconButton(
              icon: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
              color: isDarkMode ? Colors.white : Colors.brown.shade700,
              onPressed: () {
                setState(() {
                  isDarkMode = !isDarkMode;
                });
              },
            ),
          ],
          bottom: TabBar(
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: isDarkMode
                    ? [Colors.orange.shade300, Colors.deepOrange.shade600]
                    : [Colors.green.shade300, Colors.orange.shade400],
                // colors: isDarkMode
                //     ? [
                //         const Color(0xFFFFE0B8).withOpacity(0.8),
                //         const Color(0xFFFFE0B8).withOpacity(0.8),
                //       ]
                //     : [ Color(0xFFD6FFF5), Color(0xFFD6FFF5)],
              ),
            ),
            labelColor: isDarkMode ? Colors.white : Colors.brown.shade800,
            unselectedLabelColor: isDarkMode
                ? Colors.white70
                : Colors.brown.shade400,
            tabs: const [
              Tab(icon: Icon(Icons.restaurant), text: "Food Logs"),
              Tab(icon: Icon(Icons.emoji_emotions), text: "Mood Tracker"),
              Tab(icon: Icon(Icons.local_offer), text: "Tips"),
            ],
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDarkMode
                  ? [
                      const Color(0xFF4E7D5A), // deep green
                      const Color(0xFFF8E1C4), // warm orange
                      const Color(0xFF6D4C41), // darker green
                    ]
                  : [
                      const Color(0xFFFFF9F2),
                      const Color(0xFFF8E1C4), // warm orange
                      const Color(0xFF8B4513), // light green
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: TabBarView(
              children: [
                _buildFoodLogsTab(),
                _buildMoodTrackerTab(),
                _buildTipsTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _glassContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withOpacity(0.08) // dark mode me halka white overlay
            : Colors.brown.withOpacity(
                0.05,
              ), // light mode me halka brown overlay
        borderRadius: BorderRadius.circular(20),
        // border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.3)
                : Colors.brown.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(20), child: child),
    );
  }

  Widget _buildFoodLogsTab() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text("Please log in to see food logs."));
    }

    // Listen directly to mealtrack changes
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('mealtrack')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, logsSnapshot) {
        if (logsSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final logs = logsSnapshot.hasData
            ? logsSnapshot.data!.docs
                  .map((doc) => doc.data() as Map<String, dynamic>)
                  .toList()
            : [];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _glassContainer(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _foodController,
                      decoration: _inputDecoration(
                        "What did you eat?",
                        Icons.fastfood,
                      ),
                      onSubmitted: (value) async {
                        if (value.trim().isNotEmpty) {
                          int calories = await _getCaloriesFromAI(value.trim());
                          setState(() {
                            _caloriesController.text = calories.toString();
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _caloriesController,
                      keyboardType: TextInputType.number,
                      readOnly: true,
                      decoration: _inputDecoration(
                        "Calories (auto-filled)",
                        Icons.local_fire_department,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue:
                          [
                            '😊 Happy',
                            '😐 Neutral',
                            '😔 Sad',
                            '😴 Tired',
                            '🤢 Sick',
                          ].contains(_selectedMood)
                          ? _selectedMood
                          : '😊 Happy',
                      items:
                          [
                                '😊 Happy',
                                '😐 Neutral',
                                '😔 Sad',
                                '😴 Tired',
                                '🤢 Sick',
                              ]
                              .map(
                                (mood) => DropdownMenuItem(
                                  value: mood,
                                  child: Text(
                                    mood,
                                    style: TextStyle(
                                      color: isDarkMode
                                          ? Colors.white
                                          : Colors.brown.shade700,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (value) =>
                          setState(() => _selectedMood = value!),
                      decoration: _inputDecoration(
                        "Mood",
                        Icons.emoji_emotions,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      onPressed: _addEntry,
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDarkMode
                                ? [
                                    Colors.orange.shade400,
                                    Colors.deepOrange.shade700,
                                  ]
                                : [
                                    Colors.green.shade400,
                                    Colors.orange.shade400,
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          height: 50,
                          child: Text(
                            "Add Log",
                            style: TextStyle(
                              fontSize: 16,
                              color: isDarkMode
                                  ? Colors.white
                                  : Colors.brown.shade800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ...logs.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _glassContainer(
                  child: ListTile(
                    title: Text(
                      "${e['food']} - ${e['calories']} kcal",
                      style: TextStyle(
                        color: isDarkMode
                            ? Colors.white
                            : Colors.brown.shade800,
                      ),
                    ),
                    subtitle: Text(
                      "${e['date']} • Mood: ${e['mood']}",
                      style: TextStyle(
                        color: isDarkMode
                            ? Colors.white70
                            : Colors.brown.shade500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMoodTrackerTab() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text("Please log in to see mood tracker."));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('mealtrack')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: _glassContainer(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  "No mood data yet.",
                  style: TextStyle(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.8)
                        : Colors.brown.withOpacity(0.8),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final moodMap = {
          '😊 Happy': 5,
          '😐 Neutral': 3,
          '😔 Sad': 2,
          '😴 Tired': 1,
          '🤢 Sick': 0,
        };

        final entries = snapshot.data!.docs
            .map((doc) => doc.data() as Map<String, dynamic>)
            .toList();

        final spots = <FlSpot>[];
        for (int i = 0; i < entries.length; i++) {
          final moodValue = moodMap[entries[i]['mood']] ?? 0;
          spots.add(FlSpot(i.toDouble(), moodValue.toDouble()));
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: _glassContainer(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Mood Over Time",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.9)
                          : Colors.brown.shade800.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: LineChart(
                      LineChartData(
                        backgroundColor: Colors.transparent,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: isDarkMode
                                ? Colors.white.withOpacity(0.1)
                                : Colors.brown.withOpacity(0.1),
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                final moodLabel = moodMap.entries
                                    .firstWhere(
                                      (e) => e.value.toDouble() == value,
                                      orElse: () => const MapEntry('', 0),
                                    )
                                    .key;
                                return Text(
                                  moodLabel.isEmpty
                                      ? ''
                                      : moodLabel.split(' ')[0],
                                  style: TextStyle(
                                    color: isDarkMode
                                        ? Colors.white70
                                        : Colors.brown.shade500,
                                    fontSize: 12,
                                  ),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() >= 0 &&
                                    value.toInt() < entries.length) {
                                  final dateStr =
                                      entries[value.toInt()]['date'] ?? '';
                                  final shortDate = dateStr.split(',').first;
                                  return Text(
                                    shortDate,
                                    style: TextStyle(
                                      color: isDarkMode
                                          ? Colors.white70
                                          : Colors.brown.shade500,
                                      fontSize: 10,
                                    ),
                                  );
                                }
                                return const Text('');
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(
                            color: isDarkMode
                                ? Colors.white.withOpacity(0.3)
                                : Colors.brown.withOpacity(0.3),
                          ),
                        ),
                        minX: 0,
                        maxX: (spots.length - 1).toDouble(),
                        minY: 0,
                        maxY: 5,
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            gradient: LinearGradient(
                              colors: isDarkMode
                                  ? [Colors.orangeAccent, Colors.greenAccent]
                                  : [Colors.orange, Colors.green],
                            ),
                            barWidth: 4,
                            isStrokeCapRound: true,
                            dotData: FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: isDarkMode
                                    ? [
                                        Colors.orangeAccent.withOpacity(0.3),
                                        Colors.greenAccent.withOpacity(0.1),
                                      ]
                                    : [
                                        Colors.orange.withOpacity(0.3),
                                        Colors.green.withOpacity(0.1),
                                      ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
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
        );
      },
    );
  }

  //   Widget _buildFoodLogsTab() {
  //     final user = FirebaseAuth.instance.currentUser;
  //   if (user == null) {
  //     return Center(child: Text("Please log in to see food logs."));
  //   }

  //       return StreamBuilder<DocumentSnapshot>(
  //     stream: FirebaseFirestore.instance
  //         .collection('users')
  //         .doc(user.uid)
  //         .snapshots(),
  //     builder: (context, userSnapshot) {
  //       if (userSnapshot.connectionState == ConnectionState.waiting) {
  //         return const Center(child: CircularProgressIndicator());
  //       }

  //       // Fetch latest mood from checkins collection
  //       FirebaseFirestore.instance
  //           .collection('users')
  //           .doc(user.uid)
  //           .collection('checkins')
  //           .orderBy('timestamp', descending: true)
  //           .limit(1)
  //           .get()
  //           .then((snapshot) {
  //         if (snapshot.docs.isNotEmpty) {
  //           final latestMood = snapshot.docs.first.data()['mood'] ?? '😊 Happy';
  //           if (_selectedMood != latestMood) {
  //             setState(() => _selectedMood = latestMood);
  //           }
  //         }
  //       });

  //       return StreamBuilder<QuerySnapshot>(
  //         stream: FirebaseFirestore.instance
  //             .collection('users')
  //             .doc(user.uid)
  //             .collection('mealtrack')
  //             .orderBy('timestamp', descending: true)
  //             .snapshots(),
  //         builder: (context, logsSnapshot) {
  //           if (logsSnapshot.connectionState == ConnectionState.waiting) {
  //             return const Center(child: CircularProgressIndicator());
  //           }

  //       final logs = logsSnapshot.hasData
  //               ? logsSnapshot.data!.docs
  //                   .map((doc) => doc.data() as Map<String, dynamic>)
  //                   .toList()
  //               : [];

  //           setState(() {
  //             _entries = logs; // This updates Mood tab
  //           });

  //      return ListView(
  //       padding: const EdgeInsets.all(16),
  //       children: [
  //         _glassContainer(
  //           child: Padding(
  //             padding: const EdgeInsets.all(16),
  //             child: Column(
  //               children: [
  //                 TextField(
  //                   controller: _foodController,
  //                    decoration: _inputDecoration(
  //                     "What did you eat?",
  //                     Icons.fastfood,
  //                   ),
  //                   onSubmitted: (value) async {
  //                     if (value.trim().isNotEmpty) {
  //                       int calories = await _getCaloriesFromAI(value.trim());
  //                                       setState(() {
  //                         _caloriesController.text = calories.toString();
  //                       });
  //                     }
  //                   },
  //                 ),
  //                 const SizedBox(height: 12),
  //                       TextField(
  //                         controller: _caloriesController,
  //                         keyboardType: TextInputType.number,
  //                         readOnly: true, // Now calories will be auto-filled
  //                         decoration: _inputDecoration(
  //                           "Calories (auto-filled)",
  //                           Icons.local_fire_department,
  //                         ),
  //                       ),
  //                const SizedBox(height: 12),
  //                DropdownButtonFormField<String>(
  //                 value: [
  //                   '😊 Happy',
  //                   '😐 Neutral',
  //                   '😔 Sad',
  //                   '😴 Tired',
  //                   '🤢 Sick',
  //                 ].contains(_selectedMood) ? _selectedMood : '😊 Happy',
  //                 items: [
  //                   '😊 Happy',
  //                   '😐 Neutral',
  //                   '😔 Sad',
  //                   '😴 Tired',
  //                   '🤢 Sick',
  //                 ].map((mood) => DropdownMenuItem(
  //                                 value: mood,
  //                                 child: Text(
  //                                   mood,
  //                                   style: TextStyle(
  //                                     color: isDarkMode
  //                                         ? Colors.white
  //                                         : Colors.brown.shade700,
  //                                   ),
  //                                 ),
  //                               ),
  //                             )
  //                             .toList(),
  //                         onChanged: (value) =>
  //                             setState(() => _selectedMood = value!),
  //                         decoration:
  //                             _inputDecoration("Mood", Icons.emoji_emotions),
  //                       ),
  //                       SizedBox(height: 16),
  //                       ElevatedButton(
  //                         style: ElevatedButton.styleFrom(
  //                           padding: const EdgeInsets.symmetric(vertical: 14),
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(30),
  //                           ),
  //                           backgroundColor: Colors.transparent,
  //                           shadowColor: Colors.transparent,
  //                         ),
  //                         onPressed: _addEntry,
  //                         child: Ink(
  //                           decoration: BoxDecoration(
  //                             gradient: LinearGradient(
  //                               colors: isDarkMode
  //                                   ? [
  //                                       Colors.orange.shade400,
  //                                       Colors.deepOrange.shade700,
  //                                     ]
  //                                   : [
  //                                       Colors.green.shade400,
  //                                       Colors.orange.shade400
  //                                     ],
  //                             ),
  //                             borderRadius: BorderRadius.circular(30),
  //                           ),
  //                           child: Container(
  //                             alignment: Alignment.center,
  //                             height: 50,
  //                             child: Text(
  //                               "Add Log",
  //                               style: TextStyle(
  //                                 fontSize: 16,
  //                                 color: isDarkMode
  //                                     ? Colors.white
  //                                     : Colors.brown.shade800,
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //               const SizedBox(height: 20),
  //               ...logs.map(
  //                 (e) => Padding(
  //                   padding: const EdgeInsets.only(bottom: 12),
  //                   child: _glassContainer(
  //                     child: ListTile(
  //                       title: Text(
  //                         "${e['food']} - ${e['calories']} kcal",
  //                         style: TextStyle(
  //                           color: isDarkMode
  //                               ? Colors.white
  //                               : Colors.brown.shade800,
  //                         ),
  //                       ),
  //                       subtitle: Text(
  //                         "${e['date']} • Mood: ${e['mood']}",
  //                         style: TextStyle(
  //                           color: isDarkMode
  //                               ? Colors.white70
  //                               : Colors.brown.shade500,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  //   Widget _buildMoodTrackerTab() {
  //     if (_entries.isEmpty) {
  //       return Center(
  //         child: _glassContainer(
  //           child: Padding(
  //             padding: const EdgeInsets.all(24),
  //             child: Text(
  //               "No mood data yet.",
  //               style: TextStyle(
  //                 color: isDarkMode
  //                     ? Colors.white.withOpacity(0.8)
  //                     : Colors.brown.withOpacity(0.8),
  //                 fontSize: 18,
  //                 fontWeight: FontWeight.w600,
  //               ),
  //               textAlign: TextAlign.center,
  //             ),
  //           ),
  //         ),
  //       );
  //     }

  //     final moodMap = {
  //       '😊 Happy': 5,
  //       '😐 Neutral': 3,
  //       '😔 Sad': 2,
  //       '😴 Tired': 1,
  //       '🤢 Sick': 0,
  //     };

  //     final spots = <FlSpot>[];
  //     for (int i = 0; i < _entries.length; i++) {
  //       final moodValue = moodMap[_entries[i]['mood']] ?? 0;
  //       spots.add(FlSpot(i.toDouble(), moodValue.toDouble()));
  //     }

  //     return Padding(
  //       padding: const EdgeInsets.all(16),
  //       child: _glassContainer(
  //         child: Padding(
  //           padding: const EdgeInsets.all(16),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.stretch,
  //             children: [
  //               Text(
  //                 "Mood Over Time",
  //                 style: TextStyle(
  //                   fontSize: 20,
  //                   fontWeight: FontWeight.bold,
  //                   color: isDarkMode
  //                       ? Colors.white.withOpacity(0.9)
  //                       : Colors.brown.shade800.withOpacity(0.9),
  //                 ),
  //                 textAlign: TextAlign.center,
  //               ),
  //               const SizedBox(height: 16),
  //               Expanded(
  //                 child: LineChart(
  //                   LineChartData(
  //                     backgroundColor: Colors.transparent,
  //                     gridData: FlGridData(
  //                       show: true,
  //                       drawVerticalLine: false,
  //                       getDrawingHorizontalLine: (value) => FlLine(
  //                         color: isDarkMode
  //                             ? Colors.white.withOpacity(0.1)
  //                             : Colors.brown.withOpacity(0.1),
  //                         strokeWidth: 1,
  //                       ),
  //                     ),
  //                     titlesData: FlTitlesData(
  //                       leftTitles: AxisTitles(
  //                         sideTitles: SideTitles(
  //                           showTitles: true,
  //                           reservedSize: 40,
  //                           getTitlesWidget: (value, meta) {
  //                             final moodLabel = moodMap.entries
  //                                 .firstWhere(
  //                                   (e) => e.value.toDouble() == value,
  //                                   orElse: () => const MapEntry('', 0),
  //                                 )
  //                                 .key;
  //                             return Text(
  //                               moodLabel.isEmpty ? '' : moodLabel.split(' ')[0],
  //                               style: TextStyle(
  //                                 color: isDarkMode
  //                                     ? Colors.white70
  //                                     : Colors.brown.shade500,
  //                                 fontSize: 12,
  //                               ),
  //                             );
  //                           },
  //                         ),
  //                       ),
  //                       bottomTitles: AxisTitles(
  //                         sideTitles: SideTitles(
  //                           showTitles: true,
  //                           reservedSize: 30,
  //                           getTitlesWidget: (value, meta) {
  //                             if (value.toInt() >= 0 &&
  //                                 value.toInt() < _entries.length) {
  //                               final dateStr =
  //                                   _entries[value.toInt()]['date'] ?? '';
  //                               // Shorten the date for x-axis
  //                               final shortDate = dateStr.split(',').first;
  //                               return Text(
  //                                 shortDate,
  //                                 style: TextStyle(
  //                                   color: isDarkMode
  //                                       ? Colors.white70
  //                                       : Colors.brown.shade500,
  //                                   fontSize: 10,
  //                                 ),
  //                               );
  //                             }
  //                             return const Text('');
  //                           },
  //                         ),
  //                       ),
  //                     ),
  //                     borderData: FlBorderData(
  //                       show: true,
  //                       border: Border.all(
  //                         color: isDarkMode
  //                             ? Colors.white.withOpacity(0.3)
  //                             : Colors.brown.withOpacity(0.3),
  //                       ),
  //                     ),
  //                     minX: 0,
  //                     maxX: (spots.length - 1).toDouble(),
  //                     minY: 0,
  //                     maxY: 5,
  //                     lineBarsData: [
  //                       LineChartBarData(
  //                         spots: spots,
  //                         isCurved: true,
  //                         gradient: LinearGradient(
  //                           colors: isDarkMode
  //                               ? [Colors.orangeAccent, Colors.greenAccent]
  //                               : [Colors.orange, Colors.green],
  //                         ),
  //                         barWidth: 4,
  //                         isStrokeCapRound: true,
  //                         dotData: FlDotData(show: true),
  //                         belowBarData: BarAreaData(
  //                           show: true,
  //                           gradient: LinearGradient(
  //                             colors: isDarkMode
  //                                 ? [
  //                                     Colors.orangeAccent.withOpacity(0.3),
  //                                     Colors.greenAccent.withOpacity(0.1),
  //                                   ]
  //                                 : [
  //                                     Colors.orange.withOpacity(0.3),
  //                                     Colors.green.withOpacity(0.1),
  //                                   ],
  //                             begin: Alignment.topCenter,
  //                             end: Alignment.bottomCenter,
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     );
  //   }

  Widget _buildTipsTab() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_tips.isEmpty) {
      return Center(
        child: _glassContainer(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              "No tips available.",
              style: TextStyle(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.85)
                    : Colors.brown.shade800.withOpacity(0.85),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _tips.length,
      itemBuilder: (context, index) {
        final tip = _tips[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _glassContainer(
            child: ListTile(
              leading: Text(
                tip['icon'] ?? '🍏',
                style: TextStyle(
                  fontSize: 28,
                  color: isDarkMode
                      ? Colors.orangeAccent
                      : Colors.green.shade700,
                ),
              ),
              title: Text(
                tip['title'] ?? 'Nutrition Tip',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.brown.shade800,
                ),
              ),
              subtitle: Text(
                tip['description'] ?? '',
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.brown.shade500,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class NutritionTipsPage extends StatefulWidget {
  const NutritionTipsPage({super.key});

  @override
  State<NutritionTipsPage> createState() => _NutritionTipsPageState();
}

class _NutritionTipsPageState extends State<NutritionTipsPage>
    with SingleTickerProviderStateMixin {
  bool isDarkMode = false;
  List<String> categories = [
    "All",
    "General",
    "Weight Loss",
    "Muscle Gain",
    "Heart Health",
  ];
  String selectedCategory = "All";
  List<String> favoriteTips = [];

  List<Map<String, dynamic>> tips = [];
  bool isLoading = false;

  // Sample queries to fetch multiple tips
  final List<String> queries = [
    "oats and berries",
    "avocado",
    "spinach",
    "salmon",
    "quinoa",
  ];

  @override
  void initState() {
    super.initState();
    loadFavorites();
    _fetchRandomTipsFromAI();
  }

  Future<void> _fetchRandomTipsFromAI() async {
    setState(() {
      isLoading = true;
      selectedCategory = "All"; // ensure all tips are visible
    });

    const openRouterKey =
        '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';

    try {
      final prompt = """
Give me 5 short, friendly, and motivational healthy eating tips.
Each tip should be under 12 words.
Return them as a simple numbered list without extra text.
""";

      final aiResponse = await http.post(
        Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $openRouterKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "model": "openai/gpt-4o-mini",
          "messages": [
            {"role": "system", "content": "You are a helpful nutritionist."},
            {"role": "user", "content": prompt},
          ],
        }),
      );

      debugPrint("AI Status Code: ${aiResponse.statusCode}");
      debugPrint("AI Raw Response: ${aiResponse.body}");

      if (aiResponse.statusCode == 200) {
        final decoded = jsonDecode(aiResponse.body);
        final choice = decoded["choices"][0]["message"];

        // Handle string and list formats
        String content = "";
        if (choice["content"] is String) {
          content = choice["content"];
        } else if (choice["content"] is List) {
          content = choice["content"]
              .where((c) => c["type"] == "text")
              .map((c) => c["text"])
              .join("\n");
        }

        debugPrint("AI Extracted Content: $content");

        // Split and clean tips
        final tipLines = content
            .split(RegExp(r'\n|,'))
            .map((e) => e.replaceAll(RegExp(r'^\d+\.\s*'), '').trim())
            .where((e) => e.isNotEmpty)
            .toList();

        debugPrint("Parsed Tips: $tipLines");

        if (tipLines.isEmpty) {
          // No tips parsed
          setState(() {
            tips = [
              {
                'title': 'No Tips Found',
                'category': 'General',
                'dietician': 'System',
                'description': 'AI returned no valid tips. Try again.',
                'icon': "⚠️",
              },
            ];
          });
        } else {
          final fetchedTips = tipLines.map((t) {
            return {
              'title': 'Nutrition Tip',
              'category': 'General',
              'dietician': 'AI Nutritionist',
              'description': t,
              'icon': "🍏",
            };
          }).toList();

          setState(() {
            tips = fetchedTips;
          });
        }
      } else {
        // API error
        setState(() {
          tips = [
            {
              'title': 'Error',
              'category': 'General',
              'dietician': 'System',
              'description':
                  'AI error: ${aiResponse.statusCode} - ${aiResponse.body}',
              'icon': "⚠️",
            },
          ];
        });
      }
    } catch (e) {
      debugPrint("Error fetching AI tips: $e");
      setState(() {
        tips = [
          {
            'title': 'Error',
            'category': 'General',
            'dietician': 'System',
            'description': 'Failed to fetch tips: $e',
            'icon': "⚠️",
          },
        ];
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  // Future<String> _generateTipWithAI({
  //   required String query,
  //   required num calories,
  //   required num protein,
  //   required num fiber,
  // }) async {
  //   const openRouterKey = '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';

  //   final prompt = """
  // Generate a short, friendly nutrition tip for $query.
  // Nutrition data: $calories kcal, $protein g protein, $fiber g fiber.
  // Make it motivating and easy to understand.
  // """;

  //   final aiResponse = await http.post(
  //     Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
  //     headers: {
  //       'Authorization': 'Bearer $openRouterKey',
  //       'Content-Type': 'application/json',
  //     },
  //     body: jsonEncode({
  //       "model": "openai/gpt-4o-mini", // Or other OpenRouter model
  //       "messages": [
  //         {"role": "system", "content": "You are a helpful nutritionist."},
  //         {"role": "user", "content": prompt}
  //       ],
  //     }),
  //   );

  //   if (aiResponse.statusCode == 200) {
  //     final decoded = jsonDecode(aiResponse.body);
  //     return decoded["choices"][0]["message"]["content"] ?? "";
  //   } else {
  //     return "This is a nutritious choice for your meal!";
  //   }
  // }

  String _getIconForQuery(String query) {
    // Basic icon mapping
    final icons = {
      "oats and berries": "🥣",
      "avocado": "🥑",
      "spinach": "🥬",
      "salmon": "🐟",
      "quinoa": "🌾",
    };
    return icons[query.toLowerCase()] ?? "🍏";
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      favoriteTips = prefs.getStringList("favoriteTips") ?? [];
    });
  }

  Future<void> toggleFavorite(String title) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (favoriteTips.contains(title)) {
        favoriteTips.remove(title);
      } else {
        favoriteTips.add(title);
      }
    });
    await prefs.setStringList("favoriteTips", favoriteTips);
  }

  @override
  Widget build(BuildContext context) {
    final filteredTips = selectedCategory == "All"
        ? tips
        : tips.where((tip) => tip["category"] == selectedCategory).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          "Nutrition Tips",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.brown.shade800,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.white : Colors.brown.shade800,
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [
                    const Color(0xFF4E7D5A), // deep green
                    const Color(0xFFF8E1C4), // warm orange
                    const Color(0xFF6D4C41), // darker green
                  ]
                : [
                    const Color(0xFFFFF9F2),
                    const Color(0xFFF8E1C4), // warm orange
                    const Color(0xFF8B4513), // light green
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Category Filter pills
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final bool isSelected = category == selectedCategory;
                    return GestureDetector(
                      onTap: () => setState(() => selectedCategory = category),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? LinearGradient(
                                  colors: isDarkMode
                                      ? [
                                          Colors.orange.shade400,
                                          Colors.deepOrange.shade600,
                                        ]
                                      : [
                                          Colors.orange.shade300,
                                          Colors.deepOrange.shade400,
                                        ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: isSelected
                              ? null
                              : Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isSelected
                                ? Colors.orangeAccent
                                : Colors.white30,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.orangeAccent.withOpacity(0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : [],
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Tips List or Loading / No Tips
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredTips.isEmpty
                    ? Center(
                        child: Text(
                          "No tips available.",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    : Center(
                        child: _FadeTipsCarousel(
                          tips: filteredTips,
                          isDarkMode: isDarkMode,
                          favoriteTips: favoriteTips,
                          toggleFavorite: toggleFavorite,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipCard(Map<String, dynamic> tip, bool isFavorite) {
    // Emoji mapping based on category
    final Map<String, String> emojiMap = {
      "General": "🌱",
      "Weight Loss": "⚖️",
      "Muscle Gain": "💪",
      "Heart Health": "❤️",
      "Energy": "⚡",
      "Hydration": "💧",
    };

    String emoji = emojiMap[tip["category"]] ?? "🍏"; // fallback emoji

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDarkMode
              ? [
                  const Color(0xFF5A8F6C).withOpacity(0.9),
                  const Color(0xFFFFC778).withOpacity(0.75),
                ]
              : [
                  const Color(0xFFFFF3E0).withOpacity(0.9),
                  const Color(0xFFA5D6A7).withOpacity(0.7),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.4)
                : Colors.orange.shade200.withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji + Title Row
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tip["title"] ?? "Nutrition Tip",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: isDarkMode ? Colors.white : Colors.brown.shade800,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.redAccent : Colors.grey,
                  ),
                  onPressed: () => toggleFavorite(tip["title"]!),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Subtitle
            Text(
              "${tip['dietician']} • ${tip['category']}",
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.brown.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 10),
            // Description
            Text(
              tip["description"] ?? "",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isDarkMode ? Colors.white : Colors.brown.shade800,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FadeTipsCarousel extends StatefulWidget {
  final List<Map<String, dynamic>> tips;
  final bool isDarkMode;
  final List<String> favoriteTips;
  final Function(String) toggleFavorite;

  const _FadeTipsCarousel({
    required this.tips,
    required this.isDarkMode,
    required this.favoriteTips,
    required this.toggleFavorite,
  });

  @override
  State<_FadeTipsCarousel> createState() => _FadeTipsCarouselState();
}

class _FadeTipsCarouselState extends State<_FadeTipsCarousel>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(_controller);

    _controller.forward();

    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      _controller.reverse().then((value) {
        setState(() {
          currentIndex = (currentIndex + 1) % widget.tips.length;
        });
        _controller.forward();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tip = widget.tips[currentIndex];
    final isFavorite = widget.favoriteTips.contains(tip["title"]);

    return FadeTransition(
      opacity: _fadeAnim,
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.isDarkMode
              ? [
                const Color(0xFF5A8F6C).withOpacity(0.9),
                const Color(0xFFFFC778).withOpacity(0.75),
              ]
            : [
                const Color(0xFFFFF3E0).withOpacity(0.9),
                const Color(0xFFA5D6A7).withOpacity(0.7),
              ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: widget.isDarkMode
                    ? Colors.black.withOpacity(0.4)
                    : Colors.orange.shade200.withOpacity(0.35),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tip Title
              Text(
                tip["title"] ?? "Nutrition Tip",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: widget.isDarkMode
                      ? Colors.white
                      : Colors.brown.shade800,
                ),
              ),
              const SizedBox(height: 6),

              // Tip Description (directly visible, no dropdown)
              Text(
                tip["description"] ?? "",
                style: TextStyle(
                  fontSize: 14,
                  color: widget.isDarkMode
                      ? Colors.white70
                      : Colors.brown.shade800,
                ),
              ),

              const SizedBox(height: 8),

              // Favorite Button aligned right
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.redAccent : Colors.grey,
                  ),
                  onPressed: () => widget.toggleFavorite(tip["title"]!),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
