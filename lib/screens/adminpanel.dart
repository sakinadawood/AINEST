import 'dart:async';
import 'dart:ui';
import 'package:ainest/screens/signin_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminSplash extends StatefulWidget {
  const AdminSplash({super.key});

  @override
  State<AdminSplash> createState() => _AdminSplashState();
}

class _AdminSplashState extends State<AdminSplash>
    with SingleTickerProviderStateMixin {
  Timer? _floatingTimer;
  final List<Offset> _bubbleOffsets = [
    const Offset(40, 120),
    const Offset(180, 250),
    const Offset(280, 80),
    const Offset(100, 420),
    const Offset(320, 380),
    const Offset(220, 600),
  ];
  final List<bool> _floatUp = List.generate(6, (index) => true);
  late AnimationController _scaleController;

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Floating animation toggle
    _floatingTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < _floatUp.length; i++) {
          _floatUp[i] = !_floatUp[i];
        }
      });
    });

    // ⏳ Navigate to Admin Dashboard
    _navigationTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/dashboard');
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _floatingTimer?.cancel();
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFB6C1), // Light Pink
              Color(0xFFD1C4E9), // Lavender
              Color(0xFFB3E5FC), // Light Blue
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Floating Glass Bubbles
            ...List.generate(6, (index) {
              final offset = _bubbleOffsets[index];
              final double size = 70 + (index * 12);
              final double floatOffset = _floatUp[index] ? -18 : 18;

              return AnimatedPositioned(
                duration: const Duration(seconds: 2),
                curve: Curves.easeInOut,
                left: offset.dx,
                top: offset.dy + floatOffset,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(size),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08 + (index * 0.02)),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orangeAccent.withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            // Center Icon + Text
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: Tween(begin: 0.9, end: 1.1).animate(
                      CurvedAnimation(
                        parent: _scaleController,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            Colors.orangeAccent,
                            Colors.deepOrangeAccent
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.6),
                            blurRadius: 25,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Text(
                        "✨",
                        style: TextStyle(fontSize: 80),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        colors: [Colors.orangeAccent, Colors.redAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds);
                    },
                    child: Text(
                      "AINest",
                      style: GoogleFonts.poppins(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedOpacity(
                    opacity: 1,
                    duration: const Duration(seconds: 2),
                    child: Text(
                      "Your Personalized Life Companion",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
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
  }
}

/// Admin Layout with Sidebar
class AdminLayout extends StatelessWidget {
  final Widget child;
  const AdminLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final sidebarWidth = screenWidth < 600 ? 60.0 : 200.0;

    return PremiumStatusNotifier(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF232526), // Dark Charcoal
                Color(0xFF414345), // Gray Metallic
                Color(0xFFffb347), // Gold Accent
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Sidebar(width: sidebarWidth),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sidebar for AI App
class Sidebar extends StatefulWidget {
  final double width;
  const Sidebar({super.key, required this.width});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  bool _mindspaceExpanded = false;
  bool _flowzoneExpanded = false;
  bool _artExpanded = false;
  bool _growhubExpanded = false;
  bool _eatrightExpanded = false;
  bool _circleExpanded = false;
  final bool _guidedMeditationExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool showLabel = MediaQuery.of(context).size.width > 600;
    final String currentRoute = ModalRoute.of(context)?.settings.name ?? '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          margin: const EdgeInsets.only(top: 25, left: 5, bottom: 25),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          width: widget.width,
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: SingleChildScrollView(
            // ✅ scroll support
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                /// Logo / Icon
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Color.fromARGB(123, 63, 63, 63),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.admin_panel_settings,
                        size: 30, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 25),

                /// Dashboard
                _SidebarItem(
                  icon: Icons.dashboard,
                  label: showLabel ? 'Dashboard' : null,
                  route: '/dashboard',
                  currentRoute: currentRoute,
                ),
                _SidebarItem(
                  icon: Icons.people_alt,
                  label: showLabel ? 'Users' : null,
                  route: '/users',
                  currentRoute: currentRoute,
                ),

                /// 🔽 MindSpace Dropdown (Responsive)
                if (showLabel) ...[
                  // Desktop / Tablet
                  ExpansionTile(
                    leading: Icon(Icons.mood,
                        color:
                            _mindspaceExpanded ? Colors.amber : Colors.white),
                    title: Text("MindSpace",
                        style: TextStyle(
                            color: _mindspaceExpanded
                                ? Colors.amber
                                : Colors.white)),
                    trailing: Icon(
                      _mindspaceExpanded
                          ? Icons.expand_less
                          : Icons.expand_more,
                      color: Colors.white,
                    ),
                    children: [
                      // _SidebarItem(
                      //     icon: Icons.mood,
                      //     label: "MindSpace",
                      //     route: '',
                      //     currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.track_changes,
                          label: "Mood Tracker",
                          route: '/mindspace/moodtracker',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.book,
                          label: "Journaling",
                          route: '/mindspace/journaling',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.alarm,
                          label: "Emotional Reset",
                          route: '/mindspace/emotionalReset',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.music_note,
                          label: "Ambient Sounds",
                          route: '/mindspace/ambientSounds',
                          currentRoute: currentRoute),
                      ExpansionTile(
                        leading: Icon(Icons.self_improvement,
                            color: _guidedMeditationExpanded
                                ? Colors.amber
                                : Colors.white),
                        title: const Text("Guided Meditations",
                            style: TextStyle(color: Colors.white)),
                        children: [
                          _SidebarItem(
                              icon: Icons.wb_sunny,
                              label: "All Meditations",
                              route: '/mindspace/meditations/allmeditations',
                              currentRoute: currentRoute),
                          // _SidebarItem(
                          //     icon: Icons.spa,
                          //     label: "Stress Relief",
                          //     route: '/mindspace/meditations/stress',
                          //     currentRoute: currentRoute),
                          // _SidebarItem(
                          //     icon: Icons.favorite,
                          //     label: "Gratitude Flow",
                          //     route: '/mindspace/meditations/gratitude',
                          //     currentRoute: currentRoute),
                          // _SidebarItem(
                          //     icon: Icons.nightlight_round,
                          //     label: "Nighttime Serenity",
                          //     route: '/mindspace/meditations/night',
                          //     currentRoute: currentRoute),
                        ],
                      ),
                    ],
                    onExpansionChanged: (expanded) {
                      setState(() => _mindspaceExpanded = expanded);
                    },
                  ),
                ] else ...[
                  // ✅ Mobile / Compact Mode → Show Popup Menu
                  IconButton(
                    icon: Icon(Icons.mood,
                        color:
                            _mindspaceExpanded ? Colors.amber : Colors.white),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true, // ✅ allow full screen scroll
                        backgroundColor: Colors.black87,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (_) => SafeArea(
                          child: DraggableScrollableSheet(
                            expand: false,
                            initialChildSize:
                                0.6, // default height (60% screen)
                            minChildSize: 0.4,
                            maxChildSize: 0.95, // max height
                            builder: (context, scrollController) {
                              return SingleChildScrollView(
                                controller: scrollController,
                                child: Column(
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.mood,
                                          color: Colors.white),
                                      title: const Text("MindSpace",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context,
                                              '/mindspace/mindspace_admin'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.track_changes,
                                          color: Colors.white),
                                      title: const Text("Mood Tracker",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context,
                                              '/mindspace/moodtracker'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.book,
                                          color: Colors.white),
                                      title: const Text("Journaling",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/mindspace/journaling'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.alarm,
                                          color: Colors.white),
                                      title: const Text("Emotional Reset",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context,
                                              '/mindspace/emotionalReset'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.music_note,
                                          color: Colors.white),
                                      title: const Text("Ambient Sounds",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context,
                                              '/mindspace/ambientSounds'),
                                    ),
                                    ExpansionTile(
                                      leading: const Icon(
                                          Icons.self_improvement,
                                          color: Colors.white),
                                      title: const Text("Guided Meditations",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      children: [
                                        ListTile(
                                          leading: const Icon(Icons.wb_sunny,
                                              color: Colors.white),
                                          title: const Text("Morning Calm",
                                              style: TextStyle(
                                                  color: Colors.white)),
                                          onTap: () =>
                                              Navigator.pushReplacementNamed(
                                                  context,
                                                  '/mindspace/meditations/morning'),
                                        ),
                                        // ListTile(
                                        //   leading: const Icon(Icons.spa,
                                        //       color: Colors.white),
                                        //   title: const Text("Stress Relief",
                                        //       style: TextStyle(
                                        //           color: Colors.white)),
                                        //   onTap: () =>
                                        //       Navigator.pushReplacementNamed(
                                        //           context,
                                        //           '/mindspace/meditations/stress'),
                                        // ),
                                        // ListTile(
                                        //   leading: const Icon(Icons.favorite,
                                        //       color: Colors.white),
                                        //   title: const Text("Gratitude Flow",
                                        //       style: TextStyle(
                                        //           color: Colors.white)),
                                        //   onTap: () =>
                                        //       Navigator.pushReplacementNamed(
                                        //           context,
                                        //           '/mindspace/meditations/gratitude'),
                                        // ),
                                        // ListTile(
                                        //   leading: const Icon(
                                        //       Icons.nightlight_round,
                                        //       color: Colors.white),
                                        //   title: const Text(
                                        //       "Nighttime Serenity",
                                        //       style: TextStyle(
                                        //           color: Colors.white)),
                                        //   onTap: () =>
                                        //       Navigator.pushReplacementNamed(
                                        //           context,
                                        //           '/mindspace/meditations/night'),
                                        // ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],

                /// 🔽 FlowZone Dropdown (Responsive)
                if (showLabel) ...[
                  // Desktop / Tablet
                  ExpansionTile(
                    leading: Icon(Icons.timer,
                        color: _flowzoneExpanded ? Colors.amber : Colors.white),
                    title: Text("FlowZone",
                        style: TextStyle(
                            color: _flowzoneExpanded
                                ? Colors.amber
                                : Colors.white)),
                    trailing: Icon(
                      _flowzoneExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white,
                    ),
                    children: [
                      _SidebarItem(
                          icon: Icons.task_alt,
                          label: "Smart To-Do",
                          route: '/flowzone/todo',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.timer,
                          label: "Pomodoro Timer",
                          route: '/flowzone/pomo',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.lightbulb,
                          label: "AI Tips",
                          route: '/flowzone/tips',
                          currentRoute: currentRoute),
                    ],
                    onExpansionChanged: (expanded) {
                      setState(() => _flowzoneExpanded = expanded);
                    },
                  ),
                ] else ...[
                  // ✅ Mobile / Compact Mode → Show Popup Menu
                  IconButton(
                    icon: Icon(Icons.timer,
                        color: _flowzoneExpanded ? Colors.amber : Colors.white),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true, // ✅ allow full screen scroll
                        backgroundColor: Colors.black87,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (_) => SafeArea(
                          child: DraggableScrollableSheet(
                            expand: false,
                            initialChildSize:
                                0.6, // default height (60% screen)
                            minChildSize: 0.4,
                            maxChildSize: 0.95, // max height
                            builder: (context, scrollController) {
                              return SingleChildScrollView(
                                controller: scrollController,
                                child: Column(
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.task_alt,
                                          color: Colors.white),
                                      title: const Text("Smart To-Do",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/flowzone/todo'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.timer,
                                          color: Colors.white),
                                      title: const Text("Pomodoro Timer",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/flowzone/pomo'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.lightbulb,
                                          color: Colors.white),
                                      title: const Text("AI Tips",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/flowzone/tips'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],

                /// 🔽 Art Dropdown (Responsive)
                if (showLabel) ...[
                  // Desktop / Tablet
                  ExpansionTile(
                    leading: Icon(Icons.brush,
                        color: _artExpanded ? Colors.amber : Colors.white),
                    title: Text("Art",
                        style: TextStyle(
                            color: _artExpanded ? Colors.amber : Colors.white)),
                    trailing: Icon(
                      _artExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white,
                    ),
                    children: [
                      _SidebarItem(
                          icon: Icons.photo,
                          label: "Gallery",
                          route: '/art/gallery',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.palette,
                          label: "Mood to Art",
                          route: '/art/moodtoart',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.lightbulb,
                          label: "Art Tutorials",
                          route: '/art/artideas',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.video_call,
                          label: "Art Tutorials",
                          route: '/art/arttutorial',
                          currentRoute: currentRoute),
                    ],
                    onExpansionChanged: (expanded) {
                      setState(() => _artExpanded = expanded);
                    },
                  ),
                ] else ...[
                  // ✅ Mobile / Compact Mode → Show Popup Menu
                  IconButton(
                    icon: Icon(Icons.brush,
                        color: _artExpanded ? Colors.amber : Colors.white),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.black87,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (_) => SafeArea(
                          child: DraggableScrollableSheet(
                            expand: false,
                            initialChildSize: 0.5,
                            minChildSize: 0.4,
                            maxChildSize: 0.95,
                            builder: (context, scrollController) {
                              return SingleChildScrollView(
                                controller: scrollController,
                                child: Column(
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.photo,
                                          color: Colors.white),
                                      title: const Text("Gallery",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/art/gallery'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.palette,
                                          color: Colors.white),
                                      title: const Text("Mood to Art",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/art/moodtoart'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.video_call,
                                          color: Colors.white),
                                      title: const Text("Art Tutorials",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/art/arttutorial'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.lightbulb,
                                          color: Colors.white),
                                      title: const Text("Art Ideas",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/art/artideas'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],

                /// 🔽 GrowHub Dropdown (Responsive)
                if (showLabel) ...[
                  // Desktop / Tablet
                  ExpansionTile(
                    leading: Icon(Icons.school,
                        color: _growhubExpanded ? Colors.amber : Colors.white),
                    title: Text("GrowHub",
                        style: TextStyle(
                            color: _growhubExpanded
                                ? Colors.amber
                                : Colors.white)),
                    trailing: Icon(
                      _growhubExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white,
                    ),
                    children: [
                      _SidebarItem(
                          icon: Icons.flash_on,
                          label: "5-Min AI Learning",
                          route: '/growhub/fivemin',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.bar_chart,
                          label: "Progress Tracker",
                          route: '/growhub/progress',
                          currentRoute: currentRoute),
                      _SidebarItem(
                          icon: Icons.flag,
                          label: "Daily Challenge",
                          route: '/growhub/challenge',
                          currentRoute: currentRoute),
                    ],
                    onExpansionChanged: (expanded) {
                      setState(() => _growhubExpanded = expanded);
                    },
                  ),
                ] else ...[
                  // ✅ Mobile / Compact Mode → Show Popup Menu
                  IconButton(
                    icon: Icon(Icons.school,
                        color: _growhubExpanded ? Colors.amber : Colors.white),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.black87,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (_) => SafeArea(
                          child: DraggableScrollableSheet(
                            expand: false,
                            initialChildSize: 0.5,
                            minChildSize: 0.4,
                            maxChildSize: 0.95,
                            builder: (context, scrollController) {
                              return SingleChildScrollView(
                                controller: scrollController,
                                child: Column(
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.flash_on,
                                          color: Colors.white),
                                      title: const Text("5-Min AI Learning",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/growhub/fivemin'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.bar_chart,
                                          color: Colors.white),
                                      title: const Text("Progress Tracker",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/growhub/progress'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.flag,
                                          color: Colors.white),
                                      title: const Text("Daily Challenge",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/growhub/challenge'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],

                /// 🔽 EatRight Dropdown (Responsive)
                if (showLabel) ...[
                  // Desktop / Tablet
                  ExpansionTile(
                    leading: Icon(Icons.restaurant_menu,
                        color: _eatrightExpanded ? Colors.amber : Colors.white),
                    title: Text("EatRight",
                        style: TextStyle(
                            color: _eatrightExpanded
                                ? Colors.amber
                                : Colors.white)),
                    trailing: Icon(
                      _eatrightExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white,
                    ),
                    children: [
                      _SidebarItem(
                        icon: Icons.calendar_today,
                        label: "Meal Planner",
                        route: '/eatright/mealplanner',
                        currentRoute: currentRoute,
                      ),
                      _SidebarItem(
                        icon: Icons.shopping_cart,
                        label: "Grocery List",
                        route: '/eatright/grocerylist',
                        currentRoute: currentRoute,
                      ),
                      _SidebarItem(
                        icon: Icons.fastfood,
                        label: "Track Food & Mood",
                        route: '/eatright/trackfoodmood',
                        currentRoute: currentRoute,
                      ),
                      _SidebarItem(
                        icon: Icons.lightbulb,
                        label: "Nutrition Tips",
                        route: '/eatright/nutri_tips',
                        currentRoute: currentRoute,
                      ),
                    ],
                    onExpansionChanged: (expanded) {
                      setState(() => _eatrightExpanded = expanded);
                    },
                  ),
                ] else ...[
                  // ✅ Mobile / Compact Mode → BottomSheet
                  IconButton(
                    icon: Icon(Icons.restaurant_menu,
                        color: _eatrightExpanded ? Colors.amber : Colors.white),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.black87,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (_) => SafeArea(
                          child: DraggableScrollableSheet(
                            expand: false,
                            initialChildSize: 0.6,
                            minChildSize: 0.4,
                            maxChildSize: 0.95,
                            builder: (context, scrollController) {
                              return SingleChildScrollView(
                                controller: scrollController,
                                child: Column(
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.calendar_today,
                                          color: Colors.white),
                                      title: const Text("Meal Planner",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/eatright/mealplanner'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.shopping_cart,
                                          color: Colors.white),
                                      title: const Text("Grocery List",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/eatright/grocerylist'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.fastfood,
                                          color: Colors.white),
                                      title: const Text("Track Food & Mood",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context,
                                              '/eatright/trackfoodmood'),
                                    ),
                                    ListTile(
                                      leading: Icon(Icons.lightbulb,
                                          color: Colors.white),
                                      title: const Text("Nutrition Tips",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/eatright/nutri_tips'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],

                /// 🔽 Circle Dropdown (Responsive)
                if (showLabel) ...[
                  // Desktop / Tablet
                  ExpansionTile(
                    leading: Icon(Icons.group,
                        color: _circleExpanded ? Colors.amber : Colors.white),
                    title: Text("Circle",
                        style: TextStyle(
                            color:
                                _circleExpanded ? Colors.amber : Colors.white)),
                    trailing: Icon(
                      _circleExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white,
                    ),
                    children: [
                      _SidebarItem(
                        icon: Icons.group_add,
                        label: "Join Circle",
                        route: '/circle/joincircle',
                        currentRoute: currentRoute,
                      ),
                      _SidebarItem(
                        icon: Icons.forum,
                        label: "Anonymous Chatroom",
                        route: '/circle/anonymouschatroom',
                        currentRoute: currentRoute,
                      ),
                      _SidebarItem(
                        icon: Icons.person,
                        label: "Buddy Profile",
                        route: '/circle/buddyprofile',
                        currentRoute: currentRoute,
                      ),
                      _SidebarItem(
                        icon: Icons.wallpaper,
                        label: "Mood Wall",
                        route: '/circle/moodwall',
                        currentRoute: currentRoute,
                      ),
                    ],
                    onExpansionChanged: (expanded) {
                      setState(() => _circleExpanded = expanded);
                    },
                  ),
                ] else ...[
                  // ✅ Mobile / Compact Mode → BottomSheet
                  IconButton(
                    icon: Icon(Icons.group,
                        color: _circleExpanded ? Colors.amber : Colors.white),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.black87,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (_) => SafeArea(
                          child: DraggableScrollableSheet(
                            expand: false,
                            initialChildSize: 0.6,
                            minChildSize: 0.4,
                            maxChildSize: 0.95,
                            builder: (context, scrollController) {
                              return SingleChildScrollView(
                                controller: scrollController,
                                child: Column(
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.group_add,
                                          color: Colors.white),
                                      title: const Text("Join Circle",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/circle/joincircle'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.forum,
                                          color: Colors.white),
                                      title: const Text("Anonymous Chatroom",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context,
                                              '/circle/anonymouschatroom'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.person,
                                          color: Colors.white),
                                      title: const Text("Buddy Profile",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/circle/buddyprofile'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.wallpaper,
                                          color: Colors.white),
                                      title: const Text("Mood Wall",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onTap: () =>
                                          Navigator.pushReplacementNamed(
                                              context, '/circle/moodwall'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],

                /// Feedback & Premium
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('feedback')
                      .where('seen', isEqualTo: false)
                      .snapshots(),
                  builder: (context, snapshot) {
                    bool hasNewFeedback =
                        snapshot.hasData && snapshot.data!.docs.isNotEmpty;

                    return _SidebarItem(
                      icon: Icons.feedback,
                      label: showLabel ? 'Feedback' : null,
                      route: '/adminfeedback',
                      currentRoute: currentRoute,
                      showDot: hasNewFeedback,
                    );
                  },
                ),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('premiumRequests')
                      .where('seen', isEqualTo: false)
                      .snapshots(),
                  builder: (context, snapshot) {
                    bool hasNewPremium =
                        snapshot.hasData && snapshot.data!.docs.isNotEmpty;

                    return _SidebarItem(
                      icon: Icons.workspace_premium,
                      label: showLabel ? 'Premium Requests' : null,
                      route: '/premium',
                      currentRoute: currentRoute,
                      showDot: hasNewPremium,
                    );
                  },
                ),

                const SizedBox(height: 30),

                /// Logout
                _SidebarItem(
                  icon: Icons.logout,
                  label: showLabel ? 'Logout' : null,
                  route: '',
                  currentRoute: currentRoute,
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushReplacementNamed(context, '/signin');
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

/// ✅ Sidebar Item (works for compact + expanded)
class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String? label;
  final String route;
  final String currentRoute;
  final VoidCallback? onTap;
  final bool showDot;

  const _SidebarItem({
    required this.icon,
    this.label,
    required this.route,
    required this.currentRoute,
    this.onTap,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = currentRoute == route;

    // ✅ Dot Badge Widget
    Widget iconWithDot = Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, color: isActive ? Colors.amber : Colors.white),
        if (showDot)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );

    // ✅ Compact (icon only)
    if (label == null) {
      return IconButton(
        onPressed: onTap ??
            () {
              if (route.isNotEmpty) {
                Navigator.pushReplacementNamed(context, route);
              }
            },
        icon: Icon(icon, color: isActive ? Colors.amber : Colors.white),
        tooltip: route,
      );
    }

    // ✅ Expanded (icon + text)
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: ListTile(
        onTap: onTap ??
            () {
              if (route.isNotEmpty) {
                Navigator.pushReplacementNamed(context, route);
              }
            },
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        tileColor: isActive ? Colors.white12 : Colors.transparent,
        leading: Icon(icon, color: isActive ? Colors.amber : Colors.white),
        title: Text(
          label!,
          style: TextStyle(
            color: isActive ? Colors.amber : Colors.white,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        hoverColor: Colors.white10,
      ),
    );
  }
}

// ✅ Dashboard Content
// class DashboardContent extends StatelessWidget {
//   const DashboardContent({super.key});

//   Future<Map<String, dynamic>> fetchDashboardData() async {
//     final usersSnapshot =
//         await FirebaseFirestore.instance.collection('users').get();

//     int totalUsers = usersSnapshot.docs.length;
//     int today = 0;
//     int thisMonth = 0;
//     final now = DateTime.now();

//     // 🔹 username map
//     Map<String, String> uidToName = {};

//     for (var doc in usersSnapshot.docs) {
//       final data = doc.data();
//       uidToName[doc.id] =
//           data['username'] ?? data['name'] ?? doc.id; // fallback UID

//       DateTime? ts;
//       if (data.containsKey('createdAt')) {
//         final raw = data['createdAt'];
//         if (raw is Timestamp) {
//           ts = raw.toDate();
//         } else if (raw is String) {
//           ts = DateTime.tryParse(raw);
//         }
//       }

//       if (ts != null) {
//         if (ts.year == now.year && ts.month == now.month) {
//           thisMonth++;
//         }
//         if (ts.year == now.year && ts.month == now.month && ts.day == now.day) {
//           today++;
//         }
//       }
//     }

//     // 🔹 Mood engagement stats (count of moodEntries for each user)
//     Map<String, int> engagement = {};

//     for (var userDoc in usersSnapshot.docs) {
//       final uid = userDoc.id;
//       final moodEntries = await FirebaseFirestore.instance
//           .collection('users')
//           .doc(uid)
//           .collection('moodEntries')
//           .get();

//       // yaha uid ki jagah username store karenge
//       final username = uidToName[uid] ?? uid;
//       engagement[username] = moodEntries.docs.length;
//     }

//     return {
//       "totalUsers": totalUsers,
//       "today": today,
//       "thisMonth": thisMonth,
//       "engagement": engagement,
//     };
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF121212),
//       body: FutureBuilder<Map<String, dynamic>>(
//         future: fetchDashboardData(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (snapshot.hasError) {
//             return Center(
//               child: Text("Error: ${snapshot.error}",
//                   style: const TextStyle(color: Colors.red)),
//             );
//           }

//           if (!snapshot.hasData) {
//             return const Center(
//                 child: Text("No data found",
//                     style: TextStyle(color: Colors.white)));
//           }

//           final data = snapshot.data!;
//           final engagement = data["engagement"] as Map<String, int>;

//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // 🔍 Search bar
//                 TextField(
//                   decoration: InputDecoration(
//                     hintText: 'Search user, logs, or modules...',
//                     hintStyle: const TextStyle(color: Colors.white60),
//                     prefixIcon: const Icon(Icons.search, color: Colors.white70),
//                     filled: true,
//                     fillColor: Colors.white.withOpacity(0.08),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(30),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: const TextStyle(color: Colors.white),
//                 ),
//                 const SizedBox(height: 20),

//                 Text(
//                   'Admin Dashboard',
//                   style: GoogleFonts.poppins(
//                     fontSize: 26,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(height: 20),

//                 // ✅ Responsive Overview cards
//                 LayoutBuilder(
//                   builder: (context, constraints) {
//                     int crossAxisCount = constraints.maxWidth > 900
//                         ? 3
//                         : constraints.maxWidth > 600
//                             ? 2
//                             : 1;
//                     return GridView.count(
//                       crossAxisCount: crossAxisCount,
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       mainAxisSpacing: 16,
//                       crossAxisSpacing: 16,
//                       childAspectRatio: 1.5,
//                       children: [
//                         _DashboardCard(
//                           icon: Icons.people,
//                           title: 'Total Users',
//                           count: data["totalUsers"],
//                           gradient: [Colors.tealAccent, Colors.teal],
//                         ),
//                         _DashboardCard(
//                           icon: Icons.today,
//                           title: 'Today Active',
//                           count: data["today"],
//                           gradient: [Colors.deepPurpleAccent, Colors.purple],
//                         ),
//                         _DashboardCard(
//                           icon: Icons.calendar_month,
//                           title: 'This Month',
//                           count: data["thisMonth"],
//                           gradient: [Colors.orangeAccent, Colors.deepOrange],
//                         ),
//                       ],
//                     );
//                   },
//                 ),

//                 const SizedBox(height: 30),

//                 // 📊 Engagement chart
//                 if (engagement.isNotEmpty)
//                   SizedBox(
//   height: 300,
//   child: SingleChildScrollView(
//     scrollDirection: Axis.horizontal,
//     child: SizedBox(
//       width: engagement.length * 60, // har bar ka approx width
//       child: BarChart(
//         BarChartData(
//           borderData: FlBorderData(show: false),
//           titlesData: FlTitlesData(
//             bottomTitles: AxisTitles(
//               sideTitles: SideTitles(
//                 showTitles: true,
//                 reservedSize: 50,
//                 getTitlesWidget: (value, meta) {
//                   final keys = engagement.keys.toList();
//                   if (value.toInt() >= keys.length) return const Text("");
//                   return RotatedBox(
//                     quarterTurns: 3, // 90° rotate
//                     child: Text(
//                       keys[value.toInt()],
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 10,
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             leftTitles:
//                 AxisTitles(sideTitles: SideTitles(showTitles: true)),
//             rightTitles:
//                 AxisTitles(sideTitles: SideTitles(showTitles: false)),
//             topTitles:
//                 AxisTitles(sideTitles: SideTitles(showTitles: false)),
//           ),
//           gridData: FlGridData(show: false),
//           barGroups: engagement.entries.map((e) {
//             final idx = engagement.keys.toList().indexOf(e.key);
//             return BarChartGroupData(
//               x: idx,
//               barRods: [
//                 BarChartRodData(
//                   toY: e.value.toDouble(),
//                   color: Colors.tealAccent,
//                   width: 20,
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//               ],
//             );
//           }).toList(),
//                       ),
//       ),
//     ),
//   ),
// )
//                 else
//                   const Center(
//                     child: Text(
//                       "No mood data available",
//                       style: TextStyle(color: Colors.white70),
//                     ),
//                   ),

//                 const SizedBox(height: 30),

//                 // ✅ Mood Chart (individual trend)
//                 const MoodTrendChart(uid: "testUserUID"),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// /// ✅ Dashboard Card
// class _DashboardCard extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final int count;
//   final List<Color> gradient;

//   const _DashboardCard({
//     required this.icon,
//     required this.title,
//     required this.count,
//     required this.gradient,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(colors: gradient),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(icon, size: 32, color: Colors.white),
//           const SizedBox(height: 10),
//           Text(title,
//               style: const TextStyle(color: Colors.white, fontSize: 14)),
//           Text("$count",
//               style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold)),
//         ],
//       ),
//     );
//   }
// }

// ✅ Dashboard Content
class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  Future<Map<String, dynamic>> fetchDashboardData() async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection('users').get();

    int totalUsers = usersSnapshot.docs.length;
    int today = 0;
    int thisMonth = 0;
    final now = DateTime.now();

    // 🔹 username map
    Map<String, String> uidToName = {};

    for (var doc in usersSnapshot.docs) {
      final data = doc.data();
      uidToName[doc.id] =
          data['username'] ?? data['name'] ?? doc.id; // fallback UID

      DateTime? ts;
      if (data.containsKey('createdAt')) {
        final raw = data['createdAt'];
        if (raw is Timestamp) {
          ts = raw.toDate();
        } else if (raw is String) {
          ts = DateTime.tryParse(raw);
        }
      }

      if (ts != null) {
        if (ts.year == now.year && ts.month == now.month) {
          thisMonth++;
        }
        if (ts.year == now.year && ts.month == now.month && ts.day == now.day) {
          today++;
        }
      }
    }

    // 🔹 Mood engagement stats (count of moodEntries for each user)
    Map<String, int> engagement = {};

    for (var userDoc in usersSnapshot.docs) {
      final uid = userDoc.id;
      final moodEntries = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('moodEntries')
          .get();

      // yaha uid ki jagah username store karenge
      final username = uidToName[uid] ?? uid;
      engagement[username] = moodEntries.docs.length;
    }

    return {
      "totalUsers": totalUsers,
      "today": today,
      "thisMonth": thisMonth,
      "engagement": engagement,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),

      // ✅ Top AppBar with Settings icon
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "Dashboard",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              // ✅ Navigate to Dashboard Settings Page
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DashboardSettingsPage(),
                ),
              );
            },
          ),
        ],
      ),

      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchDashboardData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text("Error: ${snapshot.error}",
                  style: const TextStyle(color: Colors.red)),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
                child: Text("No data found",
                    style: TextStyle(color: Colors.white)));
          }

          final data = snapshot.data!;
          final engagement = data["engagement"] as Map<String, int>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔍 Search bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search user, logs, or modules...',
                    hintStyle: const TextStyle(color: Colors.white60),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 20),

                Text(
                  'Admin Dashboard',
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),

                // ✅ Responsive Overview cards
                LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = constraints.maxWidth > 900
                        ? 3
                        : constraints.maxWidth > 600
                            ? 2
                            : 1;
                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.5,
                      children: [
                        _DashboardCard(
                          icon: Icons.people,
                          title: 'Total Users',
                          count: data["totalUsers"],
                          gradient: [Colors.tealAccent, Colors.teal],
                        ),
                        _DashboardCard(
                          icon: Icons.today,
                          title: 'Today Active',
                          count: data["today"],
                          gradient: [Colors.deepPurpleAccent, Colors.purple],
                        ),
                        _DashboardCard(
                          icon: Icons.calendar_month,
                          title: 'This Month',
                          count: data["thisMonth"],
                          gradient: [Colors.orangeAccent, Colors.deepOrange],
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 30),

                // 📊 Engagement chart
                if (engagement.isNotEmpty)
                  SizedBox(
                    height: 300,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width:
                            engagement.length * 60, // har bar ka approx width
                        child: BarChart(
                          BarChartData(
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 50,
                                  getTitlesWidget: (value, meta) {
                                    final keys = engagement.keys.toList();
                                    if (value.toInt() >= keys.length) {
                                      return const Text("");
                                    }
                                    return RotatedBox(
                                      quarterTurns: 3, // 90° rotate
                                      child: Text(
                                        keys[value.toInt()],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: true)),
                              rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: FlGridData(show: false),
                            barGroups: engagement.entries.map((e) {
                              final idx =
                                  engagement.keys.toList().indexOf(e.key);
                              return BarChartGroupData(
                                x: idx,
                                barRods: [
                                  BarChartRodData(
                                    toY: e.value.toDouble(),
                                    color: Colors.tealAccent,
                                    width: 20,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const Center(
                    child: Text(
                      "No mood data available",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),

                const SizedBox(height: 30),

                // ✅ Mood Chart (individual trend)
                const MoodTrendChart(uid: "testUserUID"),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// ✅ Dashboard Card
class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;
  final List<Color> gradient;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.count,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradient),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: Colors.white),
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(color: Colors.white, fontSize: 14)),
          Text("$count",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

/// ✅ Modern Dashboard Settings Page with Firestore
class DashboardSettingsPage extends StatefulWidget {
  const DashboardSettingsPage({super.key});

  @override
  State<DashboardSettingsPage> createState() => _DashboardSettingsPageState();
}

class _DashboardSettingsPageState extends State<DashboardSettingsPage> {
  bool isDarkMode = true;
  final TextEditingController _nameController = TextEditingController();

  String profileImage =
      "https://cdn-icons-png.flaticon.com/512/3135/3135715.png"; // Default

  final String adminUid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  /// 🔹 Load user settings from Firestore
  Future<void> _loadUserData() async {
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(adminUid)
        .get();

    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        _nameController.text = data["username"] ?? "Admin User";
        profileImage = data["profileImage"] ??
            "https://cdn-icons-png.flaticon.com/512/3135/3135715.png";
        isDarkMode = data["isDarkMode"] ?? true;
      });
    }
  }

  /// 🔹 Save updates to Firestore
  Future<void> _saveSettings() async {
    await FirebaseFirestore.instance.collection("users").doc(adminUid).update({
      "username": _nameController.text,
      "profileImage": profileImage,
      "isDarkMode": isDarkMode,
      "updatedAt": DateTime.now(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Settings updated in Firestore!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDarkMode ? Colors.black : Colors.blue,
        elevation: 0,
        title: Text(
          "Dashboard Settings",
          style: TextStyle(color: isDarkMode ? Colors.white : Colors.white),
        ),
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.white : Colors.white,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 🔹 Profile Card
            Container(
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(profileImage),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _nameController.text,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      // ⚡ Future: Add image picker to update profile photo
                      setState(() {
                        profileImage =
                            "https://cdn-icons-png.flaticon.com/512/149/149071.png"; // Dummy new pic
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isDarkMode ? Colors.tealAccent : Colors.blue,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Change Photo"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 🔹 Theme Toggle
            SwitchListTile(
              value: isDarkMode,
              onChanged: (val) {
                setState(() {
                  isDarkMode = val;
                });
              },
              title: Text(
                "Dark Mode",
                style: TextStyle(
                  fontSize: 16,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              secondary: Icon(Icons.dark_mode,
                  color: isDarkMode ? Colors.white : Colors.black),
            ),

            const SizedBox(height: 20),

            // 🔹 Name Update
            TextField(
              controller: _nameController,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
              ),
              decoration: InputDecoration(
                labelText: "Change Name",
                labelStyle: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.black54,
                ),
                filled: true,
                fillColor: isDarkMode
                    ? Colors.white.withOpacity(0.08)
                    : Colors.grey.shade200,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // 🔹 Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save),
                label: const Text("Save Settings"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: isDarkMode ? Colors.tealAccent : Colors.blue,
                  foregroundColor: Colors.black,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ✅ Mood Trend Chart
class MoodTrendChart extends StatelessWidget {
  final String uid;
  const MoodTrendChart({super.key, required this.uid});

  Future<Map<String, dynamic>> _fetchMoodData() async {
    final snapshot = await FirebaseFirestore.instance
        .collectionGroup('moodEntries')
        .orderBy('timestamp', descending: false)
        .get();

    if (snapshot.docs.isEmpty) {
      return {"spots": <FlSpot>[], "labels": <String>[]};
    }

    List<FlSpot> spots = [];
    List<String> labels = [];

    // 👇 map emojis/labels to numeric values
    Map<String, double> moodScale = {
      "😢": 2,
      "😐": 5,
      "😊": 7,
      "😃": 9,
    };

    for (int i = 0; i < snapshot.docs.length; i++) {
      final doc = snapshot.docs[i];
      final emoji = doc['emoji'] ?? "";
      final label = doc['label'] ?? "";
      final timestamp = (doc['timestamp'] as Timestamp).toDate();

      double moodValue = 5; // default
      if (moodScale.containsKey(emoji)) {
        moodValue = moodScale[emoji]!;
      }

      spots.add(FlSpot(i.toDouble(), moodValue));
      labels.add("${timestamp.day}/${timestamp.month}");
    }

    return {"spots": spots, "labels": labels};
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _fetchMoodData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || (snapshot.data!["spots"] as List).isEmpty) {
          return const Center(
            child: Text("No mood data available",
                style: TextStyle(color: Colors.white70)),
          );
        }

        final spots = snapshot.data!["spots"] as List<FlSpot>;
        final labels = snapshot.data!["labels"] as List<String>;

        return Container(
          height: 220,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(16),
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: spots.length.toDouble() - 1,
              minY: 0,
              maxY: 10,
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      int idx = value.toInt();
                      return labels.asMap().containsKey(idx)
                          ? Text(
                              labels[idx],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                ),
                leftTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(show: false),
              lineBarsData: [
                LineChartBarData(
                  isCurved: true,
                  spots: spots,
                  gradient: const LinearGradient(
                      colors: [Colors.tealAccent, Colors.teal]),
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        Colors.tealAccent.withOpacity(0.2),
                        Colors.teal.withOpacity(0.1),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class UserEngagementChartBox extends StatelessWidget {
  const UserEngagementChartBox({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users') // 🔥 apna firestore collection
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        // engagement ko usernames ke sath map karna
        final engagementData = docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return {
            'username': data['username'] ?? 'Unknown',
            'engagement': data['engagement'] ?? 0,
          };
        }).toList();

        return Card(
          color: Colors.black87,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("📊 User Engagement",
                    style: TextStyle(color: Colors.white, fontSize: 18)),
                const SizedBox(height: 16),

                // Chart
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          tooltipBgColor: Colors.black54,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final username =
                                engagementData[groupIndex]['username'];
                            return BarTooltipItem(
                              "$username\nEngagement: ${rod.toY.round()}",
                              const TextStyle(color: Colors.white),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: true),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() < engagementData.length) {
                                return Text(
                                  engagementData[value.toInt()]['username']
                                      .toString()
                                      .substring(0, 3), // short username
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 10),
                                );
                              }
                              return const Text("");
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      barGroups: engagementData.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final val = entry.value;
                        return BarChartGroupData(
                          x: idx,
                          barRods: [
                            BarChartRodData(
                              toY: (val['engagement'] as num).toDouble(),
                              color: Colors.amber,
                              width: 16,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // usernames ke sath live list
                Expanded(
                  child: ListView.builder(
                    itemCount: engagementData.length,
                    itemBuilder: (context, index) {
                      final user = engagementData[index];
                      return ListTile(
                        leading: const Icon(Icons.person, color: Colors.white),
                        title: Text(
                          user['username'],
                          style: const TextStyle(color: Colors.white),
                        ),
                        trailing: Text(
                          user['engagement'].toString(),
                          style: const TextStyle(color: Colors.amber),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class UsersTab extends StatefulWidget {
  const UsersTab({super.key});

  @override
  State<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab> {
  final TextEditingController _searchCtrl = TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String formatValue(dynamic value) {
    if (value == null) return "-";

    if (value is Timestamp) {
      return DateFormat('dd-MMM-yyyy HH:mm').format(value.toDate());
    }

    if (value is bool) {
      return value ? "true" : "false";
    }

    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .orderBy('created_at', descending: true) // latest user first
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error: ${snapshot.error}",
              style: const TextStyle(color: Colors.red),
            ),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No users found",
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        // final users = snapshot.data!.docs;
        final users = snapshot.data?.docs ?? [];

        // Filter users by search query
        final filteredUsers = users.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toString().toLowerCase();
          final email = (data['email'] ?? '').toString().toLowerCase();
          final role = (data['role'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery) ||
              email.contains(_searchQuery) ||
              role.contains(_searchQuery);
        }).toList();

        // Fields shown in table
        final fields = [
          "name",
          "email",
          "role",
          "isDarkMode",
          "is_premium",
          "plan_type",
          "created_at",
          "last_login",
          "trial_start",
          "trial_end",
          "upgradedAt",
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 600;

            return LayoutBuilder(
              builder: (context, constraints) {
                bool isMobile = constraints.maxWidth < 600;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  scrollDirection: Axis.vertical,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle("All Users"),
                      const SizedBox(height: 10),
                      // 🔹 Search bar
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            hintText: "Search by name, email or role",
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.black.withOpacity(0.08),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            // Minimum width of table is the screen width for mobile
                            minWidth: isMobile
                                ? constraints.maxWidth
                                : fields.length * 200.0 + 150,
                          ),
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                              Colors.deepPurple.withOpacity(0.3),
                            ),
                            columns: [
                              ...fields.map(
                                (f) => DataColumn(
                                  label: Text(
                                    f.toUpperCase(),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const DataColumn(
                                label: Text(
                                  "ACTIONS",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                            rows: users.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              return DataRow(
                                cells: [
                                  ...fields.map((f) {
                                    final val = formatValue(data[f]);
                                    return DataCell(SizedBox(
                                      width: isMobile ? 120 : 200,
                                      child: Text(
                                        val,
                                        style: const TextStyle(
                                            color: Colors.white70),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ));
                                  }),
                                  DataCell(
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit,
                                              color: Colors.amber),
                                          onPressed: () {
                                            _showEditUserDialog(
                                                context, doc.id, data);
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red),
                                          onPressed: () async {
                                            final confirm =
                                                await showDialog<bool>(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                title: const Text(
                                                    "Confirm Delete"),
                                                content: Text(
                                                    "Are you sure you want to delete ${data['name']}?"),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                            ctx, false),
                                                    child: const Text("Cancel"),
                                                  ),
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                            ctx, true),
                                                    child: const Text("Delete"),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (confirm == true) {
                                              await FirebaseFirestore.instance
                                                  .collection('users')
                                                  .doc(doc.id)
                                                  .delete();

                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                      "User deleted successfully"),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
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
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  /// Edit Dialog
  void _showEditUserDialog(
      BuildContext context, String docId, Map<String, dynamic> data) {
    final nameC = TextEditingController(text: data['name']?.toString() ?? '');
    final emailC = TextEditingController(text: data['email']?.toString() ?? '');
    final roleC = TextEditingController(text: data['role']?.toString() ?? '');

    // Dropdown values
    String planType = data['plan_type']?.toString() ?? 'Free Trial';
    bool isDarkMode = data['isDarkMode'] == true;
    bool isPremium = data['is_premium'] == true;

    // Date values (convert from Timestamp if needed)
    DateTime? trialStart = (data['trial_start'] is Timestamp)
        ? (data['trial_start'] as Timestamp).toDate()
        : null;
    DateTime? trialEnd = (data['trial_end'] is Timestamp)
        ? (data['trial_end'] as Timestamp).toDate()
        : null;
    DateTime? upgradedAt = (data['upgradedAt'] is Timestamp)
        ? (data['upgradedAt'] as Timestamp).toDate()
        : null;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text(
            "Edit User",
            style: TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _fields(nameC, "Name"),
                _fields(emailC, "Email"),
                _fields(roleC, "Role"),

                // 🔹 Dropdown for plan_type
                DropdownButtonFormField<String>(
                  initialValue: planType,
                  items: const [
                    DropdownMenuItem(
                        value: "Free Trial", child: Text("Free Trial")),
                    DropdownMenuItem(
                        value: "Premium Monthly",
                        child: Text("Premium Monthly")),
                    DropdownMenuItem(
                        value: "Premium Yearly", child: Text("Premium Yearly")),
                  ],
                  onChanged: (v) {
                    if (v != null) planType = v;
                  },
                  dropdownColor: Colors.grey[850],
                  decoration: const InputDecoration(
                    labelText: "Plan Type",
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 10),

                // 🔹 Dropdown for isDarkMode
                DropdownButtonFormField<bool>(
                  initialValue: isDarkMode,
                  items: const [
                    DropdownMenuItem(value: true, child: Text("True")),
                    DropdownMenuItem(value: false, child: Text("False")),
                  ],
                  onChanged: (v) {
                    if (v != null) isDarkMode = v;
                  },
                  dropdownColor: Colors.grey[850],
                  decoration: const InputDecoration(
                    labelText: "Dark Mode",
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 10),

                // 🔹 Dropdown for is_premium
                DropdownButtonFormField<bool>(
                  initialValue: isPremium,
                  items: const [
                    DropdownMenuItem(value: true, child: Text("True")),
                    DropdownMenuItem(value: false, child: Text("False")),
                  ],
                  onChanged: (v) {
                    if (v != null) isPremium = v;
                  },
                  dropdownColor: Colors.grey[850],
                  decoration: const InputDecoration(
                    labelText: "Premium",
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 20),

                // 🔹 Date pickers
                _datePickerField(context, "Trial Start", trialStart, (picked) {
                  trialStart = picked;
                }),
                _datePickerField(context, "Trial End", trialEnd, (picked) {
                  trialEnd = picked;
                }),
                _datePickerField(context, "Upgraded At", upgradedAt, (picked) {
                  upgradedAt = picked;
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  const Text("Cancel", style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              onPressed: () async {
                final payload = {
                  "name": nameC.text.trim(),
                  "email": emailC.text.trim(),
                  "role": roleC.text.trim(),
                  "plan_type": planType,
                  "isDarkMode": isDarkMode,
                  "is_premium": isPremium,
                  "trial_start": trialStart,
                  "trial_end": trialEnd,
                  "upgradedAt": upgradedAt,
                };

                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(docId)
                    .update(payload);

                if (context.mounted) Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  /// 🔹 Date Picker Helper
  Widget _datePickerField(BuildContext context, String label, DateTime? value,
      Function(DateTime) onPicked) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: value ?? DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            builder: (context, child) {
              return Theme(
                data: ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: Colors.deepPurple,
                    onPrimary: Colors.white,
                    surface: Colors.grey,
                    onSurface: Colors.white,
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            onPicked(picked);
          }
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: Colors.white70),
            enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white24)),
            focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54)),
          ),
          child: Text(
            value != null
                ? DateFormat('dd-MMM-yyyy').format(value)
                : "Select Date",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// Input field helper
Widget _fields(TextEditingController c, String label,
    {TextInputType keyboardType = TextInputType.text}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: c,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white24)),
        focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white54)),
      ),
    ),
  );
}

// class MindSpaceAdminPage extends StatelessWidget {
//   const MindSpaceAdminPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 5, // 5 main tabs
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text("MindSpace Dashboard"),
//           bottom: const TabBar(
//             isScrollable: true,
//             tabs: [
//               Tab(text: "Mood Tracker"),
//               Tab(text: "Journaling"),
//               Tab(text: "Emotional Reset"),
//               Tab(text: "Ambient Sounds"),
//               Tab(text: "Guided Meditations"),
//             ],
//           ),
//         ),
//         body: const TabBarView(
//           children: [
//             MoodTrackerTab(),
//             JournalingTab(),
//             EmotionalResetTab(),
//             AmbientSoundsTab(),
//             GuidedMeditationsTab(),
//           ],
//         ),
//       ),
//     );
//   }
// }

/// Mood Tracker
class MoodTrackerTab extends StatelessWidget {
  const MoodTrackerTab({super.key});

  Future<List<Map<String, dynamic>>> _fetchAllMoodEntries() async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection('users').get();

    List<Map<String, dynamic>> allEntries = [];

    for (var userDoc in usersSnapshot.docs) {
      final userData = userDoc.data();
      final userName = userData['name'] ?? 'Unknown'; // 👈 fetch name

      final moodSnapshot = await userDoc.reference
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .get();

      for (var moodDoc in moodSnapshot.docs) {
        final data = moodDoc.data();
        allEntries.add({
          "userName": userName, // 👈 add user name
          "emoji": data['emoji'] ?? "-",
          "label": data['label'] ?? "-",
          "timestamp": data['timestamp'],
        });
      }
    }

    // sort all entries by timestamp descending
    allEntries.sort((a, b) {
      final tsA = (a['timestamp'] as Timestamp?)?.toDate() ?? DateTime(0);
      final tsB = (b['timestamp'] as Timestamp?)?.toDate() ?? DateTime(0);
      return tsB.compareTo(tsA);
    });

    return allEntries;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          scrollDirection: Axis.vertical,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("Mood Tracker Logs"),
              const SizedBox(height: 10),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _fetchAllMoodEntries(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        "Error: ${snapshot.error}",
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No mood entries found"));
                  }

                  final moodEntries = snapshot.data!;

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: isMobile
                            ? constraints.maxWidth
                            : 600, // minimum width on desktop
                      ),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          Colors.deepPurple.withOpacity(0.3),
                        ),
                        columns: const [
                          DataColumn(
                            label: Text("USER NAME",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                          DataColumn(
                            label: Text("EMOJI",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                          DataColumn(
                            label: Text("LABEL",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                          DataColumn(
                            label: Text("TIMESTAMP",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                        rows: moodEntries.map((entry) {
                          final ts = entry['timestamp'] as Timestamp?;
                          final timestamp = ts != null
                              ? DateFormat('dd-MMM-yyyy HH:mm')
                                  .format(ts.toDate())
                              : "-";

                          return DataRow(
                            cells: [
                              DataCell(
                                SizedBox(
                                  width: isMobile ? 100 : 200,
                                  child: Text(entry['userName'],
                                      style: const TextStyle(
                                          color: Colors.white70),
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: isMobile ? 60 : 100,
                                  child: Text(entry['emoji'],
                                      style: const TextStyle(
                                          color: Colors.white70),
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: isMobile ? 120 : 200,
                                  child: Text(entry['label'],
                                      style: const TextStyle(
                                          color: Colors.white70),
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: isMobile ? 150 : 200,
                                  child: Text(timestamp,
                                      style: const TextStyle(
                                          color: Colors.white70),
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Journaling
class JournalingTab extends StatelessWidget {
  const JournalingTab({super.key});

  Future<List<List<String>>> fetchJournalEntries() async {
    final snapshot = await FirebaseFirestore.instance.collection("users").get();

    List<List<String>> entries = [];

    for (var userDoc in snapshot.docs) {
      final userData = userDoc.data();
      final userName = userData["name"] ?? userDoc.id; // 🔹 Name ya UID

      final journals =
          await userDoc.reference.collection("journalEntries").get();

      for (var journal in journals.docs) {
        final data = journal.data();

        // 🔹 Fields
        final title = data["title"] ?? "No Title";
        final content = data["content"] ?? "-";

        String dateString = "-";
        if (data["timestamp"] is Timestamp) {
          dateString = DateFormat('dd-MMM-yyyy HH:mm')
              .format((data["timestamp"] as Timestamp).toDate());
        } else if (data["time"] is String) {
          dateString = data["time"];
        }

        entries.add([
          userName, // User Name
          title, // Journal Title
          content, // Journal Content
          dateString // Formatted Date
        ]);
      }
    }

    return entries;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<List<String>>>(
      future: fetchJournalEntries(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              "No journal entries found.",
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        final entries = snapshot.data!;

        return LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 600;

            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _buildSectionTitle("Journaling Entries"),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      Colors.deepPurple.withOpacity(0.3),
                    ),
                    columns: const [
                      DataColumn(
                        label: Text(
                          "User",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Title",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Content",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Date",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                    rows: entries.map((row) {
                      return DataRow(
                        cells: row.map(
                          (cell) {
                            return DataCell(
                              SizedBox(
                                width: isMobile ? 120 : 200,
                                child: Text(
                                  cell,
                                  style: const TextStyle(color: Colors.white70),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            );
                          },
                        ).toList(),
                      );
                    }).toList(),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Emotional Reset
class EmotionalResetTab extends StatelessWidget {
  const EmotionalResetTab({super.key});

  /// 🔹 Fetch sessions from Firestore
  Future<List<List<String>>> _fetchSessions() async {
    final List<List<String>> sessions = [];

    // Get all users
    final usersSnapshot =
        await FirebaseFirestore.instance.collection("users").get();

    for (var userDoc in usersSnapshot.docs) {
      final userData = userDoc.data();
      final userName = userData["name"] ?? userDoc.id;

      // Fetch that user's breathing sessions
      final sessionSnapshot =
          await userDoc.reference.collection("breathingSession").get();

      for (var session in sessionSnapshot.docs) {
        final data = session.data();

        // 🔹 Format date
        String dateString = "-";
        if (data["timestamp"] is Timestamp) {
          dateString = DateFormat('dd-MMM-yyyy HH:mm')
              .format((data["timestamp"] as Timestamp).toDate());
        }

        // 🔹 Format duration (seconds → minutes:seconds)
        String durationString = "-";
        if (data["duration"] != null) {
          final int seconds = data["duration"] is int
              ? data["duration"]
              : int.tryParse(data["duration"].toString()) ?? 0;
          final int minutes = seconds ~/ 60;
          final int remainingSeconds = seconds % 60;
          durationString = minutes > 0
              ? "${minutes}m ${remainingSeconds}s"
              : "${remainingSeconds}s";
        }

        sessions.add([
          userName, // User Name
          data["exercise"] ?? "Breathing Exercise", // Exercise name (fallback)
          dateString, // Date
          durationString, // Duration
        ]);
      }
    }

    return sessions;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<List<String>>>(
      future: _fetchSessions(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error: ${snapshot.error}",
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final sessions = snapshot.data ?? [];

        if (sessions.isEmpty) {
          return const Center(
            child: Text(
              "No sessions found",
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 600;

            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _buildSectionTitle("Emotional Reset Sessions"),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      Colors.deepPurple.withOpacity(0.3),
                    ),
                    columns: const [
                      DataColumn(
                        label: Text(
                          "User",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Exercise",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Date",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Duration",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                    rows: sessions.map((row) {
                      return DataRow(
                        cells: row.map(
                          (cell) {
                            return DataCell(
                              SizedBox(
                                width: isMobile ? 120 : 200,
                                child: Text(
                                  cell,
                                  style: const TextStyle(color: Colors.white70),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            );
                          },
                        ).toList(),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Total Sessions: ${sessions.length}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// 🔹 UI helper
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Ambient Sounds

class AmbientSoundsTab extends StatefulWidget {
  const AmbientSoundsTab({super.key});

  @override
  State<AmbientSoundsTab> createState() => _AmbientSoundsTabState();
}

class _AmbientSoundsTabState extends State<AmbientSoundsTab> {
  /// Default seed data (full schema)
  final List<Map<String, dynamic>> _defaultSounds = const [
    {
      'id': '1',
      'title': 'Ocean Breeze',
      'description': 'Feel the salty wind as ocean waves gently roll in.',
      'asset': 'assets/sounds/waves.mp3',
      'category': 'Nature',
      'duration': '5',
      'is_premium': false,
    },
    {
      'id': '2',
      'title': 'Rainfall',
      'description': 'Hear steady raindrops on a quiet night.',
      'asset': 'assets/sounds/rain.mp3',
      'category': 'Rain',
      'duration': '4',
      'is_premium': false,
    },
    {
      'id': '3',
      'title': 'Forest Birds',
      'description': 'Morning chirps in a sunlit forest.',
      'asset': 'assets/sounds/forest.mp3',
      'category': 'Nature',
      'duration': '6',
      'is_premium': false,
    },
    {
      'id': '4',
      'title': 'Rainforest Retreat',
      'description': 'Soft rain through green leaves and distant birds.',
      'asset': 'assets/sounds/rainforest_retreat.mp3',
      'category': 'Rain',
      'duration': '7',
      'is_premium': true,
    },
    {
      'id': '5',
      'title': 'Ocean Waves',
      'description': 'Gentle waves under a starry sky.',
      'asset': 'assets/sounds/ocean_waves.mp3',
      'category': 'Nature',
      'duration': '5',
      'is_premium': true,
    },
    {
      'id': '6',
      'title': 'Mountain Breeze',
      'description': 'Cool breeze through pine trees.',
      'asset': 'assets/sounds/mountain_breeze.mp3',
      'category': 'Nature',
      'duration': '4',
      'is_premium': true,
    },
    {
      'id': '7',
      'title': 'Night Calm',
      'description': 'Soft tones for peaceful sleep.',
      'asset': 'assets/sounds/night_calm.mp3',
      'category': 'Sleep',
      'duration': '8',
      'is_premium': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _seedSounds();
  }

  /// Seed only if collection is empty. Also store docId back into `id` field.
  Future<void> _seedSounds() async {
    final col = FirebaseFirestore.instance.collection('sounds');
    final snapshot = await col.limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      debugPrint('⚡ Sounds already exist, skipping seeding.');
      return;
    }

    for (final s in _defaultSounds) {
      final toAdd = Map<String, dynamic>.from(s);
      // write without id to get firestore doc id, then write id = doc.id
      final ref = await col.add({
        ...toAdd,
        // prefer firestore id as canonical
        'id': '', // temporary, update below
      });
      await ref.update({'id': ref.id});
    }
    debugPrint('✅ Default sounds seeded.');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF232526), // Dark Charcoal
            Color(0xFF414345), // Gray Metallic
            Color(0xFFffb347), // Gold Accent
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 600;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle('🎵 Ambient Sounds'),
              const SizedBox(height: 10),
              _buildSoundTable(isMobile),
            ],
          );
        },
      ),
    );
  }

  /// UI: Section title (kept consistent with your dark theme)
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// Admin table: Full schema columns + CRUD
  Widget _buildSoundTable(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Add New Sound'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
          onPressed: () => _showAddEditDialog(context),
        ),
        const SizedBox(height: 10),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('sounds')
              .orderBy('title', descending: false)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'No sounds found',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            final docs = snapshot.data!.docs;

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  Colors.deepPurple.withOpacity(0.3),
                ),
                columns: const [
                  DataColumn(label: _Hdr('ID')),
                  DataColumn(label: _Hdr('Title')),
                  DataColumn(label: _Hdr('Description')),
                  DataColumn(label: _Hdr('Asset')),
                  DataColumn(label: _Hdr('Category')),
                  DataColumn(label: _Hdr('Duration')),
                  DataColumn(label: _Hdr('Premium')),
                  DataColumn(label: _Hdr('Actions')),
                ],
                rows: docs.map((doc) {
                  final m = doc.data() as Map<String, dynamic>? ?? {};
                  String short(String? s) => (s ?? '-');

                  final id = m['id']?.toString() ?? doc.id;
                  final title = short(m['title']);
                  final desc = short(m['description']);
                  final asset = short(m['asset']);
                  final category = short(m['category']);
                  final duration = short(m['duration']?.toString());
                  final premium = (m['is_premium'] == true) ? 'Yes' : 'No';

                  Text cell(String v, {double? width}) => Text(
                        v,
                        style: const TextStyle(color: Colors.white70),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      );

                  Widget wrap(String v, double w) => SizedBox(
                        width: w,
                        child: cell(v),
                      );

                  // compact widths for mobile
                  final wId = isMobile ? 80.0 : 120.0;
                  final wTitle = isMobile ? 120.0 : 160.0;
                  final wDesc = isMobile ? 180.0 : 300.0;
                  final wAsset = isMobile ? 180.0 : 280.0;
                  final wCat = isMobile ? 100.0 : 120.0;
                  final wDur = isMobile ? 80.0 : 100.0;

                  return DataRow(cells: [
                    DataCell(wrap(id, wId)),
                    DataCell(wrap(title, wTitle)),
                    DataCell(wrap(desc, wDesc)),
                    DataCell(wrap(asset, wAsset)),
                    DataCell(wrap(category, wCat)),
                    DataCell(wrap('$duration min', wDur)),
                    DataCell(cell(premium)),
                    DataCell(Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.amber),
                          onPressed: () => _showAddEditDialog(
                            context,
                            docId: doc.id,
                            existingData: m,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('sounds')
                                .doc(doc.id)
                                .delete();
                          },
                        ),
                      ],
                    )),
                  ]);
                }).toList(),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Add/Edit dialog with full schema fields
  void _showAddEditDialog(BuildContext context,
      {String? docId, Map<String, dynamic>? existingData}) {
    final titleC =
        TextEditingController(text: existingData?['title']?.toString() ?? '');
    final descC = TextEditingController(
        text: existingData?['description']?.toString() ?? '');
    final assetC =
        TextEditingController(text: existingData?['asset']?.toString() ?? '');
    final categoryC = TextEditingController(
        text: existingData?['category']?.toString() ?? '');
    final durationC = TextEditingController(
        text: existingData?['duration']?.toString() ?? '');
    bool isPremium = existingData?['is_premium'] == true;

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[900], // matte black body
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🔹 Gradient Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF232526), // Dark Charcoal
                        Color(0xFF414345), // Gray Metallic
                        Color(0xFFffb347), // Gold Accent
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Text(
                    docId == null ? 'Add Sound' : 'Edit Sound',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // 🔹 Form Content
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _field(titleC, 'Title'),
                        _field(descC, 'Description'),
                        _field(assetC, 'Asset (path/url)'),
                        _field(categoryC, 'Category'),
                        _field(durationC, 'Duration (min)',
                            keyboardType: TextInputType.number),
                        Row(
                          children: [
                            StatefulBuilder(
                              builder: (_, setSB) => Checkbox(
                                value: isPremium,
                                onChanged: (v) =>
                                    setSB(() => isPremium = v ?? false),
                              ),
                            ),
                            const Text('Premium',
                                style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // 🔹 Actions
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel',
                            style: TextStyle(color: Colors.white70)),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          if (titleC.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Title is required')),
                            );
                            return;
                          }

                          final payload = {
                            'title': titleC.text.trim(),
                            'description': descC.text.trim(),
                            'asset': assetC.text.trim(),
                            'category': categoryC.text.trim(),
                            'duration': durationC.text.trim(),
                            'is_premium': isPremium,
                          };

                          final col =
                              FirebaseFirestore.instance.collection('sounds');

                          if (docId == null) {
                            final ref = await col.add({
                              ...payload,
                              'id': '',
                            });
                            await ref.update({'id': ref.id});
                          } else {
                            await col.doc(docId).update(payload);
                          }

                          if (context.mounted) Navigator.pop(context);
                        },
                        child: const Text('Save'),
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
}

/// Small helpers
class _Hdr extends StatelessWidget {
  final String t;
  const _Hdr(this.t);
  @override
  Widget build(BuildContext context) => Text(
        t,
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      );
}

Widget _field(TextEditingController c, String label,
    {TextInputType keyboardType = TextInputType.text}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: c,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white24)),
        focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white54)),
      ),
    ),
  );
}

/// Guided Meditations (Nested Tabs inside)
class GuidedMeditationsTab extends StatelessWidget {
  const GuidedMeditationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Colors.transparent, // 👈 gradient ko dikhne do
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.black.withOpacity(0.6),
          title: const TabBar(
            isScrollable: true,
            indicatorColor: Colors.amber,
            tabs: [
              Tab(text: "Morning Calm"),
              Tab(text: "Stress Relief"),
              Tab(text: "Gratitude Flow"),
              Tab(text: "Nighttime Serenity"),
            ],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF232526), // Dark Charcoal
                Color(0xFF414345), // Gray Metallic
                Color(0xFFffb347), // Gold Accent
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const TabBarView(
            children: [
              MeditationTab(session: "Morning Calm"),
              MeditationTab(session: "Stress Relief"),
              MeditationTab(session: "Gratitude Flow"),
              MeditationTab(session: "Nighttime Serenity"),
            ],
          ),
        ),
      ),
    );
  }
}

class MeditationTab extends StatelessWidget {
  final String session;
  const MeditationTab({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF232526), // Dark Charcoal
            Color(0xFF414345), // Gray Metallic
            Color(0xFFffb347), // Gold Accent
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          _buildSectionTitle("$session Sessions"),
          const SizedBox(height: 10),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection("users").snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No users found"));
                }

                return FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchMeditationsForAllUsers(session),
                  builder: (context, futureSnapshot) {
                    if (futureSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (futureSnapshot.hasError) {
                      return Center(child: Text("Error: ${futureSnapshot.error}"));
                    }

                    final docs = futureSnapshot.data ?? [];
                    if (docs.isEmpty) {
                      return const Center(child: Text("No meditation sessions"));
                    }

                    final columns = [
                      'User ID',
                      'Title',
                      'Duration',
                      'Steps Completed',
                      'Completed At',
                      'Actions'
                    ];

                    return SingleChildScrollView(
                      scrollDirection: isWideScreen ? Axis.vertical : Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          Colors.black.withOpacity(0.4),
                        ),
                        columns: columns.map((col) {
                          return DataColumn(
                            label: Text(
                              col,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          );
                        }).toList(),
                        rows: docs.map((data) {
                          return DataRow(
                            cells: [
                              DataCell(Text(data['userId'] ?? '-', style: const TextStyle(color: Colors.white))),
                              DataCell(Text(data['title'] ?? '-', style: const TextStyle(color: Colors.white))),
                              DataCell(Text(data['duration']?.toString() ?? '-', style: const TextStyle(color: Colors.white))),
                              DataCell(Text(data['stepsCompleted']?.toString() ?? '-', style: const TextStyle(color: Colors.white))),
                              DataCell(Text(data['completedAt'] ?? '-', style: const TextStyle(color: Colors.white))),
                              DataCell(Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.amber),
                                    onPressed: () => _showEditDialog(context, data),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () async {
                                      await data['docRef'].delete();
                                    },
                                  ),
                                ],
                              )),
                            ],
                          );
                        }).toList(),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchMeditationsForAllUsers(
      String session) async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection("users").get();

    final List<Map<String, dynamic>> results = [];

    for (var userDoc in usersSnapshot.docs) {
      final userId = userDoc.id;

      // 🔹 Fetch all meditation_progress docs (no where filter)
      final meditationsSnapshot =
          await userDoc.reference.collection("meditation_progress").get();

      for (var doc in meditationsSnapshot.docs) {
        final data = doc.data();

        if (data['title'] != session) continue; // filter in Dart

        String completedAt = "-";
        if (data['completedAt'] is Timestamp) {
          completedAt = DateFormat('dd-MMM-yyyy HH:mm')
              .format((data['completedAt'] as Timestamp).toDate());
        }

        results.add({
          'userId': userId,
          'title': data['title'],
          'duration': data['duration'],
          'stepsCompleted': data['stepsCompleted'],
          'completedAt': completedAt,
          'docRef': doc.reference,
        });
      }
    }

    // sort by completedAt descending
    results.sort((a, b) {
      final dtA = a['completedAt'] == '-'
          ? DateTime(0)
          : DateFormat('dd-MMM-yyyy HH:mm').parse(a['completedAt']);
      final dtB = b['completedAt'] == '-'
          ? DateTime(0)
          : DateFormat('dd-MMM-yyyy HH:mm').parse(b['completedAt']);
      return dtB.compareTo(dtA);
    });

    return results;
  }

  void _showEditDialog(BuildContext context, Map<String, dynamic> data) {
    final titleController = TextEditingController(text: data['title'] ?? '');
    final durationController =
        TextEditingController(text: data['duration']?.toString() ?? '');
    final stepsController =
        TextEditingController(text: data['stepsCompleted']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.deepPurple[700],
        title: const Text("Edit Meditation",
            style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Title",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            TextField(
              controller: durationController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Duration",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            TextField(
              controller: stepsController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Steps Completed",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text("Cancel", style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () async {
              await data['docRef'].update({
                'title': titleController.text,
                'duration': int.tryParse(durationController.text) ??
                    double.tryParse(durationController.text) ??
                    0,
                'stepsCompleted': int.tryParse(stepsController.text) ??
                    double.tryParse(stepsController.text) ??
                    0,
              });
              Navigator.pop(context);
            },
            child: const Text("Save", style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }
}

/// 🔹 Helper
Widget _buildSectionTitle(String title) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Text(title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  );
}

// ✅ Smart To-Do Tab
//
class SmartToDoTab extends StatelessWidget {
  const SmartToDoTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("users").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final users = snapshot.data!.docs;
        List<Widget> userTables = [];

        for (var userDoc in users) {
          final uid = userDoc.id;
          final userData = userDoc.data() as Map<String, dynamic>? ?? {};
          final userName = userData['name']?.toString() ?? userDoc.id;

          userTables.add(
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .doc(uid)
                  .collection("smart_tasks")
                  .snapshots(),
              builder: (context, taskSnap) {
                if (!taskSnap.hasData || taskSnap.data!.docs.isEmpty) {
                  return const SizedBox();
                }

                final tasks = taskSnap.data!.docs;

                return Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2), // 🔹 Transparent bg
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SizedBox(
                    height: 300, // 🔹 vertical scroll height
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                              Colors.deepPurple.withOpacity(0.2),
                            ),
                            columns: const [
                              DataColumn(label: Text("User")),
                              DataColumn(label: Text("Task")),
                              DataColumn(label: Text("Category")),
                              DataColumn(label: Text("Done")),
                              DataColumn(label: Text("Date")),
                              DataColumn(label: Text("Actions")),
                            ],
                            rows: tasks.map((taskDoc) {
                              final data =
                                  taskDoc.data() as Map<String, dynamic>;
                              final taskText = data['text']?.toString() ?? '-';
                              final category =
                                  data['category']?.toString() ?? '-';
                              final done = data['done'] == true ? "✅" : "❌";
                              final dateTime = data['dateTime'] != null
                                  ? DateFormat('dd-MMM-yyyy HH:mm').format(
                                      (data['dateTime'] as Timestamp).toDate())
                                  : "-";

                              return DataRow(cells: [
                                DataCell(Text(uid,
                                    style: const TextStyle(
                                        color: Colors.white70))),
                                DataCell(Text(taskText,
                                    style: const TextStyle(
                                        color: Colors.white70))),
                                DataCell(Text(category,
                                    style: const TextStyle(
                                        color: Colors.white70))),
                                DataCell(Text(done,
                                    style: const TextStyle(
                                        color: Colors.white70))),
                                DataCell(Text(dateTime,
                                    style: const TextStyle(
                                        color: Colors.white70))),
                                DataCell(Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.amber),
                                      onPressed: () =>
                                          _showEditDialog(context, taskDoc),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () async =>
                                          await taskDoc.reference.delete(),
                                    ),
                                  ],
                                )),
                              ]);
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }

        return ListView(
          children: [
            _buildSectionTitle("Smart To-Do Tasks"),
            ...userTables,
          ],
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final textController = TextEditingController(text: data['text'] ?? '');
    final categoryController =
        TextEditingController(text: data['category'] ?? '');
    bool done = data['done'] ?? false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            backgroundColor: Colors.black87, // 🔹 Transparent-like bg
            title:
                const Text('Edit Task', style: TextStyle(color: Colors.white)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: textController,
                  decoration: const InputDecoration(
                      labelText: 'Task',
                      labelStyle: TextStyle(color: Colors.white70)),
                  style: const TextStyle(color: Colors.white),
                ),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                      labelText: 'Category',
                      labelStyle: TextStyle(color: Colors.white70)),
                  style: const TextStyle(color: Colors.white),
                ),
                SwitchListTile(
                  title:
                      const Text("Done", style: TextStyle(color: Colors.white)),
                  value: done,
                  onChanged: (val) => setState(() => done = val),
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: Colors.white70))),
              ElevatedButton(
                onPressed: () async {
                  await doc.reference.update({
                    'text': textController.text,
                    'category': categoryController.text,
                    'done': done,
                  });
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

//
// ✅ Pomodoro Tab
//
class PomodoroTab extends StatelessWidget {
  const PomodoroTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("users").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        List<Widget> pomodoroTables = [];

        for (var userDoc in snapshot.data!.docs) {
          final uid = userDoc.id;
          final userData = userDoc.data() as Map<String, dynamic>? ?? {};
          final userName = userData['name']?.toString() ?? userDoc.id;

          pomodoroTables.add(
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .doc(uid)
                  .collection("pomodoro")
                  .doc("today")
                  .collection("sessions")
                  .snapshots(),
              builder: (context, pomoSnap) {
                if (!pomoSnap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (pomoSnap.data!.docs.isEmpty) {
                  return Card(
                    margin: const EdgeInsets.all(8),
                    color: Colors.black.withOpacity(0.2),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        "No Pomodoro sessions for $userName",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  );
                }

                final rows = pomoSnap.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return DataRow(cells: [
                    DataCell(Text(userName,
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text("${data["completedRounds"] ?? 0}",
                        style: const TextStyle(color: Colors.white))),
                    DataCell(Text("${data["workDuration"] ?? 0} min",
                        style: const TextStyle(color: Colors.white))),
                    DataCell(Text("${data["shortBreak"] ?? 0} min",
                        style: const TextStyle(color: Colors.white))),
                    DataCell(Text("${data["longBreak"] ?? 0} min",
                        style: const TextStyle(color: Colors.white))),
                    DataCell(Text(data["autoStart"] == true ? "Yes" : "No",
                        style: const TextStyle(color: Colors.white))),
                    DataCell(Text(data["isMuted"] == true ? "Yes" : "No",
                        style: const TextStyle(color: Colors.white))),
                    DataCell(Text(
                        data["timestamp"] != null
                            ? DateFormat('dd-MMM-yyyy HH:mm').format(
                                (data["timestamp"] as Timestamp).toDate())
                            : "-",
                        style: const TextStyle(color: Colors.white70))),
                  ]);
                }).toList();

                return Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 600;

                      return SizedBox(
                        height: isMobile ? 300 : 500, // 🔹 Responsive height
                        child: Scrollbar(
                          thumbVisibility: true,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(
                                  Colors.deepPurple.withOpacity(0.2),
                                ),
                                columnSpacing: 20,
                                columns: const [
                                  DataColumn(label: Text("User")),
                                  DataColumn(label: Text("Rounds")),
                                  DataColumn(label: Text("Work Duration")),
                                  DataColumn(label: Text("Short Break")),
                                  DataColumn(label: Text("Long Break")),
                                  DataColumn(label: Text("Auto Start")),
                                  DataColumn(label: Text("Muted")),
                                  DataColumn(label: Text("Date")),
                                ],
                                rows: rows,
                              ),
                            ),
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

        return ListView(
          children: [
            _buildSectionTitle("Pomodoro Sessions"),
            ...pomodoroTables,
          ],
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

//
// ✅ AI Tips Tab
//
class AITipsTab extends StatelessWidget {
  const AITipsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("users").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        List<Widget> tipsTables = [];

        for (var userDoc in snapshot.data!.docs) {
          final uid = userDoc.id;
          final userData = userDoc.data() as Map<String, dynamic>;

          tipsTables.add(
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .doc(uid)
                  .collection("favorite_tips")
                  .snapshots(),
              builder: (context, tipsSnap) {
                if (!tipsSnap.hasData || tipsSnap.data!.docs.isEmpty) {
                  return const SizedBox();
                }

                final rows = tipsSnap.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  return DataRow(cells: [
                    DataCell(Text(
                      uid,
                      style: const TextStyle(fontSize: 12),
                    )),
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 200),
                        child: Text(
                          data["tip"] ?? "",
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                    ),
                    DataCell(Text(data["created_at"] != null
                        ? DateFormat('dd-MMM-yyyy HH:mm')
                            .format((data["created_at"] as Timestamp).toDate())
                        : "-")),
                    DataCell(Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            _editTip(context, uid, doc.id, data["tip"]);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            FirebaseFirestore.instance
                                .collection("users")
                                .doc(uid)
                                .collection("favorite_tips")
                                .doc(doc.id)
                                .delete();
                          },
                        ),
                      ],
                    )),
                  ]);
                }).toList();

                return Card(
                  color: Colors.transparent,
                  margin: const EdgeInsets.all(8),
                  elevation: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Heading: User name or UID
                      Container(
                        padding: const EdgeInsets.all(8),
                        color: Colors.deepPurple.withOpacity(0.2),
                        width: double.infinity,
                        child: Text(
                          "${userData["name"] ?? uid} - AI Tips",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),

                      // Scrollable Table
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 600),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(
                                  Colors.deepPurple.withOpacity(0.1)),
                              columnSpacing: 20,
                              columns: const [
                                DataColumn(label: Text("User ID")),
                                DataColumn(label: Text("Tip")),
                                DataColumn(label: Text("Date")),
                                DataColumn(label: Text("Actions")),
                              ],
                              rows: rows,
                            ),
                          ),
                        ),
                      ),

                      // Add button
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          icon: const Icon(Icons.add, color: Colors.green),
                          label: const Text("Add Tip"),
                          onPressed: () {
                            _addTip(context, uid);
                          },
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          );
        }

        return ListView(
            children: [_buildSectionTitle("AI Tips by Users"), ...tipsTables]);
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    );
  }

  // ----------------- Add Tip -----------------
  void _addTip(BuildContext context, String uid) {
    final TextEditingController tipController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Add New Tip"),
        content: TextField(
          controller: tipController,
          decoration: const InputDecoration(hintText: "Enter AI Tip"),
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            child: const Text("Save"),
            onPressed: () {
              if (tipController.text.isNotEmpty) {
                FirebaseFirestore.instance
                    .collection("users")
                    .doc(uid)
                    .collection("favorite_tips")
                    .add({
                  "tip": tipController.text,
                  "created_at": Timestamp.now(),
                });
              }
              Navigator.pop(ctx);
            },
          )
        ],
      ),
    );
  }

  // ----------------- Edit Tip -----------------
  void _editTip(
      BuildContext context, String uid, String docId, String? oldTip) {
    final TextEditingController tipController =
        TextEditingController(text: oldTip);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Tip"),
        content: TextField(
          controller: tipController,
          decoration: const InputDecoration(hintText: "Enter AI Tip"),
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            child: const Text("Update"),
            onPressed: () {
              if (tipController.text.isNotEmpty) {
                FirebaseFirestore.instance
                    .collection("users")
                    .doc(uid)
                    .collection("favorite_tips")
                    .doc(docId)
                    .update({
                  "tip": tipController.text,
                  "created_at": Timestamp.now(),
                });
              }
              Navigator.pop(ctx);
            },
          )
        ],
      ),
    );
  }
}

// 📌 GalleryTab - Art
class GalleryTab extends StatelessWidget {
  const GalleryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collectionGroup('gallery').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final galleryDocs = snapshot.data!.docs;
        if (galleryDocs.isEmpty) {
          return const Center(
            child: Text("No gallery images found",
                style: TextStyle(color: Colors.white)),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor:
                WidgetStateProperty.all(Colors.deepPurple.withOpacity(0.3)),
            columns: const [
              DataColumn(
                  label: Text("UserID", style: TextStyle(color: Colors.white))),
              DataColumn(
                  label: Text("Image", style: TextStyle(color: Colors.white))),
              DataColumn(
                  label: Text("Prompt", style: TextStyle(color: Colors.white))),
              DataColumn(
                  label:
                      Text("Actions", style: TextStyle(color: Colors.white))),
            ],
            rows: galleryDocs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final userId = doc.reference.parent.parent?.id ?? "-";
              final imageUrl = data['imageUrl'] ?? "-";
              final prompt = data['prompt'] ?? "-";

              return DataRow(
                cells: [
                  DataCell(Text(userId,
                      style: const TextStyle(color: Colors.white70))),
                  DataCell(
                    imageUrl != "-"
                        ? Image.network(imageUrl,
                            width: 100, height: 100, fit: BoxFit.cover)
                        : const Text("-",
                            style: TextStyle(color: Colors.white70)),
                  ),
                  DataCell(Text(prompt,
                      style: const TextStyle(color: Colors.white70))),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async => await doc.reference.delete(),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

// 📌 MoodToArtTab
class MoodToArtTab extends StatefulWidget {
  const MoodToArtTab({super.key});

  @override
  State<MoodToArtTab> createState() => _MoodToArtTabState();
}

class _MoodToArtTabState extends State<MoodToArtTab> {
  final TextEditingController _promptController = TextEditingController();
  String? _generatedImageUrl;
  bool _loading = false;

  Future<void> _generateArt() async {
    setState(() => _loading = true);

    try {
      final prompt = _promptController.text;
      // Dummy URL (replace with AI API)
      final imageUrl = "https://dummyimage.com/600x400/000/fff&text=$prompt";

      setState(() => _generatedImageUrl = imageUrl);

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('gallery')
            .add({
          "imageUrl": imageUrl,
          "prompt": prompt,
          "timestamp": Timestamp.now(),
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _promptController,
            decoration: const InputDecoration(
                labelText: "Enter your mood prompt", filled: true),
          ),
        ),
        ElevatedButton(
          onPressed: _loading ? null : _generateArt,
          child: _loading
              ? const CircularProgressIndicator()
              : const Text("Generate"),
        ),
        if (_generatedImageUrl != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Image.network(_generatedImageUrl!),
          ),
      ],
    );
  }
}

// 📌 ArtTutorialsTab
class ArtTutorialsTab extends StatefulWidget {
  const ArtTutorialsTab({super.key});

  @override
  State<ArtTutorialsTab> createState() => _ArtTutorialsTabState();
}

class _ArtTutorialsTabState extends State<ArtTutorialsTab> {
  final TextEditingController _urlController = TextEditingController();

  Future<void> _addTutorial() async {
    final youtubeUrl = _urlController.text.trim();
    if (youtubeUrl.isEmpty) return;

    await FirebaseFirestore.instance.collection('art_tutorials').add({
      'title': "New Tutorial",
      'youtubeUrl': youtubeUrl,
      'addedAt': Timestamp.now(),
    });

    _urlController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _urlController,
                  decoration: const InputDecoration(
                      hintText: "Enter YouTube URL", filled: true),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: _addTutorial, child: const Text("Add")),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("art_tutorials")
                .orderBy('addedAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final tutorials = snapshot.data!.docs;

              return ListView(
                children: tutorials.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final title = data['title'] ?? "-";
                  final youtubeUrl = data['youtubeUrl'] ?? "-";

                  return Card(
                    color: Colors.deepPurple[700],
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      title: Text(title,
                          style: const TextStyle(color: Colors.white)),
                      subtitle: Text(youtubeUrl,
                          style: const TextStyle(color: Colors.white70)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async => await doc.reference.delete(),
                      ),
                      onTap: () => launchUrl(Uri.parse(youtubeUrl)),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ],
    );
  }
}

// 📌 AIArtIdeasTab (Admin Side)
class AIArtIdeasTab extends StatelessWidget {
  const AIArtIdeasTab({super.key});

  final List<Map<String, dynamic>> defaultIdeas = const [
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

  @override
  Widget build(BuildContext context) {
    _seedIdeas();

    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Art Ideas"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance.collection("ai_art_ideas").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final ideas = snapshot.data!.docs;

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(
                Colors.deepPurple.withOpacity(0.3),
              ),
              columns: const [
                DataColumn(
                  label: Text("Title",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                DataColumn(
                  label: Text("Prompt",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                DataColumn(
                  label: Text("Actions",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
              rows: ideas.map((doc) {
                final data = doc.data() as Map<String, dynamic>;

                return DataRow(
                  cells: [
                    DataCell(
                      Text(data['title'] ?? "-",
                          style: const TextStyle(color: Colors.white70)),
                    ),
                    DataCell(
                      Text(data['prompt'] ?? "-",
                          style: const TextStyle(color: Colors.white70)),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.amber),
                            onPressed: () => _showEditDialog(context, doc),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async => await doc.reference.delete(),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  /// 🔹 Seed default ideas if Firestore is empty
  void _seedIdeas() async {
    final col = FirebaseFirestore.instance.collection("ai_art_ideas");
    final snapshot = await col.get();
    if (snapshot.docs.isEmpty) {
      for (var idea in defaultIdeas) {
        await col.add(idea);
      }
    }
  }

  /// 🔹 Edit existing idea
  void _showEditDialog(BuildContext context, QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final titleController = TextEditingController(text: data['title']);
    final promptController = TextEditingController(text: data['prompt']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.deepPurple[700],
        title: const Text("Edit Idea", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              controller: promptController,
              decoration: const InputDecoration(labelText: "Prompt"),
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text("Cancel", style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () async {
              await doc.reference.update({
                "title": titleController.text,
                "prompt": promptController.text,
              });
              Navigator.pop(context);
            },
            child: const Text("Save", style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }

  /// 🔹 Add new idea
  void _showAddDialog(BuildContext context) {
    final titleController = TextEditingController();
    final promptController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.deepPurple[700],
        title:
            const Text("Add New Idea", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              controller: promptController,
              decoration: const InputDecoration(labelText: "Prompt"),
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text("Cancel", style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection("ai_art_ideas").add({
                "title": titleController.text,
                "prompt": promptController.text,
              });
              Navigator.pop(context);
            },
            child:
                const Text("Add", style: TextStyle(color: Colors.greenAccent)),
          ),
        ],
      ),
    );
  }
}

//  GrowHub

/// ✅ TAB 1: 5-Min AI Learning
class FiveMinAiLearningTab extends StatelessWidget {
  const FiveMinAiLearningTab({super.key});

  Future<List<Map<String, dynamic>>> _fetchQuizResults() async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection('users').get();

    final List<Map<String, dynamic>> results = [];

    for (var userDoc in usersSnapshot.docs) {
      final userId = userDoc.id;
      final userData = userDoc.data();
      final userName = userData['name'] ?? userId;

      final quizSnapshot = await userDoc.reference
          .collection('quizResults')
          .orderBy('timestamp', descending: true)
          .get();

      for (var doc in quizSnapshot.docs) {
        final data = doc.data();
        String timestamp = '-';
        if (data['timestamp'] is Timestamp) {
          timestamp = DateFormat('dd-MMM-yyyy HH:mm')
              .format((data['timestamp'] as Timestamp).toDate());
        }

        results.add({
          'userName': userName,
          'score': data['score'] ?? 0,
          'total': data['total'] ?? 0,
          'accuracy': data['accuracy'] ?? 0.0,
          'streak': data['streak'] ?? 0,
          'bestScore': data['bestScore'] ?? 0,
          'timestamp': timestamp,
        });
      }
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchQuizResults(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        final results = snapshot.data ?? [];

        if (results.isEmpty) {
          return const Center(child: Text("No quiz results found"));
        }

        final columns = [
          'User Name',
          'Score',
          'Total',
          'Accuracy',
          'Streak',
          'Best Score',
          'Date'
        ];

        return Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(Colors.deepPurple.withOpacity(0.3)),
                columns: columns
                    .map((col) => DataColumn(
                          label: Text(
                            col,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ))
                    .toList(),
                rows: results.map((data) {
                  return DataRow(cells: [
                    DataCell(Text(data['userName'] ?? '-',
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(data['score'].toString(),
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(data['total'].toString(),
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text("${data['accuracy']}%",
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(data['streak'].toString(),
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(data['bestScore'].toString(),
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(data['timestamp'],
                        style: const TextStyle(color: Colors.white70))),
                  ]);
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// ✅ TAB 2: Progress Tracker
class ProgressTrackerTab extends StatefulWidget {
  const ProgressTrackerTab({super.key});

  @override
  State<ProgressTrackerTab> createState() => _ProgressTrackerTabState();
}

class _ProgressTrackerTabState extends State<ProgressTrackerTab> {
  late Future<List<Map<String, dynamic>>> _progressFuture;

  @override
  void initState() {
    super.initState();
    _progressFuture = _fetchAllUsersProgress();
  }

  Future<List<Map<String, dynamic>>> _fetchAllUsersProgress() async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection("users").get();

    List<Map<String, dynamic>> results = [];

    for (var userDoc in usersSnapshot.docs) {
      final userData = userDoc.data();
      final userId = userDoc.id;
      final userName = userData["name"] ?? userId;

      // Load streak info
      final streakDoc = await userDoc.reference
          .collection("learnstreaks")
          .doc("streakData")
          .get();

      final completedArticles = streakDoc.exists
          ? (streakDoc.data()?["completedArticles"] as int? ?? 0)
          : 0;

      final streak =
          streakDoc.exists ? (streakDoc.data()?["streak"] as int? ?? 0) : 0;

      // Load quiz count
      final quizSnapshot =
          await userDoc.reference.collection("quizResults").get();
      final completedQuizzes = quizSnapshot.docs.length;

      results.add({
        "userName": userName,
        "completedArticles": completedArticles,
        "completedQuizzes": completedQuizzes,
        "streak": streak,
      });
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _progressFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        final results = snapshot.data ?? [];
        if (results.isEmpty) {
          return const Center(child: Text("No progress data found"));
        }

        return Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(Colors.deepPurple.withOpacity(0.3)),
                columns: const [
                  DataColumn(
                      label: Text("User Name",
                          style: TextStyle(color: Colors.white))),
                  DataColumn(
                      label: Text("Completed Articles",
                          style: TextStyle(color: Colors.white))),
                  DataColumn(
                      label: Text("Completed Quizzes",
                          style: TextStyle(color: Colors.white))),
                  DataColumn(
                      label: Text("Current Streak",
                          style: TextStyle(color: Colors.white))),
                ],
                rows: results
                    .map(
                      (data) => DataRow(
                        cells: [
                          DataCell(Text(data["userName"],
                              style: const TextStyle(color: Colors.white70))),
                          DataCell(Text("${data["completedArticles"]}",
                              style: const TextStyle(color: Colors.white70))),
                          DataCell(Text("${data["completedQuizzes"]}",
                              style: const TextStyle(color: Colors.white70))),
                          DataCell(Text("${data["streak"]} days",
                              style: const TextStyle(color: Colors.white70))),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// ✅ TAB 3: Daily Challenge (User Side)
// class DailyChallengeTab extends StatefulWidget {
//   const DailyChallengeTab({super.key});

//   @override
//   State<DailyChallengeTab> createState() => _DailyChallengeTabState();
// }

// class _DailyChallengeTabState extends State<DailyChallengeTab> {
//   final List<Map<String, dynamic>> defaultChallenges = const [
//     {"title": "Read 1 AI Article", "desc": "Spend 5 mins reading about AI."},
//     {"title": "Try an AI Tool", "desc": "Experiment with an AI-powered app."},
//     {"title": "Watch an AI Video", "desc": "Watch 1 short AI tutorial."},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _seedChallenges();
//   }

//   /// Seed static challenges in Firebase (only if collection empty)
//   Future<void> _seedChallenges() async {
//     final col = FirebaseFirestore.instance.collection("dailyChallenges");
//     final snapshot = await col.get();
//     if (snapshot.docs.isEmpty) {
//       for (var ch in defaultChallenges) {
//         await col.add(ch);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream:
//           FirebaseFirestore.instance.collection("dailyChallenges").snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final challenges = snapshot.data!.docs;

//         return ListView.builder(
//           itemCount: challenges.length,
//           itemBuilder: (context, index) {
//             final data = challenges[index].data() as Map<String, dynamic>;
//             return Card(
//               margin: const EdgeInsets.all(8),
//               child: ListTile(
//                 leading: const Icon(Icons.flag, color: Colors.deepPurple),
//                 title: Text(data['title'] ?? "Untitled"),
//                 subtitle: Text(data['desc'] ?? ""),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }

class DailyChallengeTab extends StatefulWidget {
  const DailyChallengeTab({super.key});

  @override
  State<DailyChallengeTab> createState() => _DailyChallengeTabState();
}

class _DailyChallengeTabState extends State<DailyChallengeTab> {
  late Future<List<Map<String, dynamic>>> _challengesFuture;

  @override
  void initState() {
    super.initState();
    _challengesFuture = _fetchChallengesForAllUsers();
  }

  Future<List<Map<String, dynamic>>> _fetchChallengesForAllUsers() async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection("users").get();

    List<Map<String, dynamic>> allChallenges = [];

    for (var userDoc in usersSnapshot.docs) {
      final userData = userDoc.data();
      final userName = userData["name"] ?? userDoc.id;

      // Fetch dailyChallenges subcollection for this user
      final challengesSnapshot = await userDoc.reference
          .collection("dailyChallenges")
          .orderBy("createdAt", descending: true)
          .get();

      for (var challengeDoc in challengesSnapshot.docs) {
        final data = challengeDoc.data();
        allChallenges.add({
          "userName": userName,
          "title": data["title"] ?? "-",
          "desc": data["desc"] ?? "-",
          "createdAt": data["createdAt"],
        });
      }
    }

    return allChallenges;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _challengesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        final challenges = snapshot.data ?? [];
        if (challenges.isEmpty) {
          return const Center(child: Text("No challenges available"));
        }

        return Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(Colors.deepPurple.withOpacity(0.3)),
                columns: const [
                  DataColumn(
                      label: Text("User Name",
                          style: TextStyle(color: Colors.white))),
                  DataColumn(
                      label:
                          Text("Title", style: TextStyle(color: Colors.white))),
                  DataColumn(
                      label: Text("Description",
                          style: TextStyle(color: Colors.white))),
                  DataColumn(
                      label: Text("Created At",
                          style: TextStyle(color: Colors.white))),
                ],
                rows: challenges.map((data) {
                  String createdAtText = "-";
                  if (data["createdAt"] != null &&
                      data["createdAt"] is Timestamp) {
                    createdAtText = DateFormat('dd-MMM-yyyy HH:mm')
                        .format((data["createdAt"] as Timestamp).toDate());
                  }

                  return DataRow(cells: [
                    DataCell(Text(data["userName"] ?? "-",
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(data["title"],
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(data["desc"],
                        style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(createdAtText,
                        style: const TextStyle(color: Colors.white70))),
                  ]);
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// -------------------- MEAL PLANNER --------------------
class MealPlannerTab extends StatelessWidget {
  const MealPlannerTab({super.key});

  Future<String> getUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return "Unknown";
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final data = doc.data() ?? {};
    return data['name'] ?? user.uid;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text("No user logged in"));

    return FutureBuilder<String>(
      future: getUserName(),
      builder: (context, nameSnap) {
        if (!nameSnap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final userName = nameSnap.data!;

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('mealPlans')
              .doc('current')
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final docData = snapshot.data!.data() as Map<String, dynamic>?;

            if (docData == null || docData.isEmpty) {
              return const Center(child: Text("No meal plan available"));
            }

            // Flatten the meal plan into a list for the table
            final List<Map<String, String>> mealList = [];
            docData.forEach((mealName, details) {
              mealList.add({
                'meal': mealName,
                'details': details.toString(),
              });
            });

            return LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;

                return Card(
                  color: Colors.transparent,
                  margin: const EdgeInsets.all(12),
                  child: SizedBox(
                    height: isMobile ? 300 : 500, // Vertical scroll height
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                                Colors.deepPurple.withOpacity(0.2)),
                            columns: const [
                              DataColumn(label: Text("User")),
                              DataColumn(label: Text("Meal")),
                              DataColumn(label: Text("Details")),
                            ],
                            rows: mealList
                                .map(
                                  (meal) => DataRow(cells: [
                                    DataCell(Text(userName,
                                        style: const TextStyle(
                                            color: Colors.white70))),
                                    DataCell(Text(meal['meal']!,
                                        style: const TextStyle(
                                            color: Colors.white70))),
                                    DataCell(Text(meal['details']!,
                                        style: const TextStyle(
                                            color: Colors.white70))),
                                  ]),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

/// -------------------- GROCERY LIST --------------------
class GroceryListTab extends StatefulWidget {
  const GroceryListTab({super.key});

  @override
  State<GroceryListTab> createState() => _GroceryListTabState();
}

class _GroceryListTabState extends State<GroceryListTab> {
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();
  final _categoryController = TextEditingController();

  Future<List<Map<String, dynamic>>> _fetchAllGroceryItems() async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection('users').get();
    final List<Map<String, dynamic>> allItems = [];

    for (var userDoc in usersSnapshot.docs) {
      final userData = userDoc.data();
      final userName = userData['name'] ?? userDoc.id;

      final groceriesSnapshot =
          await userDoc.reference.collection('grocery_list').get();

      for (var doc in groceriesSnapshot.docs) {
        final data = doc.data();
        allItems.add({
          'userName': userName,
          'name': data['name'] ?? '',
          'quantity': data['quantity'] ?? 0,
          'category': data['category'] ?? '',
          'bought': data['bought'] ?? false,
          'docRef': doc.reference,
        });
      }
    }

    return allItems;
  }

  Future<void> _addGrocery(String uid) async {
    if (_nameController.text.isEmpty) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('grocery_list')
        .add({
      'name': _nameController.text,
      'quantity': int.tryParse(_qtyController.text) ?? 1,
      'category': _categoryController.text,
      'bought': false,
    });

    _nameController.clear();
    _qtyController.clear();
    _categoryController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchAllGroceryItems(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final allItems = snapshot.data!;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 800),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(Colors.deepPurple.withOpacity(0.2)),
                columns: const [
                  DataColumn(label: Text("User")),
                  DataColumn(label: Text("Item")),
                  DataColumn(label: Text("Quantity")),
                  DataColumn(label: Text("Category")),
                  DataColumn(label: Text("Bought")),
                  DataColumn(label: Text("Actions")),
                ],
                rows: allItems.map((item) {
                  return DataRow(cells: [
                    DataCell(Text(item['userName'])),
                    DataCell(Text(item['name'])),
                    DataCell(Text(item['quantity'].toString())),
                    DataCell(Text(item['category'])),
                    DataCell(Checkbox(
                      value: item['bought'],
                      onChanged: (v) {
                        item['docRef'].update({'bought': v});
                        setState(() {});
                      },
                    )),
                    DataCell(IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        item['docRef'].delete();
                        setState(() {});
                      },
                    )),
                  ]);
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// -------------------- TRACK FOOD & MOOD --------------------
class TrackFoodMoodTab extends StatefulWidget {
  const TrackFoodMoodTab({super.key});

  @override
  State<TrackFoodMoodTab> createState() => _TrackFoodMoodTabState();
}

class _TrackFoodMoodTabState extends State<TrackFoodMoodTab> {
  final _foodController = TextEditingController();
  String _selectedMood = "Happy";

  Future<void> saveEntry() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final entry = {
      'food': _foodController.text.trim(),
      'mood': _selectedMood,
      'calories': 0,
      'date': DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
      'timestamp': FieldValue.serverTimestamp(),
    };
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('mealtrack')
        .add(entry);
    _foodController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text("No user logged in"));

    return FutureBuilder<String>(
      future: getUserName(),
      builder: (context, nameSnap) {
        if (!nameSnap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final userName = nameSnap.data!;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _foodController,
                      decoration: const InputDecoration(labelText: "Food"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _selectedMood,
                    items: ["Happy", "Neutral", "Sad"]
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedMood = v!),
                  ),
                  IconButton(
                    icon: const Icon(Icons.save, color: Colors.green),
                    onPressed: saveEntry,
                  )
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .collection('mealtrack')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snapshot.data!.docs;

                  return ListView(
                    children: items.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return Card(
                        color: Colors.transparent,
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          title: Text("${data['food']} ($userName)"),
                          subtitle:
                              Text("Mood: ${data['mood']} • ${data['date']}"),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(user.uid)
                                  .collection('mealtrack')
                                  .doc(doc.id)
                                  .delete();
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            )
          ],
        );
      },
    );
  }
}

/// -------------------- NUTRITION TIPS --------------------
class NutritionTipsTab extends StatelessWidget {
  const NutritionTipsTab({super.key});

  Future<List<Map<String, dynamic>>> _fetchAllTips() async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection('users').get();
    final List<Map<String, dynamic>> allTips = [];

    for (var userDoc in usersSnapshot.docs) {
      final userData = userDoc.data();
      final userName = userData['name'] ?? userDoc.id;

      final tipsSnapshot =
          await userDoc.reference.collection('favoriteTips').get();

      for (var tipDoc in tipsSnapshot.docs) {
        final data = tipDoc.data();
        allTips.add({
          'userName': userName,
          'title': data['title'] ?? 'No Title',
          'tip': data['tip'] ?? '',
          'docRef': tipDoc.reference,
        });
      }
    }

    return allTips;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchAllTips(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final allTips = snapshot.data!;
        if (allTips.isEmpty) {
          return const Center(child: Text("No tips available"));
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 700),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(Colors.deepPurple.withOpacity(0.2)),
                columns: const [
                  DataColumn(label: Text("User")),
                  DataColumn(label: Text("Tip Title")),
                  DataColumn(label: Text("Tip Details")),
                  DataColumn(label: Text("Actions")),
                ],
                rows: allTips.map((tip) {
                  return DataRow(cells: [
                    DataCell(Text(tip['userName'])),
                    DataCell(Text(tip['title'])),
                    DataCell(Text(tip['tip'])),
                    DataCell(IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        tip['docRef'].delete();
                      },
                    )),
                  ]);
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// -------------------- COMMON HELPER --------------------
Future<String> getUserName() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return "Unknown User";

  final userDoc =
      await FirebaseFirestore.instance.collection("users").doc(user.uid).get();

  return userDoc.data()?["name"] ?? user.email ?? "Unnamed User";
}

// CirclePages

/// ---------------- HELPERS ----------------
Future<String> _getUserNameByUid(String uid) async {
  final doc =
      await FirebaseFirestore.instance.collection('users').doc(uid).get();
  return doc.data()?['name'] ??
      doc.data()?['username'] ??
      doc.data()?['email'] ??
      uid;
}

String _fmt(Timestamp? ts) =>
    ts == null ? '-' : DateFormat('dd-MMM-yyyy HH:mm').format(ts.toDate());

class JoinCircleTab extends StatefulWidget {
  const JoinCircleTab({super.key});

  @override
  State<JoinCircleTab> createState() => _JoinCircleTabState();
}

class _JoinCircleTabState extends State<JoinCircleTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('circles')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final circles = snap.data?.docs ?? [];

          // Filter circles by search query (title or tags)
          final filteredCircles = circles.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final title = (data['name'] ?? '').toString().toLowerCase();
            final tags = ((data['tags'] as List<dynamic>?) ?? [])
                .map((e) => e.toString().toLowerCase())
                .toList();
            return title.contains(_searchQuery) ||
                tags.any((tag) => tag.contains(_searchQuery));
          }).toList();

          return LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;

              return Column(
                children: [
                  // Header + Add Button
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Join Circles',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (user?.email == 'admin@example.com')
                          ElevatedButton.icon(
                            onPressed: () => _showAddCircleDialog(context),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Circle'),
                          ),
                      ],
                    ),
                  ),
                  // Search bar
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search circles by title or tags',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.08),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  // Circles list/grid
                  Expanded(
                    child: isMobile
                        ? ListView.builder(
                            padding: const EdgeInsets.all(8),
                            itemCount: filteredCircles.length,
                            itemBuilder: (_, i) {
                              final d = filteredCircles[i].data()
                                  as Map<String, dynamic>;
                              final members =
                                  (d['members'] as List<dynamic>?)?.length ?? 0;
                              final title = d['name'] ?? '-';
                              return Card(
                                color: Colors.black.withOpacity(0.15),
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                child: ListTile(
                                  title: Text(title,
                                      style:
                                          const TextStyle(color: Colors.white)),
                                  subtitle: Text('Members: $members',
                                      style: const TextStyle(
                                          color: Colors.white70)),
                                  trailing: ElevatedButton(
                                    onPressed: () => _joinCircle(
                                        user, filteredCircles[i].id, title),
                                    child: const Text('Join'),
                                  ),
                                ),
                              );
                            },
                          )
                        : Scrollbar(
                            thumbVisibility: true,
                            child: GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    constraints.maxWidth < 1000 ? 2 : 3,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1.4,
                              ),
                              itemCount: filteredCircles.length,
                              itemBuilder: (_, i) {
                                final d = filteredCircles[i].data()
                                    as Map<String, dynamic>;
                                final members =
                                    (d['members'] as List<dynamic>?)?.length ??
                                        0;
                                final title = d['name'] ?? '-';
                                return Card(
                                  color: Colors.black.withOpacity(0.14),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(title,
                                            style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white)),
                                        const SizedBox(height: 6),
                                        Text('Members: $members',
                                            style: const TextStyle(
                                                color: Colors.white70)),
                                        const Spacer(),
                                        Align(
                                          alignment: Alignment.bottomRight,
                                          child: ElevatedButton(
                                            onPressed: () => _joinCircle(user,
                                                filteredCircles[i].id, title),
                                            child: const Text('Join'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  )
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _joinCircle(User? user, String circleId, String title) async {
    if (user == null) return;

    final name = await _getUserNameByUid(user.uid);
    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('joinedCircles')
        .doc(circleId);

    await userRef.set({
      'joinedAt': FieldValue.serverTimestamp(),
      'desc': 'Joined circle $title',
      'title': title,
      'tags': [],
      'visibility': 'public',
    });

    await FirebaseFirestore.instance.collection('circles').doc(circleId).set({
      'members': FieldValue.arrayUnion([user.uid])
    }, SetOptions(merge: true));
  }

  void _showAddCircleDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Circle'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Circle name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isNotEmpty) {
                await FirebaseFirestore.instance.collection('circles').add({
                  'name': name,
                  'members': [],
                  'tags': [],
                  'createdAt': FieldValue.serverTimestamp(),
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<String> _getUserNameByUid(String uid) async {
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return doc.data()?['name'] ?? 'Anonymous';
  }
}

/// ---------------- ANONYMOUS CHATROOM (User Chat + AI Chat) ----------------
class AnonymousChatRoomTab extends StatefulWidget {
  const AnonymousChatRoomTab({super.key});

  @override
  State<AnonymousChatRoomTab> createState() => _AnonymousChatRoomTabState();
}

class _AnonymousChatRoomTabState extends State<AnonymousChatRoomTab>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _messageCtrl = TextEditingController();

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  Stream<QuerySnapshot> _userChatStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return FirebaseFirestore.instance
          .collection('anonChatRooms')
          .doc('globalRoom')
          .collection('messages')
          .orderBy('timestamp')
          .snapshots();
    }
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(user.uid)
        .collection('conversations')
        .doc('default')
        .collection('messages')
        .orderBy('timestamp')
        .snapshots();
  }

  Stream<QuerySnapshot> _aiChatStream() {
    return FirebaseFirestore.instance
        .collection('aiChats')
        .orderBy('timestamp')
        .snapshots();
  }

  String _fmt(Timestamp? ts) {
    if (ts == null) return '';
    final dt = ts.toDate();
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'User Chat Table'),
            Tab(text: 'AI Chat Table'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildChatTable(stream: _userChatStream(), isAi: false),
              _buildChatTable(stream: _aiChatStream(), isAi: true),
            ],
          ),
        ),
        Container(
          color: Colors.black.withOpacity(0.06),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageCtrl,
                  decoration: const InputDecoration(
                      hintText: 'Type a message', border: InputBorder.none),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Colors.tealAccent),
                onPressed: () async {
                  final txt = _messageCtrl.text.trim();
                  if (txt.isEmpty) return;

                  if (_tabController.index == 0) {
                    await _sendUserMessage(txt);
                  } else {
                    await _sendAiPrompt(txt);
                  }
                  _messageCtrl.clear();
                },
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _buildChatTable(
      {required Stream<QuerySnapshot> stream, required bool isAi}) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snap.data?.docs ?? [];

        if (docs.isEmpty) {
          return const Center(child: Text('No messages yet.'));
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(
                  label:
                      Text('Author', style: TextStyle(color: Colors.white70))),
              DataColumn(
                  label:
                      Text('Message', style: TextStyle(color: Colors.white))),
              DataColumn(
                  label: Text('Time', style: TextStyle(color: Colors.white54))),
              if (true)
                DataColumn(
                    label:
                        Text('Prompt?', style: TextStyle(color: Colors.white))),
            ],
            rows: docs.map((doc) {
              final d = doc.data() as Map<String, dynamic>;
              final author = d['authorName'] ?? d['authorUid'] ?? 'Anonymous';
              final text = d['text'] ?? '';
              final time = d['timestamp'] != null ? _fmt(d['timestamp']) : '';
              final isPrompt = d['isPrompt'] ?? false;

              return DataRow(cells: [
                DataCell(Text(author,
                    style: const TextStyle(color: Colors.white70))),
                DataCell(
                    Text(text, style: const TextStyle(color: Colors.white))),
                DataCell(
                    Text(time, style: const TextStyle(color: Colors.white54))),
                if (isAi)
                  DataCell(Text(isPrompt ? 'Yes' : 'No',
                      style: const TextStyle(color: Colors.tealAccent))),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _sendUserMessage(String text) async {
    final user = FirebaseAuth.instance.currentUser;
    final msg = {
      'text': text,
      'authorUid': user?.uid,
      'authorName':
          user != null ? await _getUserNameByUid(user.uid) : 'Anonymous',
      'timestamp': FieldValue.serverTimestamp(),
    };
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(user.uid)
          .collection('conversations')
          .doc('default')
          .collection('messages')
          .add(msg);
    } else {
      await FirebaseFirestore.instance
          .collection('anonChatRooms')
          .doc('globalRoom')
          .collection('messages')
          .add(msg);
    }
  }

  Future<void> _sendAiPrompt(String text) async {
    await FirebaseFirestore.instance.collection('aiChats').add({
      'text': text,
      'authorName': 'You',
      'timestamp': FieldValue.serverTimestamp(),
      'isPrompt': true,
    });

    await Future.delayed(const Duration(milliseconds: 600));
    await FirebaseFirestore.instance.collection('aiChats').add({
      'text': 'AI Reply to: $text',
      'authorName': 'AI',
      'timestamp': FieldValue.serverTimestamp(),
      'isPrompt': false,
    });
  }

  Future<String> _getUserNameByUid(String uid) async {
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return doc.data()?['name'] ?? 'Anonymous';
  }
}

/// ---------------- BUDDY MATCH FLOW (profiles + likes/dislikes table) ----------------
class BuddyMatchFlowTab extends StatefulWidget {
  const BuddyMatchFlowTab({super.key});

  @override
  State<BuddyMatchFlowTab> createState() => _BuddyMatchFlowTabState();
}

class _BuddyMatchFlowTabState extends State<BuddyMatchFlowTab> {
  final List<Map<String, dynamic>> _profiles = [];
  String _search = '';
  String? _selectedProfileId;
  final int _limit = 20; // pagination page size
  DocumentSnapshot? _lastDoc;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles({bool loadMore = false}) async {
    if (!loadMore) {
      _profiles.clear();
      _lastDoc = null;
      _hasMore = true;
    } else {
      if (!_hasMore || _loadingMore) return;
      _loadingMore = true;
    }

    Query q = FirebaseFirestore.instance
        .collection('users')
        .orderBy('name')
        .limit(_limit);
    if (_lastDoc != null) q = q.startAfterDocument(_lastDoc!);

    final snap = await q.get();
    if (snap.docs.isEmpty) {
      _hasMore = false;
      _loadingMore = false;
      setState(() {});
      return;
    }

    _lastDoc = snap.docs.last;
    final fetched = snap.docs.map((d) {
      final data = d.data() as Map<String, dynamic>? ?? {};
      return {
        'id': d.id,
        'name': data['name'] ?? 'Unknown',
        'age': data['age'] ?? 0,
        'city': data['city'] ?? '',
        'country': data['country'] ?? '',
        'profilePic': data['profilePic'] ?? '',
      };
    }).toList();

    _profiles.addAll(fetched);
    _loadingMore = false;
    setState(() {});
  }

  void _openProfile(String id) {
    setState(() => _selectedProfileId = id);
  }

  Future<Map<String, List<Map<String, dynamic>>>> _fetchLikesAndDislikes(
      String profileId) async {
    final likesSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(profileId)
        .collection('likes')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .get();

    final dislikesSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(profileId)
        .collection('dislikes')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .get();

    final likes = likesSnap.docs.map((d) {
      final data = d.data();
      return {
        'id': d.id,
        'name': data['name'] ?? data['title'] ?? 'Unknown',
        'timestamp': data['timestamp'],
      };
    }).toList();

    final dislikes = dislikesSnap.docs.map((d) {
      final data = d.data();
      return {
        'id': d.id,
        'name': data['name'] ?? data['title'] ?? 'Unknown',
        'timestamp': data['timestamp'],
      };
    }).toList();

    return {'likes': likes, 'dislikes': dislikes};
  }

  Future<List<Map<String, dynamic>>> _fetchLikes(String profileId) async {
    final likesSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(profileId)
        .collection('likes')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .get();
    return likesSnap.docs.map((d) {
      final dat = d.data();
      return {
        'id': d.id,
        'name': dat['name'] ?? dat['title'] ?? 'Unknown',
        'timestamp': dat['timestamp']
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> _fetchDislikes(String profileId) async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(profileId)
        .collection('dislikes')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .get();
    return snap.docs.map((d) {
      final dat = d.data();
      return {
        'id': d.id,
        'name': dat['name'] ?? dat['title'] ?? 'Unknown',
        'timestamp': dat['timestamp']
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isMobile = constraints.maxWidth < 800;

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search profiles by name'),
                    onChanged: (v) => setState(() => _search = v.toLowerCase()),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _loadProfiles(loadMore: true),
                  child: const Text('Load more'),
                )
              ],
            ),
          ),
          Expanded(
            child: isMobile
                ? ListView(
                    padding: const EdgeInsets.all(8),
                    children: _profiles
                        .where((p) => p['name'].toLowerCase().contains(_search))
                        .map((p) {
                      return Card(
                        color: Colors.black.withOpacity(0.12),
                        child: ListTile(
                          leading: CircleAvatar(
                              backgroundImage: p['profilePic'] != ''
                                  ? NetworkImage(p['profilePic'])
                                  : null,
                              child: p['profilePic'] == ''
                                  ? const Icon(Icons.person)
                                  : null),
                          title: Text(p['name'],
                              style: const TextStyle(color: Colors.white)),
                          subtitle: Text("${p['age']} yrs • ${p['city']}",
                              style: const TextStyle(color: Colors.white70)),
                          onTap: () => _openProfile(p['id']),
                        ),
                      );
                    }).toList(),
                  )
                : Row(
                    children: [
                      // Left: profiles grid/list
                      Flexible(
                        flex: 2,
                        child: Scrollbar(
                          thumbVisibility: true,
                          child: GridView.builder(
                            padding: const EdgeInsets.all(8),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount:
                                  constraints.maxWidth < 1200 ? 2 : 3,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 1.1,
                            ),
                            itemCount: _profiles
                                .where((p) =>
                                    p['name'].toLowerCase().contains(_search))
                                .length,
                            itemBuilder: (_, idx) {
                              final p = _profiles
                                  .where((p) =>
                                      p['name'].toLowerCase().contains(_search))
                                  .toList()[idx];
                              return Card(
                                color: Colors.black.withOpacity(0.12),
                                child: InkWell(
                                  onTap: () => _openProfile(p['id']),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                          radius: 36,
                                          backgroundImage: p['profilePic'] != ''
                                              ? NetworkImage(p['profilePic'])
                                              : null,
                                          child: p['profilePic'] == ''
                                              ? const Icon(Icons.person)
                                              : null),
                                      const SizedBox(height: 8),
                                      Text(p['name'],
                                          style: const TextStyle(
                                              color: Colors.white)),
                                      Text("${p['age']} • ${p['city']}",
                                          style: const TextStyle(
                                              color: Colors.white70)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      // Right: likes/dislikes for selected profile
                      Flexible(
                        flex: 1,
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: _selectedProfileId == null
                              ? const Center(
                                  child: Text(
                                    'Select profile to view likes/dislikes',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                )
                              : FutureBuilder<
                                  Map<String, List<Map<String, dynamic>>>>(
                                  future: _fetchLikesAndDislikes(
                                      _selectedProfileId!),
                                  builder: (context, snap) {
                                    if (!snap.hasData) {
                                      return const Center(
                                          child: CircularProgressIndicator());
                                    }

                                    final likes = snap.data!['likes']!;
                                    final dislikes = snap.data!['dislikes']!;

                                    // Combine likes/dislikes with a type
                                    final rows = [
                                      ...likes
                                          .map((e) => {...e, 'type': 'Like'}),
                                      ...dislikes.map(
                                          (e) => {...e, 'type': 'Dislike'}),
                                    ];

                                    if (rows.isEmpty) {
                                      return const Center(
                                        child: Text(
                                          'No Likes/Dislikes found',
                                          style:
                                              TextStyle(color: Colors.white70),
                                        ),
                                      );
                                    }

                                    return SingleChildScrollView(
                                      scrollDirection: Axis.vertical,
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: DataTable(
                                          headingRowColor:
                                              WidgetStateProperty.all(Colors
                                                  .deepPurple
                                                  .withOpacity(0.2)),
                                          columns: const [
                                            DataColumn(label: Text('Name')),
                                            DataColumn(label: Text('Type')),
                                            DataColumn(
                                                label: Text('Timestamp')),
                                          ],
                                          rows: rows.map((r) {
                                            final ts =
                                                r['timestamp'] as Timestamp?;
                                            final formatted = ts != null
                                                ? DateFormat(
                                                        'dd-MMM-yyyy HH:mm')
                                                    .format(ts.toDate())
                                                : '-';
                                            return DataRow(cells: [
                                              DataCell(Text(r['name'],
                                                  style: const TextStyle(
                                                      color: Colors.white70))),
                                              DataCell(Text(r['type'],
                                                  style: const TextStyle(
                                                      color: Colors.white70))),
                                              DataCell(Text(formatted,
                                                  style: const TextStyle(
                                                      color: Colors.white70))),
                                            ]);
                                          }).toList(),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      )
                    ],
                  ),
          ),
        ],
      );
    });
  }
}

/// ---------------- MOOD WALL (with likes/comments pagination & search) ----------------
class MoodWallTab extends StatefulWidget {
  const MoodWallTab({super.key});

  @override
  State<MoodWallTab> createState() => _MoodWallTabState();
}

class _MoodWallTabState extends State<MoodWallTab> {
  final int _pageSize = 12;
  DocumentSnapshot? _lastDoc;
  bool _loading = false;
  bool _hasMore = true;
  final List<Map<String, dynamic>> _posts = [];
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  Future<void> _loadPage() async {
    if (!_hasMore || _loading) return;
    _loading = true;

    try {
      Query q = FirebaseFirestore.instance
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .limit(_pageSize);

      if (_lastDoc != null) q = q.startAfterDocument(_lastDoc!);

      final snap = await q.get();

      if (snap.docs.isEmpty) {
        _hasMore = false;
        _loading = false;
        setState(() {});
        return;
      }

      // convert each DocumentSnapshot into Map with safe defaults
      final fetched = await Future.wait(snap.docs.map((doc) async {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        final likesSnap = await doc.reference.collection('likes').get();
        final commentsSnap = await doc.reference.collection('comments').get();

        return {
          'id': doc.id,
          'text': (data['text'] ?? '').toString(),
          'emoji': (data['emoji'] ?? '').toString(),
          'authorName': (data['authorName'] ?? 'Unknown').toString(),
          'imageUrl': (data['imageUrl'] ?? '').toString(),
          'likesCount': likesSnap.docs.length,
          'commentsCount': commentsSnap.docs.length,
          'createdAt': data['createdAt'] as Timestamp?,
        };
      }));

      _posts.addAll(fetched);
      _lastDoc = snap.docs.last;
      _loading = false;
      setState(() {});
    } catch (e) {
      _loading = false;
      debugPrint("Error loading posts: $e");
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search + Load more
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search posts...'),
                  onChanged: (v) => setState(() => _search = v.toLowerCase()),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                  onPressed: _loadPage, child: const Text('Load more')),
            ],
          ),
        ),

        Expanded(
          child: LayoutBuilder(builder: (context, constraints) {
            final cross = constraints.maxWidth < 600
                ? 2
                : constraints.maxWidth < 1000
                    ? 3
                    : 4;

            // filter posts by search
            final filtered = _posts.where((p) {
              final text = p['text'].toString().toLowerCase();
              final author = p['authorName'].toString().toLowerCase();
              return text.contains(_search) || author.contains(_search);
            }).toList();

            if (filtered.isEmpty && !_hasMore && _posts.isEmpty) {
              return const Center(
                  child: Text('No posts found',
                      style: TextStyle(color: Colors.white70)));
            }

            return Scrollbar(
              thumbVisibility: true,
              child: GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cross,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.85,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final post = filtered[i];

                  return Card(
                    color: Colors.black.withOpacity(0.14),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          if (post['imageUrl'] != null &&
                              post['imageUrl'].isNotEmpty)
                            Image.network(post['imageUrl'],
                                height: 90, fit: BoxFit.cover),
                          const SizedBox(height: 6),
                          Text(
                            post['text'],
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Text(post['emoji'],
                              style: const TextStyle(fontSize: 22)),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('By: ${post['authorName']}',
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12)),
                              Text('❤ ${post['likesCount']}',
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text('💬 ${post['commentsCount']}',
                                style: const TextStyle(
                                    color: Colors.white38, fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        )
      ],
    );
  }
}

// FeedBack
class FeedbackAdminPage extends StatefulWidget {
  const FeedbackAdminPage({super.key});

  @override
  State<FeedbackAdminPage> createState() => _FeedbackAdminPageState();
}

class _FeedbackAdminPageState extends State<FeedbackAdminPage> {
  final TextEditingController _replyController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // 🔹 Add `seen` field automatically if missing
    FirebaseFirestore.instance.collection('feedbacks').get().then((snapshot) {
      for (var doc in snapshot.docs) {
        if (!doc.data().containsKey('seen')) {
          doc.reference.set({'seen': false}, SetOptions(merge: true));
        }
      }
    });

    // 🔹 Mark unseen feedback as seen when admin opens the page
    FirebaseFirestore.instance
        .collection('feedbacks')
        .where('seen', isEqualTo: false)
        .get()
        .then((snapshot) {
      for (var doc in snapshot.docs) {
        doc.reference.update({'seen': true});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("User Feedback")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('feedbacks')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No feedback yet."));
          }

          final feedbackDocs = snapshot.data!.docs;

          return LayoutBuilder(
            builder: (context, constraints) {
              bool isMobile = constraints.maxWidth < 600;

              if (isMobile) {
                /// 🔹 Mobile UI → List Cards
                return ListView.builder(
                  itemCount: feedbackDocs.length,
                  itemBuilder: (context, index) {
                    final doc = feedbackDocs[index];
                    final data = doc.data() as Map<String, dynamic>? ?? {};

                    final email = data['email']?.toString() ?? "Unknown";
                    final feedbackText = data['feedback']?.toString() ?? "";
                    final rating = (data['rating'] ?? 0).toInt();
                    final replyText = data['reply']?.toString() ?? "";
                    final createdAt = _formatDate(data['timestamp']);
                    final repliedAt = _formatDate(data['repliedAt']);

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(feedbackText),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("From: $email"),
                            Row(
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  i < rating ? Icons.star : Icons.star_border,
                                  color: Colors.amber,
                                  size: 18,
                                ),
                              ),
                            ),
                            Text("Submitted: $createdAt"),
                            replyText.isNotEmpty
                                ? Text("Admin reply: $replyText\n($repliedAt)")
                                : const Text("No reply yet"),
                          ],
                        ),
                        trailing: IconButton(
                          icon:
                              const Icon(Icons.reply, color: Colors.deepPurple),
                          onPressed: () =>
                              _showReplyDialog(doc, email, replyText),
                        ),
                      ),
                    );
                  },
                );
              } else {
                /// 🔹 Desktop/Tablet UI → DataTable
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      Colors.deepPurple.withOpacity(0.2),
                    ),
                    columns: const [
                      DataColumn(label: Text("Email")),
                      DataColumn(label: Text("Feedback")),
                      DataColumn(label: Text("Rating")),
                      DataColumn(label: Text("Submitted At")),
                      DataColumn(label: Text("Reply")),
                      DataColumn(label: Text("Replied At")),
                      DataColumn(label: Text("Actions")),
                    ],
                    rows: feedbackDocs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>? ?? {};
                      final email = data['email']?.toString() ?? "Unknown";
                      final feedbackText = data['feedback']?.toString() ?? "";
                      final rating = (data['rating'] ?? 0).toInt();
                      final replyText = data['reply']?.toString() ?? "";
                      final createdAt = _formatDate(data['timestamp']);
                      final repliedAt = _formatDate(data['repliedAt']);

                      return DataRow(
                        cells: [
                          DataCell(Text(email)),
                          DataCell(Text(feedbackText)),
                          DataCell(Row(
                            children: List.generate(
                              5,
                              (i) => Icon(
                                i < rating ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 16,
                              ),
                            ),
                          )),
                          DataCell(Text(createdAt)),
                          DataCell(
                              Text(replyText.isNotEmpty ? replyText : "-")),
                          DataCell(
                              Text(replyText.isNotEmpty ? repliedAt : "-")),
                          DataCell(
                            IconButton(
                              icon: const Icon(Icons.reply,
                                  color: Colors.deepPurple),
                              onPressed: () =>
                                  _showReplyDialog(doc, email, replyText),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }

  /// 🔹 Reply dialog
  void _showReplyDialog(
      QueryDocumentSnapshot doc, String email, String existingReply) {
    _replyController.text = existingReply;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reply to $email"),
        content: TextField(
          controller: _replyController,
          decoration: const InputDecoration(hintText: "Type your reply..."),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('feedbacks')
                  .doc(doc.id)
                  .update({
                'reply': _replyController.text,
                'repliedAt': FieldValue.serverTimestamp(),
              });

              Navigator.pop(context);
            },
            child: const Text("Send Reply"),
          ),
        ],
      ),
    );
  }

  /// 🔹 Date formatter
  String _formatDate(dynamic ts) {
    if (ts is Timestamp) {
      return DateFormat("dd-MMM-yyyy HH:mm").format(ts.toDate());
    }
    return "-";
  }
}

class PremiumAdminPage extends StatefulWidget {
  const PremiumAdminPage({super.key});

  @override
  State<PremiumAdminPage> createState() => _PremiumAdminPageState();
}

class _PremiumAdminPageState extends State<PremiumAdminPage> {
  @override
  void initState() {
    super.initState();

    // 🔹 Add `seen` field automatically if missing
    FirebaseFirestore.instance
        .collection('premium_requests')
        .get()
        .then((snapshot) {
      for (var doc in snapshot.docs) {
        if (!doc.data().containsKey('seen')) {
          doc.reference.set({'seen': false}, SetOptions(merge: true));
        }
      }
    });

    // 🔹 Mark unseen premium requests as seen
    FirebaseFirestore.instance
        .collection('premium_requests')
        .where('seen', isEqualTo: false)
        .get()
        .then((snapshot) {
      for (var doc in snapshot.docs) {
        doc.reference.update({'seen': true});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Premium Requests")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('premium_requests')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snapshot.data!.docs;

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final data = requests[index];
              final userId = data['userId'];
              final planType = data['plan_type'];
              final status = data['status'];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text('User: $userId'),
                  subtitle: Text('Plan: $planType\nStatus: $status'),
                  trailing: status == 'Pending'
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon:
                                  const Icon(Icons.check, color: Colors.green),
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('premium_requests')
                                    .doc(data.id) // ✅ correct doc id
                                    .update({'status': 'Approved'});

                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(userId) // ✅ user doc update with uid
                                    .set({
                                  'plan_type': planType,
                                  'is_premium': true,
                                  'upgradedAt': FieldValue.serverTimestamp(),
                                }, SetOptions(merge: true));
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('premium_requests')
                                    .doc(data.id) // ✅ correct doc id
                                    .update({'status': 'Rejected'});
                              },
                            ),
                          ],
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class PremiumStatusWidget extends StatelessWidget {
  const PremiumStatusWidget({super.key});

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
        if (!snapshot.hasData) return const SizedBox();
        final data = snapshot.data!;
        if (!data.exists) return const SizedBox();

        // ✅ Cast Object? → Map<String, dynamic>
        final docData = data.data() as Map<String, dynamic>;
        final status = docData['status'] ?? 'Pending';

        if (status == 'Pending') {
          return const Text(
            'Your premium request is in process...',
            style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
          );
        } else if (status == 'Approved') {
          return const Text(
            'Your premium request has been approved! 🎉',
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
          );
        } else if (status == 'Rejected') {
          return const Text(
            'Your premium request was rejected.',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          );
        } else {
          return const SizedBox();
        }
      },
    );
  }
}

class PremiumStatusNotifier extends StatefulWidget {
  final Widget child;
  const PremiumStatusNotifier({super.key, required this.child});

  @override
  State<PremiumStatusNotifier> createState() => _PremiumStatusNotifierState();
}

class _PremiumStatusNotifierState extends State<PremiumStatusNotifier> {
  // late final String uid;
  String? uid;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      uid = user.uid;
      _listenPremiumStatus();
    }
  }

  void _listenPremiumStatus() {
    if (uid == null) return; // ✅ safeguard

    FirebaseFirestore.instance
        .collection('premium_requests')
        .doc(uid)
        .snapshots()
        .listen((doc) {
      if (!doc.exists) return;
      final status = doc.data()?['status'];
      if (status == 'Approved') {
        _showSnackBar("Your Premium request has been approved! 🎉");
      } else if (status == 'Rejected') {
        _showSnackBar("Your Premium request has been rejected.");
      }
    });
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

// class DashboardContent extends StatelessWidget {
//   const DashboardContent({super.key});

//   Future<Map<String, dynamic>> fetchDashboardData() async {
//     final firestore = FirebaseFirestore.instance;

//     // ✅ Total registered users
//     final usersSnapshot = await firestore.collection('users').get();
//     final totalUsers = usersSnapshot.docs.length;

//     // ✅ Active users (last login filter)
//     final now = DateTime.now();
//     final today = usersSnapshot.docs
//         .where(
//           (doc) =>
//               (doc['last_login'] as Timestamp?)?.toDate().day == now.day &&
//               (doc['last_login'] as Timestamp?)?.toDate().month == now.month &&
//               (doc['last_login'] as Timestamp?)?.toDate().year == now.year,
//         )
//         .length;

//     final thisWeek = usersSnapshot.docs.where((doc) {
//       final loginTs = doc.data().containsKey('last_login')
//           ? doc['last_login'] as Timestamp?
//           : null;
//       final login = loginTs?.toDate();
//       if (login == null) return false;
//       return login.isAfter(now.subtract(const Duration(days: 7)));
//     }).length;

//     final thisMonth = usersSnapshot.docs.where((doc) {
//       final loginTs = doc.data().containsKey('last_login')
//           ? doc['last_login'] as Timestamp?
//           : null;
//       final login = loginTs?.toDate();
//       if (login == null) return false;
//      return login.month == now.month && login.year == now.year;
//     }).length;

//     // ✅ Engagement data (logs)
//     final logsSnapshot = await firestore.collection('logs').get();
//     Map<String, int> engagement = {
//       "MindSpace": 0,
//       "FlowZone": 0,
//       "EatRight": 0,
//       "Circle": 0,
//       "GrowHub": 0,
//       "ArtGallery": 0,
//     };

//     for (var log in logsSnapshot.docs) {
//       final data = log.data();
//       final app = data['app_name'] ?? '';
//       if (engagement.containsKey(app)) {
//         engagement[app] = engagement[app]! + 1;
//       }
//     }

//     return {
//       "totalUsers": totalUsers,
//       "today": today,
//       "thisWeek": thisWeek,
//       "thisMonth": thisMonth,
//       "engagement": engagement,
//     };
//   }

//   @override
// Widget build(BuildContext context) {
//   return Container(
//     color: const Color(0xFF121212),
//     child: SafeArea(
//       child: FutureBuilder<Map<String, dynamic>>(
//         future: fetchDashboardData(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final data = snapshot.data!;
//           final engagement = data["engagement"] as Map<String, int>;

//           return LayoutBuilder(
//             builder: (context, constraints) {
//               return SingleChildScrollView(
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(minHeight: constraints.maxHeight),
//                   child: IntrinsicHeight(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // 🔍 Top Search Bar
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 16,
//                             vertical: 12,
//                           ),
//                           child: TextField(
//                             decoration: InputDecoration(
//                               hintText: 'Search user, logs, or modules...',
//                               hintStyle:
//                                   const TextStyle(color: Colors.white60),
//                               prefixIcon: const Icon(Icons.search,
//                                   color: Colors.white70),
//                               filled: true,
//                               fillColor: Colors.white.withOpacity(0.08),
//                               contentPadding:
//                                   const EdgeInsets.symmetric(vertical: 14),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(30),
//                                 borderSide: BorderSide.none,
//                               ),
//                             ),
//                             style: const TextStyle(color: Colors.white),
//                           ),
//                         ),

//                         // 🧠 Dashboard Header
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: Text(
//                             'Admin Dashboard',
//                             style: GoogleFonts.poppins(
//                               fontSize: 26,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 20),

//                         // 💡 Cards
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: LayoutBuilder(
//                             builder: (context, constraints) {
//                               double width = constraints.maxWidth;
//                               int count =
//                                   width > 900 ? 3 : (width > 600 ? 2 : 1);
//                               return Wrap(
//                                 spacing: 16,
//                                 runSpacing: 16,
//                                 children: List.generate(3, (index) {
//                                   return AnimatedContainer(
//                                     duration:
//                                         const Duration(milliseconds: 300),
//                                     curve: Curves.easeInOut,
//                                     width:
//                                         (width - (count - 1) * 16) / count,
//                                     child: _DashboardCard(
//                                       icon: [
//                                         Icons.people,
//                                         Icons.book,
//                                         Icons.mood,
//                                       ][index],
//                                       title: [
//                                         'Active Users',
//                                         'Journal Entries',
//                                         'Mood Logs',
//                                       ][index],
//                                       count: [
//                                          data["totalUsers"] ?? 0,
//                                          data["today"] ?? 0,
//                                         data["thisMonth"] ?? 0,
//                                       ][index],
//                                       gradient: [
//                                         [Colors.tealAccent, Colors.teal],
//                                         [
//                                           Colors.deepPurpleAccent,
//                                           Colors.deepPurple,
//                                         ],
//                                         [
//                                           Colors.orangeAccent,
//                                           Colors.deepOrange
//                                         ],
//                                       ][index],
//                                     ),
//                                   );
//                                 }),
//                               );
//                             },
//                           ),
//                         ),

//                         const SizedBox(height: 30),

//                         // 📊 Chart
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: Container(
//                             height: 300,
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.05),
//                               borderRadius: BorderRadius.circular(16),
//                             ),
//                             child: BarChart(
//                               BarChartData(
//                                 alignment: BarChartAlignment.spaceAround,
//                                 borderData: FlBorderData(show: false),
//                                 titlesData: FlTitlesData(
//                                   bottomTitles: AxisTitles(
//                                     sideTitles: SideTitles(
//                                       showTitles: true,
//                                       getTitlesWidget: (value, meta) {
//                                         final keys =
//                                             engagement.keys.toList();
//                                         if (value.toInt() < 0 ||
//                                             value.toInt() >= keys.length) {
//                                           return const SizedBox.shrink();
//                                         }
//                                         return Text(
//                                           keys[value.toInt()],
//                                           style: const TextStyle(
//                                             color: Colors.white,
//                                             fontSize: 10,
//                                           ),
//                                         );
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                                 barGroups: engagement.entries.toList().asMap().entries.map((entry) {
//                                   final index = entry.key;
//                                   final e = entry.value;
//                                   return BarChartGroupData(
//                                     x: index,
//                                     barRods: [
//                                       BarChartRodData(
//                                         toY: e.value.toDouble(),
//                                         color: Colors.tealAccent,
//                                         width: 20,
//                                       ),
//                                     ],
//                                   );
//                                 }).toList(),

//                               ),
//                             ),
//                           ),
//                         ),

//                         const SizedBox(height: 30),

//                         // 🟣 Mood Trend
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: Text(
//                             "Mood Trend",
//                             style: GoogleFonts.poppins(
//                               fontSize: 20,
//                               fontWeight: FontWeight.w500,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: MoodTrendChart(
//                             uid:
//                                 FirebaseAuth.instance.currentUser?.uid ?? '',
//                           ),
//                         ),

//                         const SizedBox(height: 30),

//                         // ⚡ Quick Stats Cards
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: Wrap(
//                             spacing: 16,
//                             runSpacing: 16,
//                             children: engagement.entries.map((e) {
//                               return _DashboardCard(
//                                 icon: Icons.apps,
//                                 title: e.key,
//                                 count: e.value,
//                                 gradient: [
//                                   Colors.purpleAccent,
//                                   Colors.deepPurple
//                                 ],
//                               );
//                             }).toList(),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     ),
//   );
// }
// }

// // ✅ Dashboard Card with Animated Count
// class _DashboardCard extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final int count;
//   final List<Color> gradient;

//   const _DashboardCard({
//     required this.icon,
//     required this.title,
//     required this.count,
//     required this.gradient,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: gradient,
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: gradient.last.withOpacity(0.3),
//             blurRadius: 10,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             backgroundColor: Colors.white.withOpacity(0.2),
//             radius: 28,
//             child: Icon(icon, color: Colors.white, size: 28),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 TweenAnimationBuilder<int>(
//                   tween: IntTween(begin: 0, end: count),
//                   duration: const Duration(seconds: 2),
//                   builder: (context, value, child) {
//                     return Text(
//                       '$value',
//                       style: GoogleFonts.poppins(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   title,
//                   style: GoogleFonts.poppins(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ✅ Mood Trend Chart
// class MoodTrendChartBox extends StatelessWidget {
//   final List<FlSpot> moodSpots;
//   final List<String> labels; // optional x-axis labels
//   const MoodTrendChartBox({
//     super.key,
//     required this.moodSpots,
//     this.labels = const [],
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 220,
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       padding: const EdgeInsets.all(16),
//       child: LineChart(
//         LineChartData(
//           titlesData: FlTitlesData(
//             show: labels.isNotEmpty,
//             bottomTitles: AxisTitles(
//               sideTitles: SideTitles(
//                 showTitles: labels.isNotEmpty,
//                 interval: 1,
//                 getTitlesWidget: (value, meta) {
//                   int idx = value.toInt();
//                   return labels.asMap().containsKey(idx)
//                       ? Padding(
//                           padding: const EdgeInsets.only(top: 8),
//                           child: Text(
//                             labels[idx],
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 10,
//                             ),
//                           ),
//                         )
//                       : const SizedBox.shrink();
//                 },
//               ),
//             ),
//             leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
//             rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
//             topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
//           ),
//           borderData: FlBorderData(show: false),
//           gridData: FlGridData(show: false),
//           lineBarsData: [
//             LineChartBarData(
//               isCurved: true,
//               gradient: const LinearGradient(
//                 colors: [Colors.tealAccent, Colors.teal],
//               ),
//               spots: moodSpots,
//               dotData: FlDotData(show: false),
//               belowBarData: BarAreaData(
//                 show: true,
//                 gradient: LinearGradient(
//                   colors: [
//                     Colors.tealAccent.withOpacity(0.2),
//                     Colors.teal.withOpacity(0.1),
//                   ],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ✅ Mood Trend Chart Widget
// class MoodTrendChart extends StatelessWidget {
//   final String uid;
//   const MoodTrendChart({super.key, required this.uid});

//   Future<List<FlSpot>> _fetchMoodData() async {
//     final snapshot = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(uid)
//         .collection('mood_logs')
//         .orderBy('timestamp', descending: false)
//         .get();

//     List<FlSpot> spots = [];
//     for (int i = 0; i < snapshot.docs.length; i++) {
//       final mood = (snapshot.docs[i].data())['mood'];
//       final moodVal = mood is num ? mood.toDouble() : 0.0;
//       spots.add(FlSpot(i.toDouble(), moodVal));
//     }
//     return spots;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<List<FlSpot>>(
//       future: _fetchMoodData(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         return Container(
//           height: 220,
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.08),
//             borderRadius: BorderRadius.circular(16),
//           ),
//           padding: const EdgeInsets.all(16),
//           child: LineChart(
//             LineChartData(
//               gridData: FlGridData(show: false),
//               borderData: FlBorderData(show: false),
//               titlesData: FlTitlesData(show: false),
//               lineBarsData: [
//                 LineChartBarData(
//                   isCurved: true,
//                   spots: snapshot.data!,
//                   color: Colors.tealAccent,
//                   belowBarData: BarAreaData(
//                     show: true,
//                     color: Colors.tealAccent.withOpacity(0.2),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class UserEngagementChartBox extends StatelessWidget {
//   const UserEngagementChartBox({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         children: [
//           /// ====================== Chart Section ======================
//           SizedBox(
//             height: 220,
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('logs')
//                   .orderBy('timestamp', descending: false)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 if (snapshot.hasError) {
//                   return Center(
//                     child: Text(
//                       "Error: ${snapshot.error}",
//                       style: const TextStyle(color: Colors.red),
//                     ),
//                   );
//                 }

//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                   return const Center(child: Text("No logs found"));
//                 }

//                 final docs = snapshot.data!.docs;

//                 final Map<String, int> dayCounts = {
//                   'Mon': 0,
//                   'Tue': 0,
//                   'Wed': 0,
//                   'Thu': 0,
//                   'Fri': 0,
//                   'Sat': 0,
//                   'Sun': 0,
//                 };

//                 for (var doc in docs) {
//                   final data = doc.data() as Map<String, dynamic>? ?? {};
//                   final ts = data['timestamp'] as Timestamp?;
//                   if (ts != null) {
//                     final date = ts.toDate();
//                     final weekday = date.weekday;
//                     final dayName = [
//                       'Mon',
//                       'Tue',
//                       'Wed',
//                       'Thu',
//                       'Fri',
//                       'Sat',
//                       'Sun',
//                     ][weekday - 1];
//                     dayCounts[dayName] = (dayCounts[dayName] ?? 0) + 1;
//                   }
//                 }

//                 final labels = dayCounts.keys.toList();
//                 final values = dayCounts.values.toList();

//                 return BarChart(
//                   BarChartData(
//                     titlesData: FlTitlesData(
//                       leftTitles: AxisTitles(
//                         sideTitles: SideTitles(showTitles: false),
//                       ),
//                       rightTitles: AxisTitles(
//                         sideTitles: SideTitles(showTitles: false),
//                       ),
//                       topTitles: AxisTitles(
//                         sideTitles: SideTitles(showTitles: false),
//                       ),
//                       bottomTitles: AxisTitles(
//                         sideTitles: SideTitles(
//                           showTitles: true,
//                           getTitlesWidget: (value, meta) {
//                             if (value.toInt() < labels.length) {
//                               return Text(
//                                 labels[value.toInt()],
//                                 style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 12,
//                                 ),
//                               );
//                             }
//                             return const SizedBox();
//                           },
//                         ),
//                       ),
//                     ),
//                     borderData: FlBorderData(show: false),
//                     gridData: FlGridData(show: false),
//                     barGroups: [
//                       for (int i = 0; i < labels.length; i++)
//                         BarChartGroupData(
//                           x: i,
//                           barRods: [
//                             BarChartRodData(
//                               toY: values[i].toDouble(),
//                               gradient: const LinearGradient(
//                                 colors: [
//                                   Colors.deepPurpleAccent,
//                                   Colors.deepPurple,
//                                 ],
//                                 begin: Alignment.bottomCenter,
//                                 end: Alignment.topCenter,
//                               ),
//                               borderRadius: BorderRadius.circular(6),
//                               width: 16,
//                             ),
//                           ],
//                         ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),

//           const SizedBox(height: 20),

//           /// ====================== User Table Section ======================
//           const Text(
//             "All Users",
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 10),

//           // Expanded(
//           SizedBox(
//           height: 300,
//           child: SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('users')
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//                 if (snapshot.hasError) {
//                   return Center(
//                     child: Text(
//                       "Error: ${snapshot.error}",
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   );
//                 }
//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                   return const Center(child: Text("No users found"));
//                 }

//                 final users = snapshot.data!.docs;

//                 // 🔹 Extract all keys (fields) from first user for table columns
//                 final allFields = users
//                     .map((doc) => (doc.data() as Map<String, dynamic>).keys)
//                     .expand((keys) => keys)
//                     .toSet()
//                     .toList();

//                 return SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: DataTable(
//                     headingRowColor: WidgetStateProperty.all(
//                       Colors.deepPurple.withOpacity(0.3),
//                     ),
//                     columnSpacing: 20,
//                     columns: [
//                       ...allFields.map(
//                         (field) => DataColumn(
//                           label: Text(
//                             field,
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                       const DataColumn(
//                         label: Text(
//                           "Actions",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                     rows: users.map((doc) {
//                       final user = doc.data() as Map<String, dynamic>;
//                       return DataRow(
//                         cells: [
//                           ...allFields.map(
//                             (field) => DataCell(
//                               Text(
//                                 user[field]?.toString() ?? "-",
//                                 style: const TextStyle(color: Colors.white70),
//                               ),
//                             ),
//                           ),
//                           DataCell(
//                             Row(
//                               children: [
//                                 IconButton(
//                                   icon: const Icon(
//                                     Icons.edit,
//                                     color: Colors.amber,
//                                   ),
//                                   onPressed: () {
//                                     _showEditDialog(context, doc.id, user);
//                                   },
//                                 ),
//                                 IconButton(
//                                   icon: const Icon(
//                                     Icons.delete,
//                                     color: Colors.red,
//                                   ),
//                                   onPressed: () async {
//                                     await FirebaseFirestore.instance
//                                         .collection('users')
//                                         .doc(doc.id)
//                                         .delete();
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       );
//                     }).toList(),
//                   ),
//                 );
//               },
//             ),
//           ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// ====================== Edit Dialog ======================
//   void _showEditDialog(
//     BuildContext context,
//     String docId,
//     Map<String, dynamic> user,
//   ) {
//     final controllers = <String, TextEditingController>{};

//     user.forEach((key, value) {
//       controllers[key] = TextEditingController(text: value?.toString() ?? "");
//     });

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           backgroundColor: Colors.grey[900],
//           title: const Text("Edit User", style: TextStyle(color: Colors.white)),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: controllers.entries.map((entry) {
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 5),
//                   child: TextField(
//                     controller: entry.value,
//                     style: const TextStyle(color: Colors.white),
//                     decoration: InputDecoration(
//                       labelText: entry.key,
//                       labelStyle: const TextStyle(color: Colors.white70),
//                       filled: true,
//                       fillColor: Colors.white10,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//           actions: [
//             TextButton(
//               child: const Text(
//                 "Cancel",
//                 style: TextStyle(color: Colors.white70),
//               ),
//               onPressed: () => Navigator.pop(context),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.deepPurple,
//               ),
//               child: const Text("Save"),
//               onPressed: () async {
//                 final updatedData = {
//                   for (var entry in controllers.entries)
//                     entry.key: entry.value.text,
//                 };
//                 await FirebaseFirestore.instance
//                     .collection('users')
//                     .doc(docId)
//                     .update(updatedData);
//                 Navigator.pop(context);
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// class MindSpaceAdminPage extends StatelessWidget {
//   const MindSpaceAdminPage({super.key});

//   Future<int> _getCount(String path) async {
//   final snapshot = await FirebaseFirestore.instance
//       .collection(path) // 👈 agar root collection hai
//       .get();
//   return snapshot.docs.length;
// }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("MindSpace Dashboard")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             const Text(
//               "Total Counts Overview",
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 20),
//             Expanded(
//               child: GridView(
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   mainAxisSpacing: 16,
//                   crossAxisSpacing: 16,
//                   childAspectRatio: 2.5,
//                 ),
//                 children: [
//                   _buildCountCard("Mood Tracker", "moodTracker"),
//                   _buildCountCard("Journaling", "journalEntries"),
//                   _buildCountCard("Emotional Reset", "breathingSession"),
//                   _buildCountCard("Ambient Sounds", "soundsPlayed"),
//                   _buildCountCard("Guided Meditations", "guidedMeditations"),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildCountCard(String title, String collectionName) {
//     return FutureBuilder<int>(
//       future: _getCount(collectionName),
//       builder: (context, snapshot) {
//         int count = snapshot.data ?? 0;
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return Card(
//             color: Colors.deepPurple.withOpacity(0.2),
//             child: const Center(child: CircularProgressIndicator()),
//           );
//         }
//         return Card(
//           color: Colors.deepPurple.withOpacity(0.2),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   "$count",
//                   style: const TextStyle(
//                     fontSize: 28,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(title, style: const TextStyle(color: Colors.white70)),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// /// Mood Tracker
// class MoodTrackerTab extends StatelessWidget {
//   const MoodTrackerTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         _buildSectionTitle("Mood Tracker Logs"),
//         const SizedBox(height: 10),
//         SizedBox(
//         height: 400,
//           child: StreamBuilder<QuerySnapshot>(
//             stream: FirebaseFirestore.instance
//                 .collectionGroup('moodEntries')
//                 .orderBy('timestamp', descending: true)
//                 .snapshots(),
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//               if (snapshot.hasError) {
//                 return Center(
//                   child: Text(
//                     "Error: ${snapshot.error}",
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 );
//               }
//               if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                 return const Center(child: Text("No mood entries found"));
//               }

//               final moodDocs = snapshot.data!.docs;

//               // 🔹 Extract all fields for columns
//               final allFields = <String>[
//                 'userId',
//                 'emoji',
//                 'label',
//                 'timestamp',
//               ];

//               return SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: DataTable(
//                   headingRowColor: WidgetStateProperty.all(
//                     Colors.deepPurple.withOpacity(0.3),
//                   ),
//                   columns: [
//                     ...allFields.map(
//                       (field) => DataColumn(
//                         label: Text(
//                           field,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const DataColumn(
//                       label: Text(
//                         "Actions",
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ],
//                   rows: moodDocs.map((doc) {
//                     final data = doc.data() as Map<String, dynamic>? ?? {};
//                     final userId = doc.reference.parent.parent?.id ?? "-";
//                     final emoji = data['emoji'] ?? "-";
//                     final label = data['label'] ?? "-";
//                     final ts = data['timestamp'] as Timestamp?;
//                     final timestamp = ts != null
//                         ? DateFormat('dd-MMM-yyyy HH:mm').format(ts.toDate())
//                         : "-";

//                     return DataRow(
//                       cells: [
//                         DataCell(
//                           Text(
//                             userId,
//                             style: const TextStyle(color: Colors.white70),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             emoji,
//                             style: const TextStyle(color: Colors.white70),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             label,
//                             style: const TextStyle(color: Colors.white70),
//                           ),
//                         ),
//                         DataCell(
//                           Text(
//                             timestamp,
//                             style: const TextStyle(color: Colors.white70),
//                           ),
//                         ),
//                         DataCell(
//                           Row(
//                             children: [
//                               IconButton(
//                                 icon: const Icon(
//                                   Icons.edit,
//                                   color: Colors.amber,
//                                 ),
//                                 onPressed: () {
//                                   // TODO: Implement edit functionality
//                                 },
//                               ),
//                               IconButton(
//                                 icon: const Icon(
//                                   Icons.delete,
//                                   color: Colors.red,
//                                 ),
//                                 onPressed: () async {
//                                   await doc.reference.delete();
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     );
//                   }).toList(),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: Text(
//         title,
//         style: const TextStyle(
//           color: Colors.white,
//           fontSize: 18,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
// }

// /// Journaling
// class JournalingTab extends StatelessWidget {
//   const JournalingTab({super.key});

//   Future<List<List<String>>> fetchJournalEntries() async {
//     final snapshot = await FirebaseFirestore.instance.collection("users").get();

//     List<List<String>> entries = [];

//     for (var userDoc in snapshot.docs) {
//       final journals = await userDoc.reference
//           .collection("journalEntries")
//           .get();

//       for (var journal in journals.docs) {
//         final data = journal.data();
//         final ts = data["time"];
//         String timeString = "-";
//         if (ts is Timestamp) {
//           timeString = DateFormat('dd-MMM-yyyy HH:mm').format(ts.toDate());
//         } else if (ts is String) {
//           timeString = ts;
//         }
//         entries.add([
//           userDoc.id, // User UID (or replace with name if stored)
//           data["title"] ?? "No Title",
//           // data["time"] ?? "", // readable string time
//           timeString,
//         ]);
//       }
//     }

//     return entries;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<List<List<String>>>(
//       future: fetchJournalEntries(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         if (!snapshot.hasData || snapshot.data!.isEmpty) {
//           return const Center(child: Text("No journal entries found."));
//         }

//         return ListView(
//           children: [
//             _buildSectionTitle("Journaling Entries"),
//             _buildTable(["User", "Title", "Date"], snapshot.data!),
//           ],
//         );
//       },
//     );
//   }
// }

// /// 🔹 Dummy UI helpers (replace with your actual ones)
// Widget _buildSectionTitle(String title) {
//   return Padding(
//     padding: const EdgeInsets.all(12.0),
//     child: Text(
//       title,
//       style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//     ),
//   );
// }

// Widget _buildTable(List<String> headers, List<List<String>> rows) {
//   return DataTable(
//     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
//     rows: rows
//         .map(
//           (row) =>
//               DataRow(cells: row.map((cell) => DataCell(Text(cell))).toList()),
//         )
//         .toList(),
//   );
// }

// /// Emotional Reset
// class EmotionalResetTab extends StatelessWidget {
//   const EmotionalResetTab({super.key});

//   Future<List<Map<String, dynamic>>> _fetchSessions() async {
//     final List<Map<String, dynamic>> sessions = [];

//     // Get all users
//     final usersSnapshot = await FirebaseFirestore.instance
//         .collection("users")
//         .get();

//     for (var userDoc in usersSnapshot.docs) {
//       final uid = userDoc.id;
//       final userName = userDoc.data()["name"] ?? "Unknown"; // user name field

//       // Fetch that user's breathing sessions
//       final sessionSnapshot = await FirebaseFirestore.instance
//           .collection("users")
//           .doc(uid)
//           .collection("breathingSession")
//           .get();

//       for (var session in sessionSnapshot.docs) {
//         sessions.add({
//           "user": userName,
//           "exercise": "Breathing Exercise", // static since only 1 type?
//           "date": (session["timestamp"] is Timestamp)
//           ? (session["timestamp"] as Timestamp).toDate()
//           : null,
//           "duration": session["duration"] ?? 0,
//         });
//       }
//     }

//     return sessions;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<List<Map<String, dynamic>>>(
//       future: _fetchSessions(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         if (snapshot.hasError) {
//           return Center(
//             child: Text(
//               "Error: ${snapshot.error}",
//               style: const TextStyle(color: Colors.red),
//             ),
//           );
//         }

//         final sessions = snapshot.data ?? [];

//         if (sessions.isEmpty) {
//           return const Center(child: Text("No sessions found"));
//         }

//         return ListView(
//           children: [
//             _buildSectionTitle("Emotional Reset Sessions"),
//             _buildTable(
//               ["User", "Exercise", "Date"],
//               sessions
//                   .map((s) {
//                     return [
//                       s["user"]?.toString() ?? "Unknown",
//                       s["exercise"]?.toString() ?? "Unknown",
//                       s["date"] != null
//                         ? DateFormat('dd-MMM-yyyy').format(s["date"])
//                         : "Unknown",
//                       // s["date"] != null
//                       //     ? "${(s["date"] as DateTime).day}-${(s["date"] as DateTime).month}-${(s["date"] as DateTime).year}"
//                       //     : "Unknown",
//                     ];
//                   })
//                   .toList()
//                   .cast<List<String>>(),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(12.0),
//               child: Text(
//                 "Total Sessions: ${sessions.length}",
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.all(12.0),
//       child: Text(
//         title,
//         style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//       ),
//     );
//   }

//   Widget _buildTable(List<String> headers, List<List<String>> rows) {
//     return DataTable(
//       columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
//       rows: rows
//           .map(
//             (row) => DataRow(
//               cells: row.map((cell) => DataCell(Text(cell))).toList(),
//             ),
//           )
//           .toList(),
//     );
//   }
// }

// /// Ambient Sounds
// class AmbientSoundsTab extends StatefulWidget {
//   const AmbientSoundsTab({super.key});

//   @override
//   State<AmbientSoundsTab> createState() => _AmbientSoundsTabState();
// }

// class _AmbientSoundsTabState extends State<AmbientSoundsTab> {
//   final List<Map<String, dynamic>> _sound = [
//     {
//       'id': '1',
//       'title': 'Ocean Breeze',
//       'description': 'Feel the salty wind as ocean waves gently roll in.',
//       'asset': 'assets/sounds/waves.mp3',
//       'category': 'Nature',
//       'duration': '5',
//       'is_premium': false, // ✅ Free
//     },
//     {
//       'id': '2',
//       'title': 'Rainfall',
//       'description': 'Hear steady raindrops on a quiet night.',
//       'asset': 'assets/sounds/rain.mp3',
//       'category': 'Rain',
//       'duration': '4',
//       'is_premium': false, // ✅ Free
//     },
//     {
//       'id': '3',
//       'title': 'Forest Birds',
//       'description': 'Morning chirps in a sunlit forest.',
//       'asset': 'assets/sounds/forest.mp3',
//       'category': 'Nature',
//       'duration': '6',
//       'is_premium': false, // ✅ Free
//     },
//     {
//       'id': '4',
//       'title': 'Rainforest Retreat',
//       'description': 'Soft rain through green leaves and distant birds.',
//       'asset': 'assets/sounds/rainforest_retreat.mp3',
//       'category': 'Rain',
//       'duration': '7',
//       'is_premium': true, // 🔒 Premium
//     },
//     {
//       'id': '5',
//       'title': 'Ocean Waves',
//       'description': 'Gentle waves under a starry sky.',
//       'asset': 'assets/sounds/ocean_waves.mp3',
//       'category': 'Nature',
//       'duration': '5',
//       'is_premium': true, // 🔒 Premium
//     },
//     {
//       'id': '6',
//       'title': 'Mountain Breeze',
//       'description': 'Cool breeze through pine trees.',
//       'asset': 'assets/sounds/mountain_breeze.mp3',
//       'category': 'Nature',
//       'duration': '4',
//       'is_premium': true, // 🔒 Premium
//     },
//     {
//       'id': '7',
//       'title': 'Night Calm',
//       'description': 'Soft tones for peaceful sleep.',
//       'asset': 'assets/sounds/night_calm.mp3',
//       'category': 'Sleep',
//       'duration': '8',
//       'is_premium': true, // 🔒 Premium
//     },
//   ];

//   @override
//   void initState() {
//     super.initState();
//     seedSounds(); // 👈 yahan call karna hai
//   }

//   Future<void> seedSounds() async {
//     final collection = FirebaseFirestore.instance.collection("sounds");

//     final snapshot = await collection.get();

//     if (snapshot.docs.isEmpty) {
//       for (var sound in _sound) {
//         await collection.add(sound);
//       }
//       debugPrint("✅ Sounds seeded successfully!");
//     } else {
//       debugPrint("⚡ Sounds already exist, skipping seeding.");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ListView(
//       padding: const EdgeInsets.all(16),
//       children: [
//         _buildSectionTitle("🎵 Ambient Sounds"),
//         _buildSoundTable(context),

//         const SizedBox(height: 30),

//         _buildSectionTitle("⭐ Favorite Sounds"),
//         _buildFavoriteTable(context),
//       ],
//     );
//   }

//   /// 🔹 Section Title
//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Text(
//         title,
//         style: const TextStyle(
//           color: Colors.white,
//           fontSize: 20,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }

//   /// 🔹 Ambient Sounds Table (Admin CRUD)
//   Widget _buildSoundTable(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         ElevatedButton.icon(
//           icon: const Icon(Icons.add),
//           label: const Text("Add New Sound"),
//           style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
//           onPressed: () => _showAddEditDialog(context),
//         ),
//         const SizedBox(height: 10),

//         StreamBuilder<QuerySnapshot>(
//           stream: FirebaseFirestore.instance.collection("sounds").snapshots(),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             }
//             if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//               return const Center(
//                 child: Text(
//                   "No sounds found",
//                   style: TextStyle(color: Colors.white70),
//                 ),
//               );
//             }

//             final sounds = snapshot.data!.docs;

//             return SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: DataTable(
//                 headingRowColor: WidgetStateProperty.all(
//                   Colors.deepPurple.withOpacity(0.3),
//                 ),
//                 columns: const [
//                   DataColumn(
//                     label: Text(
//                       "Title",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   DataColumn(
//                     label: Text(
//                       "Category",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   DataColumn(
//                     label: Text(
//                       "Duration",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   DataColumn(
//                     label: Text(
//                       "Premium",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   DataColumn(
//                     label: Text(
//                       "Actions",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ],
//                 rows: sounds.map((doc) {
//                   final sound = doc.data() as Map<String, dynamic>? ?? {};
//                   return DataRow(
//                     cells: [
//                       DataCell(
//                         Text(
//                           sound["title"] ?? "-",
//                           style: const TextStyle(color: Colors.white70),
//                         ),
//                       ),
//                       DataCell(
//                         Text(
//                           sound["category"] ?? "-",
//                           style: const TextStyle(color: Colors.white70),
//                         ),
//                       ),
//                       DataCell(
//                         Text(
//                           "${sound["duration"] ?? "-"} min",
//                           style: const TextStyle(color: Colors.white70),
//                         ),
//                       ),
//                       DataCell(
//                         Text(
//                           sound["is_premium"] == true ? "Yes" : "No",
//                           style: const TextStyle(color: Colors.white70),
//                         ),
//                       ),
//                       DataCell(
//                         Row(
//                           children: [
//                             IconButton(
//                               icon: const Icon(Icons.edit, color: Colors.amber),
//                               onPressed: () => _showAddEditDialog(
//                                 context,
//                                 docId: doc.id,
//                                 existingData: sound,
//                               ),
//                             ),
//                             IconButton(
//                               icon: const Icon(Icons.delete, color: Colors.red),
//                               onPressed: () async {
//                                 await FirebaseFirestore.instance
//                                     .collection("sounds")
//                                     .doc(doc.id)
//                                     .delete();
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   );
//                 }).toList(),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }

//   /// 🔹 Favorite Sounds Table (User-specific)
//   Widget _buildFavoriteTable(BuildContext context) {
//     const String userId =
//         "demoUserId123"; // TODO: replace with FirebaseAuth.instance.currentUser!.uid

//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection("users")
//           .doc(userId)
//           .collection("favorite")
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//           return const Center(
//             child: Text(
//               "No favorites yet",
//               style: TextStyle(color: Colors.white70),
//             ),
//           );
//         }

//         final favorites = snapshot.data!.docs;

//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             headingRowColor: WidgetStateProperty.all(
//               Colors.deepPurple.withOpacity(0.3),
//             ),
//             columns: const [
//               DataColumn(
//                 label: Text(
//                   "Title",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   "Category",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   "Actions",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ],
//             rows: favorites.map((doc) {
//               final fav = doc.data() as Map<String, dynamic>;
//               return DataRow(
//                 cells: [
//                   DataCell(
//                     Text(
//                       fav["title"] ?? "-",
//                       style: const TextStyle(color: Colors.white70),
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       fav["category"] ?? "-",
//                       style: const TextStyle(color: Colors.white70),
//                     ),
//                   ),
//                   DataCell(
//                     Row(
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.edit, color: Colors.amber),
//                           onPressed: () => _showAddEditDialog(
//                             context,
//                             docId: doc.id,
//                             existingData: fav,
//                             isFavorite: true,
//                             userId: userId,
//                           ),
//                         ),
//                         IconButton(
//                           icon: const Icon(Icons.delete, color: Colors.red),
//                           onPressed: () async {
//                             await FirebaseFirestore.instance
//                                 .collection("users")
//                                 .doc(userId)
//                                 .collection("favorite")
//                                 .doc(doc.id)
//                                 .delete();
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }

//   /// 🔹 Add/Edit Dialog for Sounds or Favorites
//   void _showAddEditDialog(
//     BuildContext context, {
//     String? docId,
//     Map<String, dynamic>? existingData,
//     bool isFavorite = false,
//     String? userId,
//   }) {
//     final titleController = TextEditingController(
//       text: existingData?["title"] ?? "",
//     );
//     final categoryController = TextEditingController(
//       text: existingData?["category"] ?? "",
//     );
//     final durationController = TextEditingController(
//       text: existingData?["duration"]?.toString() ?? "",
//     );
//     bool isPremium = existingData?["is_premium"] ?? false;

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           backgroundColor: Colors.grey[900],
//           title: Text(
//             docId == null ? "Add Sound" : "Edit Sound",
//             style: const TextStyle(color: Colors.white),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               children: [
//                 TextField(
//                   controller: titleController,
//                   style: const TextStyle(color: Colors.white),
//                   decoration: const InputDecoration(
//                     labelText: "Title",
//                     labelStyle: TextStyle(color: Colors.white70),
//                   ),
//                 ),
//                 TextField(
//                   controller: categoryController,
//                   style: const TextStyle(color: Colors.white),
//                   decoration: const InputDecoration(
//                     labelText: "Category",
//                     labelStyle: TextStyle(color: Colors.white70),
//                   ),
//                 ),
//                 TextField(
//                   controller: durationController,
//                   style: const TextStyle(color: Colors.white),
//                   decoration: const InputDecoration(
//                     labelText: "Duration (min)",
//                     labelStyle: TextStyle(color: Colors.white70),
//                   ),
//                 ),
//                 Row(
//                   children: [
//                     StatefulBuilder(
//                       builder: (context, setStateSB) {
//                         return Checkbox(
//                           value: isPremium,
//                           onChanged: (v) {
//                             setStateSB(() {
//                               isPremium = v ?? false;
//                             });
//                           },
//                         );
//                       },
//                     ),
//                     const Text(
//                       "Premium",
//                       style: TextStyle(color: Colors.white70),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               child: const Text(
//                 "Cancel",
//                 style: TextStyle(color: Colors.white70),
//               ),
//               onPressed: () => Navigator.pop(context),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.deepPurple,
//               ),
//               child: const Text("Save"),
//               onPressed: () async {
//                 final soundData = {
//                   "title": titleController.text,
//                   "category": categoryController.text,
//                   "duration": durationController.text,
//                   "is_premium": isPremium,
//                 };

//                 if (isFavorite && userId != null) {
//                   final favRef = FirebaseFirestore.instance
//                       .collection("users")
//                       .doc(userId)
//                       .collection("favorite");
//                   if (docId == null) {
//                     await favRef.add(soundData);
//                   } else {
//                     await favRef.doc(docId).update(soundData);
//                   }
//                 } else {
//                   final soundRef = FirebaseFirestore.instance.collection(
//                     "sounds",
//                   );
//                   if (docId == null) {
//                     await soundRef.add(soundData);
//                   } else {
//                     await soundRef.doc(docId).update(soundData);
//                   }
//                 }

//                 Navigator.pop(context);
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// /// Guided Meditations (Nested Tabs inside)

// class GuidedMeditationsTab extends StatelessWidget {
//   const GuidedMeditationsTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 4, // 4 sub-tabs
//       child: Scaffold(
//         appBar: AppBar(
//           automaticallyImplyLeading: false,
//           backgroundColor: Colors.deepPurple,
//           title: const TabBar(
//             isScrollable: true,
//             tabs: [
//               Tab(text: "Morning Calm"),
//               Tab(text: "Stress Relief"),
//               Tab(text: "Gratitude Flow"),
//               Tab(text: "Nighttime Serenity"),
//             ],
//           ),
//         ),
//         body: TabBarView(
//           children: const [
//             MeditationTab(session: "Morning Calm"),
//             MeditationTab(session: "Stress Relief"),
//             MeditationTab(session: "Gratitude Flow"),
//             MeditationTab(session: "Nighttime Serenity"),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class MeditationTab extends StatelessWidget {
//   final String session;
//   const MeditationTab({super.key, required this.session});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         _buildSectionTitle("$session Sessions"),
//         const SizedBox(height: 10),

//         Expanded(
//           child: StreamBuilder<QuerySnapshot>(
//             stream: FirebaseFirestore.instance
//                 .collectionGroup('meditation_progress')
//                 .where('title', isEqualTo: session)
//                 .orderBy('completedAt', descending: true)
//                 .snapshots(),
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//               if (snapshot.hasError) {
//                 return Center(
//                   child: Text(
//                     "Error: ${snapshot.error}",
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 );
//               }
//               if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                 return const Center(
//                   child: Text("No meditation sessions found"),
//                 );
//               }

//               final docs = snapshot.data!.docs;
//               final sessionCount = docs.length;

//               final allFields = ['title', 'duration', 'stepsCompleted'];

//               return Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.all(8.0),
//                     child: Text(
//                       "Total Sessions: $sessionCount",
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   Expanded(
//                     child: SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: DataTable(
//                         headingRowColor: WidgetStateProperty.all(
//                           Colors.deepPurple.withOpacity(0.3),
//                         ),
//                         columns: [
//                           DataColumn(
//                             label: Text(
//                               'User ID',
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                           ...allFields.map(
//                             (field) => DataColumn(
//                               label: Text(
//                                 field,
//                                 style: const TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           DataColumn(
//                             label: Text(
//                               'Completed At',
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                           const DataColumn(
//                             label: Text(
//                               'Actions',
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                         rows: docs.map((doc) {
//                           final data = doc.data() as Map<String, dynamic>;
//                           final userId = doc.reference.parent.parent?.id ?? "-";
//                           final title = data['title'] ?? "-";
//                           final duration = data['duration']?.toString() ?? "-";
//                           final stepsCompleted =
//                               data['stepsCompleted']?.toString() ?? "-";
//                               String completedAt = "-";
//                               if (data['completedAt'] is Timestamp) {
//                                 completedAt = DateFormat('dd-MMM-yyyy HH:mm')
//                                     .format((data['completedAt'] as Timestamp).toDate());
//                               } else if (data['completedAt'] is String) {
//                                 completedAt = data['completedAt'];
//                               }

//                           // final completedAt = data['completedAt'] != null
//                           //     ? DateFormat('dd-MMM-yyyy HH:mm').format(
//                           //         (data['completedAt'] as Timestamp).toDate(),
//                           //       )
//                           //     : "-";

//                           return DataRow(
//                             cells: [
//                               DataCell(
//                                 Text(
//                                   userId,
//                                   style: const TextStyle(color: Colors.white70),
//                                 ),
//                               ),
//                               DataCell(
//                                 Text(
//                                   title,
//                                   style: const TextStyle(color: Colors.white70),
//                                 ),
//                               ),
//                               DataCell(
//                                 Text(
//                                   duration,
//                                   style: const TextStyle(color: Colors.white70),
//                                 ),
//                               ),
//                               DataCell(
//                                 Text(
//                                   stepsCompleted,
//                                   style: const TextStyle(color: Colors.white70),
//                                 ),
//                               ),
//                               DataCell(
//                                 Text(
//                                   completedAt,
//                                   style: const TextStyle(color: Colors.white70),
//                                 ),
//                               ),
//                               DataCell(
//                                 Row(
//                                   children: [
//                                     IconButton(
//                                       icon: const Icon(
//                                         Icons.edit,
//                                         color: Colors.amber,
//                                       ),
//                                       onPressed: () {
//                                         _showEditDialog(context, doc);
//                                       },
//                                     ),
//                                     IconButton(
//                                       icon: const Icon(
//                                         Icons.delete,
//                                         color: Colors.red,
//                                       ),
//                                       onPressed: () async {
//                                         await doc.reference.delete();
//                                       },
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           );
//                         }).toList(),
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   void _showEditDialog(BuildContext context, QueryDocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>;
//     final titleController = TextEditingController(text: data['title'] ?? '');
//     final durationController = TextEditingController(
//       text: data['duration']?.toString() ?? '',
//     );
//     final stepsController = TextEditingController(
//       text: data['stepsCompleted']?.toString() ?? '',
//     );

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: Colors.deepPurple[700],
//         title: const Text(
//           'Edit Meditation',
//           style: TextStyle(color: Colors.white),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: titleController,
//               style: const TextStyle(color: Colors.white),
//               decoration: const InputDecoration(
//                 labelText: 'Title',
//                 labelStyle: TextStyle(color: Colors.white70),
//               ),
//             ),
//             TextField(
//               controller: durationController,
//               style: const TextStyle(color: Colors.white),
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(
//                 labelText: 'Duration',
//                 labelStyle: TextStyle(color: Colors.white70),
//               ),
//             ),
//             TextField(
//               controller: stepsController,
//               style: const TextStyle(color: Colors.white),
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(
//                 labelText: 'Steps Completed',
//                 labelStyle: TextStyle(color: Colors.white70),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(color: Colors.white70),
//             ),
//           ),
//           TextButton(
//             onPressed: () async {
//               await doc.reference.update({
//                 'title': titleController.text,
//                 'duration': int.tryParse(durationController.text) ??
//               double.tryParse(durationController.text) ??
//               0,
//               'stepsCompleted': int.tryParse(stepsController.text) ??
//                     double.tryParse(stepsController.text) ??
//                     0,
//               });
//               Navigator.pop(context);
//             },
//             child: const Text('Save', style: TextStyle(color: Colors.amber)),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class FeedbackAdminPage extends StatefulWidget {
//   const FeedbackAdminPage({super.key});

//   @override
//   State<FeedbackAdminPage> createState() => _FeedbackAdminPageState();
// }

// class _FeedbackAdminPageState extends State<FeedbackAdminPage> {
//   final TextEditingController _replyController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("User Feedback")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance.collection('feedback').snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final feedbackDocs = snapshot.data!.docs;

//           if (feedbackDocs.isEmpty) {
//             return const Center(child: Text("No feedback yet."));
//           }

//           return ListView.builder(
//             itemCount: feedbackDocs.length,
//             itemBuilder: (context, index) {
//               final doc = feedbackDocs[index];
//               final data = doc.data() as Map<String, dynamic>? ?? {};
//               final user = data['user']?.toString() ?? "Unknown";
//               final feedbackText = data['feedback']?.toString() ?? "";
//               final replyText = data['reply']?.toString() ?? "";

//               return Card(
//                 margin: const EdgeInsets.all(8),
//                 child: ListTile(
//                   title: Text("$user: $feedbackText"),
//                   subtitle: replyText.isNotEmpty
//                       ? Text("Admin reply: $replyText")
//                       : const Text("No reply yet"),
//                   trailing: IconButton(
//                     icon: const Icon(Icons.reply),
//                     onPressed: () {
//                       _replyController.text = replyText;
//                       showDialog(
//                         context: context,
//                         builder: (context) => AlertDialog(
//                           title: Text("Reply to $user"),
//                           content: TextField(
//                             controller: _replyController,
//                             decoration: const InputDecoration(
//                               hintText: "Type your reply...",
//                             ),
//                             maxLines: 3,
//                           ),
//                           actions: [
//                             TextButton(
//                               onPressed: () => Navigator.pop(context),
//                               child: const Text("Cancel"),
//                             ),
//                             ElevatedButton(
//                               onPressed: () async {
//                                 await FirebaseFirestore.instance
//                                     .collection('feedback')
//                                     .doc(data['uid'])
//                                     .update({
//                                       'reply': _replyController.text,
//                                       'repliedAt': FieldValue.serverTimestamp(),
//                                     });

//                                 Navigator.pop(context);
//                               },
//                               child: const Text("Send Reply"),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

// class PremiumAdminPage extends StatelessWidget {
//   const PremiumAdminPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Premium Requests")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection('premium_requests')
//             .orderBy('createdAt', descending: true)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           final requests = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: requests.length,
//             itemBuilder: (context, index) {
//               final data = requests[index];
//               final userId = data['userId'];
//               final planType = data['plan_type'];
//               final status = data['status'];

//               return Card(
//                 margin: const EdgeInsets.all(8),
//                 child: ListTile(
//                   title: Text('User: $userId'),
//                   subtitle: Text('Plan: $planType\nStatus: $status'),
//                   trailing: status == 'Pending'
//                       ? Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             IconButton(
//                               icon: const Icon(
//                                 Icons.check,
//                                 color: Colors.green,
//                               ),
//                               onPressed: () async {
//                                 await FirebaseFirestore.instance
//                                     .collection('premium_requests')
//                                     .doc(data.id) // ✅ correct doc id
//                                     .update({'status': 'Approved'});

//                                 await FirebaseFirestore.instance
//                                     .collection('users')
//                                     .doc(userId) // ✅ user doc update with uid
//                                     .set({
//                                       'plan_type': planType,
//                                       'is_premium': true,
//                                       'upgradedAt':
//                                           FieldValue.serverTimestamp(),
//                                     }, SetOptions(merge: true));
//                               },
//                             ),
//                             IconButton(
//                               icon: const Icon(Icons.close, color: Colors.red),
//                               onPressed: () async {
//                                 await FirebaseFirestore.instance
//                                     .collection('premium_requests')
//                                     .doc(data.id) // ✅ correct doc id
//                                     .update({'status': 'Rejected'});
//                               },
//                             ),
//                           ],
//                         )
//                       : null,
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

// class PremiumStatusWidget extends StatelessWidget {
//   const PremiumStatusWidget({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return const SizedBox();

//     return StreamBuilder<DocumentSnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('premium_requests')
//           .doc(user.uid)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const SizedBox();
//         final data = snapshot.data!;
//         if (!data.exists) return const SizedBox();

//         // ✅ Cast Object? → Map<String, dynamic>
//         final docData = data.data() as Map<String, dynamic>;
//         final status = docData['status'] ?? 'Pending';

//         if (status == 'Pending') {
//           return const Text(
//             'Your premium request is in process...',
//             style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
//           );
//         } else if (status == 'Approved') {
//           return const Text(
//             'Your premium request has been approved! 🎉',
//             style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
//           );
//         } else if (status == 'Rejected') {
//           return const Text(
//             'Your premium request was rejected.',
//             style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
//           );
//         } else {
//           return const SizedBox();
//         }
//       },
//     );
//   }
// }

// class PremiumStatusNotifier extends StatefulWidget {
//   final Widget child;
//   const PremiumStatusNotifier({super.key, required this.child});

//   @override
//   State<PremiumStatusNotifier> createState() => _PremiumStatusNotifierState();
// }

// class _PremiumStatusNotifierState extends State<PremiumStatusNotifier> {
//   // late final String uid;
//   String? uid;

//   @override
//   void initState() {
//     super.initState();
//     final user = FirebaseAuth.instance.currentUser;
//     if (user != null) {
//       uid = user.uid;
//       _listenPremiumStatus();
//     }
//   }

//   StreamSubscription<DocumentSnapshot>? _sub;

// void _listenPremiumStatus() {
//   _sub = FirebaseFirestore.instance
//       .collection('premium_requests')
//       .doc(uid)
//       .snapshots()
//       .listen((doc) {
//         final data = doc.data() ?? {};
//         final status = data['status'];
//         if (status == 'Approved') {
//           _showSnackBar("Your Premium request has been approved! 🎉");
//         } else if (status == 'Rejected') {
//           _showSnackBar("Your Premium request has been rejected.");
//         }
//       });
// }

// @override
// void dispose() {
//   _sub?.cancel();
//   super.dispose();
// }

//   void _showSnackBar(String message) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return widget.child;
//   }
// }

// class FlowZoneAdminPage extends StatelessWidget {
//   const FlowZoneAdminPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 3,
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text("FlowZone Dashboard"),
//           bottom: const TabBar(
//             isScrollable: true,
//             tabs: [
//               Tab(text: "Smart ToDo"),
//               Tab(text: "Pomodoro"),
//               Tab(text: "AI Tips"),
//             ],
//           ),
//         ),
//         body: const TabBarView(
//           children: [SmartToDoTab(), PomodoroTab(), AITipsTab()],
//         ),
//       ),
//     );
//   }
// }

// //
// // ✅ Smart ToDo Tab
// //
// class SmartToDoTab extends StatelessWidget {
//   const SmartToDoTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance.collection("users").snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         if (snapshot.hasError) {
//           return Center(
//             child: Text(
//               "Error: ${snapshot.error}",
//               style: const TextStyle(color: Colors.red),
//             ),
//           );
//         }

//         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//           return const Center(child: Text("No users found"));
//         }

//         final users = snapshot.data!.docs;

//         int totalTasks = 0;

//         // Build a list of DataTables for each user
//         List<Widget> userTables = [];

//         for (var userDoc in users) {
//           final uid = userDoc.id;

//           userTables.add(
//             StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection("users")
//                   .doc(uid)
//                   .collection("smart_tasks")
//                   .snapshots(),
//               builder: (context, taskSnap) {
//                 if (taskSnap.connectionState == ConnectionState.waiting) {
//                   return const SizedBox();
//                 }
//                 if (!taskSnap.hasData || taskSnap.data!.docs.isEmpty) {
//                   return const SizedBox();
//                 }

//                 final tasks = taskSnap.data!.docs;
//                 totalTasks += tasks.length;

//                 return Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: DataTable(
//                       headingRowColor: WidgetStateProperty.all(
//                         Colors.deepPurple.withOpacity(0.3),
//                       ),
//                       columns: const [
//                         DataColumn(
//                           label: Text(
//                             "User",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                         DataColumn(
//                           label: Text(
//                             "Task",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                         DataColumn(
//                           label: Text(
//                             "Category",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                         DataColumn(
//                           label: Text(
//                             "Done",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                         DataColumn(
//                           label: Text(
//                             "Date",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                         DataColumn(
//                           label: Text(
//                             "Actions",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                       ],
//                       rows: tasks.map((taskDoc) {
//                         final data = taskDoc.data() as Map<String, dynamic>;
//                         final taskText = data['text'] ?? '-';
//                         final category = data['category'] ?? '-';
//                         final done = data['done'] == true ? "Yes" : "No";
//                         final dateTime = data['dateTime'] != null
//                             ? DateFormat(
//                                 'dd-MMM-yyyy HH:mm',
//                               ).format((data['dateTime'] as Timestamp).toDate())
//                             : "-";

//                         return DataRow(
//                           cells: [
//                             DataCell(
//                               Text(
//                                 uid,
//                                 style: const TextStyle(color: Colors.white70),
//                               ),
//                             ),
//                             DataCell(
//                               Text(
//                                 taskText,
//                                 style: const TextStyle(color: Colors.white70),
//                               ),
//                             ),
//                             DataCell(
//                               Text(
//                                 category,
//                                 style: const TextStyle(color: Colors.white70),
//                               ),
//                             ),
//                             DataCell(
//                               Text(
//                                 done,
//                                 style: const TextStyle(color: Colors.white70),
//                               ),
//                             ),
//                             DataCell(
//                               Text(
//                                 dateTime,
//                                 style: const TextStyle(color: Colors.white70),
//                               ),
//                             ),
//                             DataCell(
//                               Row(
//                                 children: [
//                                   IconButton(
//                                     icon: const Icon(
//                                       Icons.edit,
//                                       color: Colors.amber,
//                                     ),
//                                     onPressed: () {
//                                       _showEditDialog(context, taskDoc);
//                                     },
//                                   ),
//                                   IconButton(
//                                     icon: const Icon(
//                                       Icons.delete,
//                                       color: Colors.red,
//                                     ),
//                                     onPressed: () async {
//                                       await taskDoc.reference.delete();
//                                     },
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           );
//         }

//         return Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Text(
//                 "Total Users: ${users.length} | Total Tasks: $totalTasks",
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//             Expanded(child: ListView(children: userTables)),
//           ],
//         );
//       },
//     );
//   }

//   void _showEditDialog(BuildContext context, QueryDocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>? ?? {};
//     final textController = TextEditingController(text: data['text'] ?? '');
//     final categoryController = TextEditingController(
//       text: data['category'] ?? '',
//     );
//     final doneController = TextEditingController(
//       text: data['done'] == true ? 'true' : 'false',
//     );

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: Colors.deepPurple[700],
//         title: const Text('Edit Task', style: TextStyle(color: Colors.white)),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: textController,
//               decoration: const InputDecoration(
//                 labelText: 'Task',
//                 labelStyle: TextStyle(color: Colors.white70),
//               ),
//               style: const TextStyle(color: Colors.white),
//             ),
//             TextField(
//               controller: categoryController,
//               decoration: const InputDecoration(
//                 labelText: 'Category',
//                 labelStyle: TextStyle(color: Colors.white70),
//               ),
//               style: const TextStyle(color: Colors.white),
//             ),
//             TextField(
//               controller: doneController,
//               decoration: const InputDecoration(
//                 labelText: 'Done (true/false)',
//                 labelStyle: TextStyle(color: Colors.white70),
//               ),
//               style: const TextStyle(color: Colors.white),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(color: Colors.white70),
//             ),
//           ),
//           TextButton(
//             onPressed: () async {
//               await doc.reference.update({
//                 'text': textController.text,
//                 'category': categoryController.text,
//                 'done': doneController.text.toLowerCase() == 'true',
//               });
//               Navigator.pop(context);
//             },
//             child: const Text('Save', style: TextStyle(color: Colors.amber)),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ✅ Pomodoro Tab
// //
// class PomodoroTab extends StatelessWidget {
//   const PomodoroTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance.collection("users").snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         List<Widget> pomodoroTables = [];

//         for (var userDoc in snapshot.data!.docs) {
//           final uid = userDoc.id;

//           pomodoroTables.add(
//             StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection("users")
//                   .doc(uid)
//                   .collection("pomodoro")
//                   .doc("today")
//                   .collection(
//                     "sessions",
//                   ) // 🔹 assume sub-collection for today’s sessions
//                   .snapshots(),
//               builder: (context, pomoSnap) {
//                 if (!pomoSnap.hasData) return const SizedBox();

//                 final rows = pomoSnap.data!.docs.map((doc) {
//                   final data = doc.data() as Map<String, dynamic>;
//                   return DataRow(
//                     cells: [
//                       DataCell(Text(uid)),
//                       DataCell(Text("${data["completedRounds"] ?? 0}")),
//                       DataCell(Text("${data["workDuration"] ?? 0} min")),
//                       DataCell(Text("${data["shortBreak"] ?? 0} min")),
//                       DataCell(Text("${data["longBreak"] ?? 0} min")),
//                       DataCell(Text(data["autoStart"] == true ? "Yes" : "No")),
//                       DataCell(Text(data["isMuted"] == true ? "Yes" : "No")),
//                       DataCell(
//                         Text(
//                           data["timestamp"] != null
//                               ? (data["timestamp"] as Timestamp)
//                                     .toDate()
//                                     .toString()
//                               : "",
//                         ),
//                       ),
//                     ],
//                   );
//                 }).toList();

//                 return Card(
//                   margin: const EdgeInsets.all(8),
//                   child: DataTable(
//                     columns: const [
//                       DataColumn(label: Text("User")),
//                       DataColumn(label: Text("Completed Rounds")),
//                       DataColumn(label: Text("Work Duration")),
//                       DataColumn(label: Text("Short Break")),
//                       DataColumn(label: Text("Long Break")),
//                       DataColumn(label: Text("Auto Start")),
//                       DataColumn(label: Text("Muted")),
//                       DataColumn(label: Text("Date")),
//                     ],
//                     rows: rows,
//                   ),
//                 );
//               },
//             ),
//           );
//         }

//         return ListView(
//           children: [
//             _buildSectionTitle("Pomodoro Sessions"),
//             ...pomodoroTables,
//           ],
//         );
//       },
//     );
//   }
// }

// //
// // ✅ AI Tips Tab
// //
// class AITipsTab extends StatelessWidget {
//   const AITipsTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance.collection("users").snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         List<Widget> tipsTables = [];

//         for (var userDoc in snapshot.data!.docs) {
//           final uid = userDoc.id;

//           tipsTables.add(
//             StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection("users")
//                   .doc(uid)
//                   .collection("favorite_tips")
//                   .snapshots(),
//               builder: (context, tipsSnap) {
//                 if (!tipsSnap.hasData) return const SizedBox();

//                 final rows = tipsSnap.data!.docs.map((doc) {
//                   final data = doc.data() as Map<String, dynamic>;
//                   return DataRow(
//                     cells: [
//                       DataCell(Text(uid)),
//                       DataCell(Text(data["tip"] ?? "")),
//                       DataCell(
//                         Text(
//                           data["created_at"] != null
//                               ? (data["created_at"] as Timestamp)
//                                     .toDate()
//                                     .toString()
//                               : "",
//                         ),
//                       ),
//                     ],
//                   );
//                 }).toList();

//                 return Card(
//                   margin: const EdgeInsets.all(8),
//                   child: DataTable(
//                     columns: const [
//                       DataColumn(label: Text("User")),
//                       DataColumn(label: Text("Tip")),
//                       DataColumn(label: Text("Date")),
//                     ],
//                     rows: rows,
//                   ),
//                 );
//               },
//             ),
//           );
//         }

//         return ListView(
//           children: [_buildSectionTitle("AI Tips"), ...tipsTables],
//         );
//       },
//     );
//   }

//   /// 🔹 Common Widgets
//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Text(
//         title,
//         style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//       ),
//     );
//   }
// }

// class ArtAdminPage extends StatelessWidget {
//   const ArtAdminPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance.collectionGroup('gallery').snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final images = snapshot.data!.docs;

//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             headingRowColor: WidgetStateProperty.all(
//               Colors.deepPurple.withOpacity(0.3),
//             ),
//             columns: const [
//               DataColumn(
//                 label: Text("UserID", style: TextStyle(color: Colors.white)),
//               ),
//               DataColumn(
//                 label: Text("Image URL", style: TextStyle(color: Colors.white)),
//               ),
//               DataColumn(
//                 label: Text("Actions", style: TextStyle(color: Colors.white)),
//               ),
//             ],
//             rows: images.map((doc) {
//               final data = doc.data() as Map<String, dynamic>;
//               final userId = doc.reference.parent.parent?.id ?? "-";
//               final imageUrl = data['imageUrl'] ?? "-";

//               return DataRow(
//                 cells: [
//                   DataCell(
//                     Text(userId, style: const TextStyle(color: Colors.white70)),
//                   ),
//                   DataCell(
//                     Text(
//                       imageUrl,
//                       style: const TextStyle(color: Colors.white70),
//                     ),
//                   ),
//                   DataCell(
//                     Row(
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.delete, color: Colors.red),
//                           onPressed: () async {
//                             await doc.reference.delete();
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
// }

// class GalleryTab extends StatelessWidget {
//   const GalleryTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance.collectionGroup('gallery').snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final galleryDocs = snapshot.data!.docs;

//         if (galleryDocs.isEmpty) {
//           return const Center(
//             child: Text(
//               "No gallery images found",
//               style: TextStyle(color: Colors.white),
//             ),
//           );
//         }

//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             headingRowColor: WidgetStateProperty.all(
//               Colors.deepPurple.withOpacity(0.3),
//             ),
//             columns: const [
//               DataColumn(
//                 label: Text(
//                   "UserID",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   "Image",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   "Prompt",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   "Actions",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ],
//             rows: galleryDocs.map((doc) {
//               final data = doc.data() as Map<String, dynamic>;
//               final userId = doc.reference.parent.parent?.id ?? "-";
//               final imageUrl = data['imageUrl'] ?? "-";
//               final prompt = data['prompt'] ?? "-";

//               return DataRow(
//                 cells: [
//                   DataCell(
//                     Text(userId, style: const TextStyle(color: Colors.white70)),
//                   ),
//                   DataCell(
//                     imageUrl != "-"
//                         ? Image.network(
//                             imageUrl,
//                             width: 100,
//                             height: 100,
//                             fit: BoxFit.cover,
//                           )
//                         : const Text(
//                             "-",
//                             style: TextStyle(color: Colors.white70),
//                           ),
//                   ),
//                   DataCell(
//                     Text(prompt, style: const TextStyle(color: Colors.white70)),
//                   ),
//                   DataCell(
//                     Row(
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.delete, color: Colors.red),
//                           onPressed: () async {
//                             await doc.reference.delete();
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
// }

// class MoodToArtTab extends StatefulWidget {
//   const MoodToArtTab({super.key});

//   @override
//   State<MoodToArtTab> createState() => _MoodToArtTabState();
// }

// class _MoodToArtTabState extends State<MoodToArtTab> {
//   final TextEditingController _promptController = TextEditingController();
//   String? _generatedImageUrl;
//   bool _loading = false;

//   Future<void> _generateArt() async {
//     setState(() => _loading = true);

//     try {
//       // Replace with OpenRouter API call
//       final prompt = _promptController.text;
//       // Example pseudo API response:
//       final imageUrl = "https://api.generated.image/$prompt.png";

//       setState(() => _generatedImageUrl = imageUrl);

//       // Save to Firestore
//       final user = FirebaseAuth.instance.currentUser;
//       if (user != null) {
//         await FirebaseFirestore.instance
//             .collection('users')
//             .doc(user.uid)
//             .collection('gallery')
//             .add({
//               "imageUrl": imageUrl,
//               "prompt": prompt,
//               "timestamp": Timestamp.now(),
//             });
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//     }

//     setState(() => _loading = false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.all(16),
//           child: TextField(
//             controller: _promptController,
//             decoration: const InputDecoration(
//               labelText: "Enter your mood prompt",
//               filled: true,
//             ),
//           ),
//         ),
//         ElevatedButton(
//           onPressed: _loading ? null : _generateArt,
//           child: _loading
//               ? const CircularProgressIndicator()
//               : const Text("Generate"),
//         ),
//         if (_generatedImageUrl != null)
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Image.network(_generatedImageUrl!),
//           ),
//       ],
//     );
//   }
// }

// const String kYouTubeApiKey = "AIzaSyD74eJF6x7GHKMTb0fvtXSIRlRRWoNAxqE";

// class ArtTutorialstab extends StatefulWidget {
//   const ArtTutorialstab({super.key});

//   @override
//   State<ArtTutorialstab> createState() => _ArtTutorialstabState();
// }

// class _ArtTutorialstabState extends State<ArtTutorialstab> {
//   final TextEditingController _urlController = TextEditingController();

//   Future<void> _addTutorial() async {
//     final youtubeUrl = _urlController.text.trim();
//     if (youtubeUrl.isEmpty) return;

//     final videoId = Uri.parse(youtubeUrl).queryParameters['v'];
//     if (videoId == null) return;

//     final apiUrl =
//         "https://www.googleapis.com/youtube/v3/videos?part=snippet&id=$videoId&key=$kYouTubeApiKey";

//     final response = await http.get(Uri.parse(apiUrl));
//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       final title = data['items'][0]['snippet']['title'];

//       await FirebaseFirestore.instance.collection('art_tutorials').add({
//         'title': title,
//         'youtubeUrl': youtubeUrl,
//         'addedAt': Timestamp.now(),
//       });

//       _urlController.clear();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             children: [
//               Expanded(
//                 child: TextField(
//                   controller: _urlController,
//                   decoration: const InputDecoration(
//                     hintText: "Enter YouTube URL",
//                     filled: true,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               ElevatedButton(onPressed: _addTutorial, child: const Text("Add")),
//             ],
//           ),
//         ),
//         Expanded(
//           child: StreamBuilder<QuerySnapshot>(
//             stream: FirebaseFirestore.instance
//                 .collection("art_tutorials")
//                 .orderBy('addedAt', descending: true)
//                 .snapshots(),
//             builder: (context, snapshot) {
//               if (!snapshot.hasData) {
//                 return const Center(child: CircularProgressIndicator());
//               }

//               final tutorials = snapshot.data!.docs;

//               return ListView(
//                 children: tutorials.map((doc) {
//                   final data = doc.data() as Map<String, dynamic>;
//                   final title = data['title'] ?? "-";
//                   final youtubeUrl = data['youtubeUrl'] ?? "-";

//                   return Card(
//                     color: Colors.deepPurple[700],
//                     margin: const EdgeInsets.all(8),
//                     child: ListTile(
//                       title: Text(
//                         title,
//                         style: const TextStyle(color: Colors.white),
//                       ),
//                       subtitle: Text(
//                         youtubeUrl,
//                         style: const TextStyle(color: Colors.white70),
//                       ),
//                       trailing: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           IconButton(
//                             icon: const Icon(Icons.edit, color: Colors.amber),
//                             onPressed: () async {
//                               final newTitleController = TextEditingController(
//                                 text: title,
//                               );
//                               await showDialog(
//                                 context: context,
//                                 builder: (ctx) => AlertDialog(
//                                   title: const Text("Edit Tutorial Title"),
//                                   content: TextField(
//                                     controller: newTitleController,
//                                   ),
//                                   actions: [
//                                     TextButton(
//                                       onPressed: () => Navigator.pop(ctx),
//                                       child: const Text("Cancel"),
//                                     ),
//                                     ElevatedButton(
//                                       onPressed: () async {
//                                         await doc.reference.update({
//                                           'title': newTitleController.text,
//                                         });
//                                         Navigator.pop(ctx);
//                                       },
//                                       child: const Text("Update"),
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             },
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.delete, color: Colors.red),
//                             onPressed: () async => await doc.reference.delete(),
//                           ),
//                         ],
//                       ),
//                       onTap: () => launchUrl(Uri.parse(youtubeUrl)),
//                     ),
//                   );
//                 }).toList(),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }

// class DigitalSketchbookTab extends StatelessWidget {
//   const DigitalSketchbookTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collectionGroup('sketches')
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final sketches = snapshot.data!.docs;

//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             headingRowColor: WidgetStateProperty.all(
//               Colors.deepPurple.withOpacity(0.3),
//             ),
//             columns: const [
//               DataColumn(
//                 label: Text("UserID", style: TextStyle(color: Colors.white)),
//               ),
//               DataColumn(
//                 label: Text(
//                   "Sketch URL",
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//               DataColumn(
//                 label: Text("Title", style: TextStyle(color: Colors.white)),
//               ),
//               DataColumn(
//                 label: Text("Actions", style: TextStyle(color: Colors.white)),
//               ),
//             ],
//             rows: sketches.map((doc) {
//               final data = doc.data() as Map<String, dynamic>;
//               final userId = doc.reference.parent.parent?.id ?? "-";
//               final title = data['title'] ?? "-";
//               final sketchUrl = data['sketchUrl'] ?? "-";

//               return DataRow(
//                 cells: [
//                   DataCell(
//                     Text(userId, style: const TextStyle(color: Colors.white70)),
//                   ),
//                   DataCell(
//                     Text(
//                       sketchUrl,
//                       style: const TextStyle(color: Colors.white70),
//                     ),
//                   ),
//                   DataCell(
//                     Text(title, style: const TextStyle(color: Colors.white70)),
//                   ),
//                   DataCell(
//                     Row(
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.edit, color: Colors.amber),
//                           onPressed: () {
//                             // TODO: edit sketch metadata
//                           },
//                         ),
//                         IconButton(
//                           icon: const Icon(Icons.delete, color: Colors.red),
//                           onPressed: () async {
//                             await doc.reference.delete();
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
// }

// class AIArtIdeasTab extends StatelessWidget {
//   const AIArtIdeasTab({super.key});

//   final List<Map<String, dynamic>> defaultIdeas = const [
//     {
//       "title": "Fantasy Landscape",
//       "prompt": "A magical forest with glowing trees",
//     },
//     {"title": "Cyberpunk City", "prompt": "A neon-lit futuristic street"},
//     {
//       "title": "Abstract Art",
//       "prompt": "Colorful geometric shapes and patterns",
//     },
//     {
//       "title": "Portrait Style",
//       "prompt": "A detailed renaissance-style portrait",
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     _seedIdeas();

//     return Scaffold(
//       appBar: AppBar(title: const Text("AI Art Ideas")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection("ai_art_ideas")
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final ideas = snapshot.data!.docs;

//           return SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: DataTable(
//               headingRowColor: WidgetStateProperty.all(
//                 Colors.deepPurple.withOpacity(0.3),
//               ),
//               columns: const [
//                 DataColumn(
//                   label: Text("Title", style: TextStyle(color: Colors.white)),
//                 ),
//                 DataColumn(
//                   label: Text("Prompt", style: TextStyle(color: Colors.white)),
//                 ),
//                 DataColumn(
//                   label: Text("Actions", style: TextStyle(color: Colors.white)),
//                 ),
//               ],
//               rows: ideas.map((doc) {
//                 final data = doc.data() as Map<String, dynamic>;

//                 return DataRow(
//                   cells: [
//                     DataCell(
//                       Text(
//                         data['title'] ?? "-",
//                         style: const TextStyle(color: Colors.white70),
//                       ),
//                     ),
//                     DataCell(
//                       Text(
//                         data['prompt'] ?? "-",
//                         style: const TextStyle(color: Colors.white70),
//                       ),
//                     ),
//                     DataCell(
//                       Row(
//                         children: [
//                           IconButton(
//                             icon: const Icon(Icons.edit, color: Colors.amber),
//                             onPressed: () {
//                               _showEditDialog(context, doc);
//                             },
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.delete, color: Colors.red),
//                             onPressed: () async {
//                               await doc.reference.delete();
//                             },
//                           ),
//                           IconButton(
//                             icon: const Icon(
//                               Icons.add,
//                               color: Colors.greenAccent,
//                             ),
//                             onPressed: () {
//                               _showAddDialog(context);
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 );
//               }).toList(),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   void _seedIdeas() async {
//     final col = FirebaseFirestore.instance.collection("ai_art_ideas");
//     final snapshot = await col.get();
//     if (snapshot.docs.isEmpty) {
//       for (var idea in defaultIdeas) {
//         await col.add(idea);
//       }
//     }
//   }

//   void _showEditDialog(BuildContext context, QueryDocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>;
//     final titleController = TextEditingController(text: data['title']);
//     final promptController = TextEditingController(text: data['prompt']);

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: Colors.deepPurple[700],
//         title: const Text("Edit Idea", style: TextStyle(color: Colors.white)),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: titleController,
//               decoration: const InputDecoration(labelText: "Title"),
//               style: const TextStyle(color: Colors.white),
//             ),
//             TextField(
//               controller: promptController,
//               decoration: const InputDecoration(labelText: "Prompt"),
//               style: const TextStyle(color: Colors.white),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               "Cancel",
//               style: TextStyle(color: Colors.white70),
//             ),
//           ),
//           TextButton(
//             onPressed: () async {
//               await doc.reference.update({
//                 "title": titleController.text,
//                 "prompt": promptController.text,
//               });
//               Navigator.pop(context);
//             },
//             child: const Text("Save", style: TextStyle(color: Colors.amber)),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showAddDialog(BuildContext context) {
//     final titleController = TextEditingController();
//     final promptController = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: Colors.deepPurple[700],
//         title: const Text(
//           "Add New Idea",
//           style: TextStyle(color: Colors.white),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: titleController,
//               decoration: const InputDecoration(labelText: "Title"),
//               style: const TextStyle(color: Colors.white),
//             ),
//             TextField(
//               controller: promptController,
//               decoration: const InputDecoration(labelText: "Prompt"),
//               style: const TextStyle(color: Colors.white),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               "Cancel",
//               style: TextStyle(color: Colors.white70),
//             ),
//           ),
//           TextButton(
//             onPressed: () async {
//               await FirebaseFirestore.instance.collection("ai_art_ideas").add({
//                 "title": titleController.text,
//                 "prompt": promptController.text,
//               });
//               Navigator.pop(context);
//             },
//             child: const Text(
//               "Add",
//               style: TextStyle(color: Colors.greenAccent),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class FiveMinAiLearningTab extends StatelessWidget {
//   const FiveMinAiLearningTab({super.key});

//   Future<void> saveQuizResult(
//     User user,
//     int score,
//     int total,
//     double percent,
//     int streak,
//     int bestScore,
//   ) async {
//     await FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid)
//         .collection('quizResults')
//         .add({
//           'uid': user.uid,
//           'email': user.email,
//           'score': score,
//           'total': total,
//           'accuracy': percent,
//           'streak': streak,
//           'bestScore': bestScore,
//           'timestamp': FieldValue.serverTimestamp(),
//         });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Center(child: Text("5-Min AI Learning Page"));
//   }
// }

// class LearningArticlesTab extends StatefulWidget {
//   const LearningArticlesTab({super.key});

//   @override
//   State<LearningArticlesTab> createState() => _LearningArticlesTabState();
// }

// class _LearningArticlesTabState extends State<LearningArticlesTab> {
//   List<Map<String, dynamic>> articles = [];
//   final String _selectedCategory = "flutter";

//   Future<void> fetchArticles() async {
//     final url = Uri.parse("https://dev.to/api/articles?tag=$_selectedCategory");
//     final response = await http.get(url);
//     if (response.statusCode == 200) {
//       final List data = json.decode(response.body);
//       setState(() {
//         articles = data.map((e) {
//           return {
//             "id": e['id'].toString(),
//             "title": e['title'] ?? 'Untitled',
//             "url": "https://dev.to/api/articles/${e['id']}",
//             "description": e['description'] ?? 'No description',
//             "source": e['user']?['username'] ?? 'Dev.to',
//             "dateSaved": DateTime.now(),
//             "category": _selectedCategory,
//             "imageUrl": e['cover_image'],
//             "content": e['content'] ?? "No Content",
//           };
//         }).toList();
//       });
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     fetchArticles();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       itemCount: articles.length,
//       itemBuilder: (_, index) {
//         final a = articles[index];
//         return ListTile(
//           title: Text(a['title']),
//           subtitle: Text(a['source']),
//           onTap: () => launchUrl(Uri.parse(a['url'])),
//         );
//       },
//     );
//   }
// }

// class ProgressTrackerTab extends StatefulWidget {
//   const ProgressTrackerTab({super.key});

//   @override
//   State<ProgressTrackerTab> createState() => _ProgressTrackerTabState();
// }

// class _ProgressTrackerTabState extends State<ProgressTrackerTab> {
//   int completedArticles = 0, completedQuizzes = 0, streak = 0;
//   bool _loading = true;

//   Future<void> _loadProgressFromFirebase() async {
//     try {
//       final user = FirebaseAuth.instance.currentUser;
//       if (user == null) return;

//       final streakDoc = await FirebaseFirestore.instance
//           .collection("users")
//           .doc(user.uid)
//           .collection("learnstreaks")
//           .doc("streakData")
//           .get();

//       if (streakDoc.exists) {
//         completedArticles = streakDoc.data()?["completedArticles"] ?? 0;
//         streak = streakDoc.data()?["streak"] ?? 0;
//       }

//       final quizSnapshot = await FirebaseFirestore.instance
//           .collection("users")
//           .doc(user.uid)
//           .collection("quizResults")
//           .get();

//       completedQuizzes = quizSnapshot.docs.length;

//       setState(() => _loading = false);
//     } catch (e) {
//       debugPrint("❌ Error loading progress: $e");
//       setState(() => _loading = false);
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     _loadProgressFromFirebase();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_loading) return const Center(child: CircularProgressIndicator());

//     return Column(
//       children: [
//         Text("Completed Articles: $completedArticles"),
//         Text("Completed Quizzes: $completedQuizzes"),
//         Text("Current Streak: $streak"),
//       ],
//     );
//   }
// }

// class DailyChallengeTab extends StatefulWidget {
//   const DailyChallengeTab({super.key});

//   @override
//   State<DailyChallengeTab> createState() => _DailyChallengeTabState();
// }

// class _DailyChallengeTabState extends State<DailyChallengeTab> {
//   String challenge = "";
//   final int _streak = 0;
//   final DateTime _lastCompletedDate = DateTime.now();

//   Future<String> _generateChallengeWithAI() async {
//     final prompt = "Give me a simple daily challenge for self-improvement:";

//     final res = await http.post(
//       Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
//       headers: {
//         "Authorization": "Bearer YOUR_OPENROUTER_API_KEY",
//         "Content-Type": "application/json",
//       },
//       body: json.encode({
//         "model": "gpt-4.1-mini",
//         "messages": [
//           {"role": "user", "content": prompt},
//         ],
//       }),
//     );

//     final data = json.decode(res.body);
//     return data["choices"][0]["message"]["content"];
//   }

//   Future<void> saveChallenge(String newChallenge) async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;

//     final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
//     final userDoc = FirebaseFirestore.instance
//         .collection("users")
//         .doc(user.uid);
//     await userDoc.collection("dailyChallenges").doc(today).set({
//       "challenge": newChallenge,
//       "completed": false,
//       "streak": _streak,
//       "lastCompletedDate": _lastCompletedDate,
//       "timestamp": FieldValue.serverTimestamp(),
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Center(child: Text("Daily Challenge Page"));
//   }
// }

// class LearningVideosTab extends StatefulWidget {
//   const LearningVideosTab({super.key});

//   @override
//   State<LearningVideosTab> createState() => _LearningVideosTabState();
// }

// class _LearningVideosTabState extends State<LearningVideosTab> {
//   final String apiKey = "AIzaSyCTVTNNUAPpVguX-OXVDVG2nMLj2aTVfwQ";
//   final String channelId = "UC8butISFwT-Wl7EV0hUK0BQ"; // freeCodeCamp
//   List videos = [];
//   String? uploadsPlaylistId;
//   String? nextPageToken;

//   Future<void> fetchUploadsPlaylistId() async {
//     final url =
//         "https://www.googleapis.com/youtube/v3/channels?part=contentDetails&id=$channelId&key=$apiKey";
//     final res = await http.get(Uri.parse(url));
//     final data = json.decode(res.body);
//     uploadsPlaylistId =
//         data["items"][0]["contentDetails"]["relatedPlaylists"]["uploads"];
//     fetchVideos();
//   }

//   Future<void> fetchVideos() async {
//     if (uploadsPlaylistId == null) return;
//     final url =
//         "https://www.googleapis.com/youtube/v3/playlistItems?part=snippet&playlistId=$uploadsPlaylistId&maxResults=10&pageToken=${nextPageToken ?? ''}&key=$apiKey";
//     final res = await http.get(Uri.parse(url));
//     final data = json.decode(res.body);
//     setState(() {
//       videos.addAll(data["items"]);
//       nextPageToken = data["nextPageToken"];
//     });
//   }

//   @override
//   void initState() {
//     super.initState();
//     fetchUploadsPlaylistId();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       itemCount: videos.length,
//       itemBuilder: (_, index) {
//         final v = videos[index]["snippet"];
//         return ListTile(
//           title: Text(v["title"]),
//           onTap: () => launchUrl(
//             Uri.parse(
//               "https://youtube.com/watch?v=${v['resourceId']['videoId']}",
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class MealPlannerTab extends StatelessWidget {
//   const MealPlannerTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return const Center(child: Text("No user logged in"));

//     return FutureBuilder<DocumentSnapshot>(
//       future: FirebaseFirestore.instance
//           .collection('users')
//           .doc(user.uid)
//           .collection('mealPlans')
//           .doc('current')
//           .get(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
//         return ListView(
//           padding: const EdgeInsets.all(8),
//           children: data.entries
//               .map((e) => ListTile(title: Text("${e.key}: ${e.value}")))
//               .toList(),
//         );
//       },
//     );
//   }
// }

// class NearbyRestaurantsTab extends StatefulWidget {
//   const NearbyRestaurantsTab({super.key});

//   @override
//   State<NearbyRestaurantsTab> createState() => _NearbyRestaurantsTabState();
// }

// class _NearbyRestaurantsTabState extends State<NearbyRestaurantsTab> {
//   List<Map<String, dynamic>> restaurants = [];

//   Future<void> fetchNearbyRestaurants(Position position) async {
//     final url = Uri.parse(
//       'https://overpass-api.de/api/interpreter?data=[out:json];node["amenity"="restaurant"](around:2000,${position.latitude},${position.longitude});out;',
//     );
//     final res = await http.get(url);
//     final data = json.decode(res.body);
//     setState(() {
//       restaurants = (data["elements"] as List).map((e) {
//         return {
//           "name": e["tags"]["name"] ?? "Unnamed",
//           "lat": e["lat"],
//           "lon": e["lon"],
//         };
//       }).toList();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Text(
//         "Nearby Restaurants Page - Add location permissions and fetch",
//       ),
//     );
//   }
// }

// class GroceryListTab extends StatefulWidget {
//   const GroceryListTab({super.key});

//   @override
//   State<GroceryListTab> createState() => _GroceryListTabState();
// }

// class _GroceryListTabState extends State<GroceryListTab> {
//   List<Map<String, dynamic>> groceries = [];

//   Future<void> fetchGroceryList() async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;
//     final snapshot = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid)
//         .collection('grocery_list')
//         .get();
//     setState(() {
//       groceries = snapshot.docs.map((doc) => doc.data()).toList();
//     });
//   }

//   Future<void> addGrocery(String name, int qty, String category) async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;
//     await FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid)
//         .collection('grocery_list')
//         .add({
//           'name': name,
//           'quantity': qty,
//           'category': category,
//           'bought': false,
//         });
//     fetchGroceryList();
//   }

//   @override
//   void initState() {
//     super.initState();
//     fetchGroceryList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ListView(
//       children: groceries
//           .map(
//             (g) => ListTile(
//               title: Text(g['name']),
//               subtitle: Text(
//                 "Qty: ${g['quantity']} | Category: ${g['category']}",
//               ),
//             ),
//           )
//           .toList(),
//     );
//   }
// }

// class RecipesTab extends StatelessWidget {
//   const RecipesTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return const Center(child: Text("No user logged in"));

//     return FutureBuilder<QuerySnapshot>(
//       future: FirebaseFirestore.instance
//           .collection('users')
//           .doc(user.uid)
//           .collection('favoriteMeals')
//           .get(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         final meals = snapshot.data!.docs;
//         return ListView(
//           children: meals.map((doc) {
//             final data = doc.data() as Map<String, dynamic>;
//             return ListTile(
//               title: Text(data['name'] ?? "-"),
//               subtitle: Text("Category: ${data['category'] ?? "-"}"),
//             );
//           }).toList(),
//         );
//       },
//     );
//   }
// }

// class TrackFoodMoodTab extends StatefulWidget {
//   const TrackFoodMoodTab({super.key});

//   @override
//   State<TrackFoodMoodTab> createState() => _TrackFoodMoodTabState();
// }

// class _TrackFoodMoodTabState extends State<TrackFoodMoodTab> {
//   final _foodController = TextEditingController();
//   String _selectedMood = "Happy";

//   Future<void> saveEntry() async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;
//     final entry = {
//       'food': _foodController.text.trim(),
//       'mood': _selectedMood,
//       'calories': 0,
//       'date': DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
//       'timestamp': FieldValue.serverTimestamp(),
//     };
//     await FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid)
//         .collection('mealtrack')
//         .add(entry);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         TextField(
//           controller: _foodController,
//           decoration: const InputDecoration(labelText: "Food"),
//         ),
//         DropdownButton<String>(
//           value: _selectedMood,
//           items: [
//             "Happy",
//             "Neutral",
//             "Sad",
//           ].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
//           onChanged: (v) => setState(() => _selectedMood = v!),
//         ),
//         ElevatedButton(onPressed: saveEntry, child: const Text("Save Entry")),
//       ],
//     );
//   }
// }

// class NutritionTipsTab extends StatelessWidget {
//   const NutritionTipsTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return const Center(child: Text("No user logged in"));

//     return StreamBuilder<DocumentSnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('users')
//           .doc(user.uid)
//           .collection('favoriteTips')
//           .doc('tipsData')
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const CircularProgressIndicator();
//         final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
//         return ListView(
//           children: data.entries
//               .map(
//                 (e) => ListTile(
//                   title: Text(e.key),
//                   subtitle: Text(e.value.toString()),
//                 ),
//               )
//               .toList(),
//         );
//       },
//     );
//   }
// }

// class JoinCircleTab extends StatelessWidget {
//   const JoinCircleTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;
//     final isAdmin =
//         user?.email == "admin@example.com"; // 🔹 adjust your admin logic

//     return Column(
//       children: [
//         if (isAdmin)
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: ElevatedButton.icon(
//               icon: const Icon(Icons.add),
//               label: const Text("Add New Circle"),
//               onPressed: () => _showAddCircleDialog(context),
//             ),
//           ),
//         Expanded(
//           child: StreamBuilder<QuerySnapshot>(
//             stream: FirebaseFirestore.instance
//                 .collection('circles')
//                 .snapshots(),
//             builder: (context, snapshot) {
//               if (!snapshot.hasData) {
//                 return const Center(child: CircularProgressIndicator());
//               }

//               final circles = snapshot.data!.docs;

//               return ListView(
//                 padding: const EdgeInsets.all(8),
//                 children: circles.map((doc) {
//                   final data = doc.data() as Map<String, dynamic>;
//                   return Card(
//                     child: ListTile(
//                       title: Text(data['name'] ?? '-'),
//                       subtitle: Text(
//                         "Members: ${data['members']?.length ?? 0}",
//                       ),
//                       trailing: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           if (isAdmin) ...[
//                             IconButton(
//                               icon: const Icon(Icons.edit, color: Colors.amber),
//                               onPressed: () => _showEditCircleDialog(
//                                 context,
//                                 doc.id,
//                                 data['name'],
//                               ),
//                             ),
//                             IconButton(
//                               icon: const Icon(Icons.delete, color: Colors.red),
//                               onPressed: () async =>
//                                   await doc.reference.delete(),
//                             ),
//                           ] else ...[
//                             ElevatedButton(
//                               child: const Text("Join"),
//                               onPressed: () async {
//                                 if (user != null) {
//                                   await FirebaseFirestore.instance
//                                       .collection('users')
//                                       .doc(user.uid)
//                                       .collection('joinedCircles')
//                                       .doc(doc.id)
//                                       .set({
//                                         'joinedAt':
//                                             FieldValue.serverTimestamp(),
//                                       });
//                                 }
//                               },
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   void _showAddCircleDialog(BuildContext context) {
//     final controller = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Add New Circle"),
//         content: TextField(
//           controller: controller,
//           decoration: const InputDecoration(hintText: "Circle Name"),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               final name = controller.text.trim();
//               if (name.isNotEmpty) {
//                 await FirebaseFirestore.instance.collection('circles').add({
//                   'name': name,
//                   'members': [],
//                   'createdAt': FieldValue.serverTimestamp(),
//                 });
//                 Navigator.pop(context);
//               }
//             },
//             child: const Text("Add"),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showEditCircleDialog(
//     BuildContext context,
//     String docId,
//     String currentName,
//   ) {
//     final controller = TextEditingController(text: currentName);
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Edit Circle"),
//         content: TextField(
//           controller: controller,
//           decoration: const InputDecoration(hintText: "Circle Name"),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               final name = controller.text.trim();
//               if (name.isNotEmpty) {
//                 await FirebaseFirestore.instance
//                     .collection('circles')
//                     .doc(docId)
//                     .update({'name': name});
//                 Navigator.pop(context);
//               }
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class AnonymousChatRoomTab extends StatelessWidget {
//   final String? activeConversationId;
//   const AnonymousChatRoomTab({super.key, this.activeConversationId});

//   Stream<QuerySnapshot> fetchMessages() {
//     final user = FirebaseAuth.instance.currentUser;
//     final firestore = FirebaseFirestore.instance;

//     if (user != null) {
//       // User-specific chat
//       return firestore
//           .collection('chats')
//           .doc(user.uid)
//           .collection('conversations')
//           .doc(activeConversationId ?? 'default')
//           .collection('messages')
//           .orderBy('timestamp')
//           .snapshots();
//     } else {
//       // Global anonymous chat
//       return firestore
//           .collection('anonChatRooms')
//           .doc('globalRoom')
//           .collection('messages')
//           .orderBy('timestamp')
//           .snapshots();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: fetchMessages(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const CircularProgressIndicator();
//         final messages = snapshot.data!.docs;
//         return ListView(
//           padding: const EdgeInsets.all(8),
//           children: messages.map((doc) {
//             final data = doc.data() as Map<String, dynamic>;
//             return ListTile(
//               title: Text(data['authorName'] ?? 'Anonymous'),
//               subtitle: Text(data['text'] ?? ''),
//               trailing: Text(
//                 data['timestamp'] != null
//                     ? DateFormat(
//                         'dd MMM hh:mm a',
//                       ).format((data['timestamp'] as Timestamp).toDate())
//                     : '',
//               ),
//             );
//           }).toList(),
//         );
//       },
//     );
//   }
// }

// class BuddyMatchFlowTab extends StatefulWidget {
//   const BuddyMatchFlowTab({super.key});

//   @override
//   State<BuddyMatchFlowTab> createState() => _BuddyMatchFlowTabState();
// }

// class _BuddyMatchFlowTabState extends State<BuddyMatchFlowTab> {
//   List<Map<String, dynamic>> profiles = [];

//   Future<void> _loadProfiles() async {
//     try {
//       final response = await http.get(
//         Uri.parse('https://dummyjson.com/users?limit=20'),
//       );
//       final data = json.decode(response.body)['users'] as List<dynamic>;

//       setState(() {
//         profiles = data.map((u) {
//           return {
//             'id': u['id'],
//             'name': "${u['firstName']} ${u['lastName']}",
//             'age': u['age'],
//             'distance': 5 + (u['id'] % 20),
//             'image': u['image'],
//             'city': u['address']['city'],
//             'country': u['address']['country'],
//           };
//         }).toList();
//       });
//     } catch (e) {
//       debugPrint("Error loading profiles: $e");
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     _loadProfiles();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ListView(
//       padding: const EdgeInsets.all(8),
//       children: profiles
//           .map(
//             (p) => Card(
//               child: ListTile(
//                 leading: CircleAvatar(
//                   backgroundImage: NetworkImage(p['image']),
//                 ),
//                 title: Text(p['name']),
//                 subtitle: Text(
//                   "${p['age']} yrs, ${p['city']}, ${p['country']}",
//                 ),
//                 trailing: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     IconButton(
//                       icon: const Icon(Icons.thumb_up, color: Colors.green),
//                       onPressed: () async {
//                         final user = FirebaseAuth.instance.currentUser;
//                         if (user != null) {
//                           await FirebaseFirestore.instance
//                               .collection('users')
//                               .doc(user.uid)
//                               .collection('likes')
//                               .doc(p['id'].toString())
//                               .set({
//                                 'id': p['id'],
//                                 'name': p['name'],
//                                 'age': p['age'],
//                                 'image': p['image'],
//                                 'timestamp': FieldValue.serverTimestamp(),
//                               });
//                         }
//                       },
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.thumb_down, color: Colors.red),
//                       onPressed: () async {
//                         final user = FirebaseAuth.instance.currentUser;
//                         if (user != null) {
//                           await FirebaseFirestore.instance
//                               .collection('users')
//                               .doc(user.uid)
//                               .collection('dislikes')
//                               .doc(p['id'].toString())
//                               .set({
//                                 'id': p['id'],
//                                 'name': p['name'],
//                                 'age': p['age'],
//                                 'image': p['image'],
//                                 'timestamp': FieldValue.serverTimestamp(),
//                               });
//                         }
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           )
//           .toList(),
//     );
//   }
// }

// class MoodWallTab extends StatelessWidget {
//   const MoodWallTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;
//     final isAdmin = user?.email == "admin@example.com"; // adjust admin logic

//     return Column(
//       children: [
//         if (isAdmin)
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: ElevatedButton.icon(
//               icon: const Icon(Icons.add),
//               label: const Text("Add New Post"),
//               onPressed: () => _showAddPostDialog(context),
//             ),
//           ),
//         Expanded(
//           child: StreamBuilder<QuerySnapshot>(
//             stream: FirebaseFirestore.instance
//                 .collection('users')
//                 .doc(user?.uid)
//                 .collection('posts')
//                 .orderBy('createdAt', descending: true)
//                 .snapshots(),
//             builder: (context, snapshot) {
//               if (!snapshot.hasData) {
//                 return const Center(child: CircularProgressIndicator());
//               }

//               final posts = snapshot.data!.docs;

//               return GridView.builder(
//                 padding: const EdgeInsets.all(8),
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   mainAxisSpacing: 8,
//                   crossAxisSpacing: 8,
//                 ),
//                 itemCount: posts.length,
//                 itemBuilder: (context, index) {
//                   final doc = posts[index];
//                   final data = doc.data() as Map<String, dynamic>;
//                   final isPremium = data['isPremium'] ?? false;

//                   return Card(
//                     color: data['color1'] ?? Colors.pinkAccent,
//                     child: Column(
//                       children: [
//                         if (data['imageUrl'] != null)
//                           Image.network(
//                             data['imageUrl'],
//                             fit: BoxFit.cover,
//                             height: 100,
//                           ),
//                         Text(
//                           data['text'] ?? '-',
//                           style: const TextStyle(color: Colors.white),
//                         ),
//                         Text(
//                           data['emoji'] ?? '',
//                           style: const TextStyle(fontSize: 24),
//                         ),
//                         if (isAdmin)
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Row(
//                                 children: [
//                                   IconButton(
//                                     icon: const Icon(
//                                       Icons.edit,
//                                       color: Colors.amber,
//                                     ),
//                                     onPressed: () => _showEditPostDialog(
//                                       context,
//                                       doc.id,
//                                       data,
//                                     ),
//                                   ),
//                                   IconButton(
//                                     icon: const Icon(
//                                       Icons.delete,
//                                       color: Colors.red,
//                                     ),
//                                     onPressed: () async =>
//                                         await doc.reference.delete(),
//                                   ),
//                                 ],
//                               ),
//                               // Premium Lock toggle
//                               Row(
//                                 children: [
//                                   const Text(
//                                     "Premium",
//                                     style: TextStyle(color: Colors.white),
//                                   ),
//                                   Switch(
//                                     value: isPremium,
//                                     onChanged: (val) async {
//                                       await doc.reference.update({
//                                         'isPremium': val,
//                                       });
//                                     },
//                                     activeThumbColor: Colors.yellow,
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         // If post is premium and user is not allowed, show lock overlay
//                         if (!isAdmin && isPremium)
//                           Container(
//                             color: Colors.black54,
//                             alignment: Alignment.center,
//                             child: const Icon(
//                               Icons.lock,
//                               color: Colors.yellow,
//                               size: 40,
//                             ),
//                           ),
//                       ],
//                     ),
//                   );
//                 },
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   // Same _showAddPostDialog and _showEditPostDialog as before, but add 'isPremium' field

//   void _showAddPostDialog(BuildContext context) {
//     final textController = TextEditingController();
//     final emojiController = TextEditingController();
//     final colorController = TextEditingController();
//     final imageUrlController = TextEditingController();
//     bool isPremium = false;
//     final user = FirebaseAuth.instance.currentUser;

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Add New Mood Post"),
//         content: SingleChildScrollView(
//           child: Column(
//             children: [
//               TextField(
//                 controller: textController,
//                 decoration: const InputDecoration(labelText: "Text"),
//               ),
//               TextField(
//                 controller: emojiController,
//                 decoration: const InputDecoration(labelText: "Emoji"),
//               ),
//               TextField(
//                 controller: colorController,
//                 decoration: const InputDecoration(labelText: "Color (Hex)"),
//               ),
//               TextField(
//                 controller: imageUrlController,
//                 decoration: const InputDecoration(labelText: "Image URL"),
//               ),
//               Row(
//                 children: [
//                   const Text("Premium"),
//                   Switch(
//                     value: isPremium,
//                     onChanged: (val) {
//                       isPremium = val;
//                     },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               final text = textController.text.trim();
//               final emoji = emojiController.text.trim();
//               final color = colorController.text.trim();
//               final imageUrl = imageUrlController.text.trim();

//               if (user != null && text.isNotEmpty) {
//                 await FirebaseFirestore.instance
//                     .collection('users')
//                     .doc(user.uid)
//                     .collection('posts')
//                     .add({
//                       'text': text,
//                       'emoji': emoji,
//                       'color1': color.isNotEmpty
//                           ? Color(int.parse(color, radix: 16))
//                           : Colors.pinkAccent,
//                       'color2': Colors.orangeAccent,
//                       'imageUrl': imageUrl.isNotEmpty ? imageUrl : null,
//                       'isPremium': isPremium,
//                       'createdAt': FieldValue.serverTimestamp(),
//                     });
//                 Navigator.pop(context);
//               }
//             },
//             child: const Text("Add"),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showEditPostDialog(
//     BuildContext context,
//     String docId,
//     Map<String, dynamic> data,
//   ) {
//     final textController = TextEditingController(text: data['text']);
//     final emojiController = TextEditingController(text: data['emoji']);
//     final colorController = TextEditingController(
//       text: data['color1'] != null
//           ? (data['color1'] as Color).value.toRadixString(16)
//           : '',
//     );
//     final imageUrlController = TextEditingController(text: data['imageUrl']);
//     bool isPremium = data['isPremium'] ?? false;
//     final user = FirebaseAuth.instance.currentUser;

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Edit Mood Post"),
//         content: SingleChildScrollView(
//           child: Column(
//             children: [
//               TextField(
//                 controller: textController,
//                 decoration: const InputDecoration(labelText: "Text"),
//               ),
//               TextField(
//                 controller: emojiController,
//                 decoration: const InputDecoration(labelText: "Emoji"),
//               ),
//               TextField(
//                 controller: colorController,
//                 decoration: const InputDecoration(labelText: "Color (Hex)"),
//               ),
//               TextField(
//                 controller: imageUrlController,
//                 decoration: const InputDecoration(labelText: "Image URL"),
//               ),
//               Row(
//                 children: [
//                   const Text("Premium"),
//                   Switch(
//                     value: isPremium,
//                     onChanged: (val) {
//                       isPremium = val;
//                     },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               final text = textController.text.trim();
//               final emoji = emojiController.text.trim();
//               final color = colorController.text.trim();
//               final imageUrl = imageUrlController.text.trim();

//               if (user != null && text.isNotEmpty) {
//                 await FirebaseFirestore.instance
//                     .collection('users')
//                     .doc(user.uid)
//                     .collection('posts')
//                     .doc(docId)
//                     .update({
//                       'text': text,
//                       'emoji': emoji,
//                       'color1': color.isNotEmpty
//                           ? Color(int.parse(color, radix: 16))
//                           : Colors.pinkAccent,
//                       'imageUrl': imageUrl.isNotEmpty ? imageUrl : null,
//                       'isPremium': isPremium,
//                     });
//                 Navigator.pop(context);
//               }
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }
// }
