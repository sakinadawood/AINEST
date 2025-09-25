import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutUsPage extends StatefulWidget {
  const AboutUsPage({super.key, required this.toggleTheme});

  final VoidCallback toggleTheme;

  @override
  State<AboutUsPage> createState() => _AboutUsPageState();
}

class _AboutUsPageState extends State<AboutUsPage> {
  int _selectedIndex = 1;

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

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Logout"),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _logoutUser(context);
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  void _logoutUser(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('About Us', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15),),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? LinearGradient(
                  colors: [Colors.deepPurple, Color(0xFF1E1E2C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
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
            padding: const EdgeInsets.all(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white10.withOpacity(0.2)
                        : Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.2),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Lottie.asset(
                          'assets/lottie/aboutus.json',
                          height: 180,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Welcome to AINest!',
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'AINest is your all-in-one lifestyle companion designed to help you stay focused, manage your emotions, learn effectively, and make smart financial decisions \u2014 all in one calming and beautifully crafted app.',
                        style: GoogleFonts.poppins(
                          fontSize: 15.5,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black87,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'What makes us different?',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.deepOrangeAccent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '✓ Unified experience: Focus, finance, emotion, and learning in one app\n✓ Thoughtful UI: Friendly design and calming gradients\n✓ Smart features: Mood AI suggestions, check-ins, sleep sounds\n✓ Adaptive layout: Responsive design for all screen sizes',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black87,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Our Team',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'We are a team of designers, developers, and mental health advocates who care about your everyday experience. Our mission is to build tools that truly support your well-being.',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black87,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Version Info',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.deepOrangeAccent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'AINest v1.0.0\n© 2025 All rights reserved.',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Get in Touch',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'For feedback, support, or just to say hi,\nemail us at:\ncontact@ainest.app',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : const Color(0xFF313131),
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
    );
  }

  //  Widget _buildBottomNav() {
  //     final isDark = Theme.of(context).brightness == Brightness.dark;

  //     final List<Color> selectedColors = [
  //       Colors.deepPurple,
  //       Colors.teal,
  //       Colors.orange,
  //       Colors.pink,
  //       Colors.green,
  //       Colors.redAccent,
  //     ];

  //     final icons = [
  //       Icons.home_rounded,
  //       Icons.info_outline_rounded,
  //       Icons.help_outline_rounded,
  //       Icons.feedback_outlined,
  //       Icons.privacy_tip_outlined,
  //       Icons.logout,
  //     ];

  //     final labels = [
  //       'Home',
  //       'About Us',
  //       'FAQs',
  //       'Feedback',
  //       'Privacy',
  //       'Logout',
  //     ];

  //     return Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
  //     child: Container(
  //        decoration: BoxDecoration(
  //         gradient: LinearGradient(
  //           colors: isDark
  //               ? [Color(0xFF866EB0), Color(0xFF24242E)]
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

class FAQPage extends StatefulWidget {
  const FAQPage({super.key, required this.toggleTheme});
  final VoidCallback toggleTheme;

  @override
  State<FAQPage> createState() => _FAQPageState();
}

class _FAQPageState extends State<FAQPage> {
  
  String _searchQuery = '';

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Logout"),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _logoutUser(context);
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  void _logoutUser(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
  }

  int _selectedIndex = 2;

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

  final List<Map<String, String>> _faqs = [
    {
      "question": "What is AINest?",
      "answer":
          "AINest is your personal lifestyle app that helps you stay focused, mindful, financially organized, and mentally balanced.",
    },
    {
      "question": "How do I check-in daily?",
      "answer":
          "Go to the Home screen and tap the 'Check-In' button. It will track your current mood, energy, and habits.",
    },
    {
      "question": "How do I improve my mental wellness with MindSpace?",
      "answer":
          "Go to the MindSpace section to access mood tracking, guided meditations, AI-powered journaling, and personalized emotional support tips.",
    },
    {
      "question": "What does FlowOne help me with?",
      "answer":
          "FlowOne keeps you productive by offering a smart to-do list, Pomodoro timer, and focus analytics — all designed to enhance your daily workflow.",
    },
    {
      "question": "How can I track my fitness progress?",
      "answer":
          "Open the Fitness feature from the Home page. You can monitor your workouts, set fitness goals, and track your daily activity and performance.",
    },
    {
      "question": "Can I track my meals and nutrition in EatRight?",
      "answer":
          "Yes! EatRight lets you log your meals, explore healthy recipes, and view daily nutrition stats personalized to your goals.",
    },
    {
      "question": "How do I connect with others in the Circle Community?",
      "answer":
          "Tap on the Circle Community tab to share posts, comment, like, and engage in discussions with others who share your interests.",
    },
    {
      "question": "Can I use AINest offline?",
      "answer":
          "Some features work offline, but real-time mood tracking, suggestions, and cloud syncing need internet.",
    },
    {
      "question": "How can I contact support?",
      "answer":
          "Please use the 'Feedback' tab at the bottom navigation or email us at support@ainest.app.",
    },
    {
      "question": "Is my data secure?",
      "answer":
          "Yes, all your data is securely stored using Firebase Authentication and Firestore with encryption.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = isDark
        ? [Colors.deepPurple, Color(0xFF1E1E2C)]
        : [const Color(0xFFFFB6C1), const Color(0xFFD1C4E9), Color(0xFFB3E5FC)];

    final filteredFaqs = _faqs
        .where(
          (faq) =>
              faq["question"]!.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              faq["answer"]!.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();

    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                title: Text('FAQs & Support', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15),),
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: Icon(Icons.brightness_6),
                    onPressed: widget.toggleTheme,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search FAQs...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: isDark ? Colors.white12 : Colors.white70,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Center(
                      child: Lottie.asset(
                        'assets/lottie/faqs.json',
                        height: 150,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...filteredFaqs.map(
                      (faq) => _FAQTile(
                        question: faq['question']!,
                        answer: faq['answer']!,
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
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
    );
  }

  //  Widget _buildBottomNav() {
  //     final isDark = Theme.of(context).brightness == Brightness.dark;

  //     final List<Color> selectedColors = [
  //       Colors.deepPurple,
  //       Colors.teal,
  //       Colors.orange,
  //       Colors.pink,
  //       Colors.green,
  //       Colors.redAccent,
  //     ];

  //     final icons = [
  //       Icons.home_rounded,
  //       Icons.info_outline_rounded,
  //       Icons.help_outline_rounded,
  //       Icons.feedback_outlined,
  //       Icons.privacy_tip_outlined,
  //       Icons.logout,
  //     ];

  //     final labels = [
  //       'Home',
  //       'About Us',
  //       'FAQs',
  //       'Feedback',
  //       'Privacy',
  //       'Logout',
  //     ];

  //     return Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
  //     child: Container(
  //        decoration: BoxDecoration(
  //         gradient: LinearGradient(
  //           colors: isDark
  //               ? [Color(0xFF866EB0), Color(0xFF24242E)]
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

class _FAQTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FAQTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(
        question,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white70
              : Colors.black87,
        ),
      ),
      children: [
        Text(
          answer,
          style: TextStyle(
            fontSize: 14.5,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key, required this.toggleTheme});

  final VoidCallback toggleTheme;

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _feedbackController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _messageController = TextEditingController();
  double _rating = 3.0;

  final bool _isLoading = false;
  CollectionReference get _feedbacks => _firestore.collection('feedbacks');

  User? get currentUser => _auth.currentUser;

  // void _submitFeedback() async {
  //   final feedbackText = _feedbackController.text.trim();
  //   final email = _emailController.text.trim();

  //   if (feedbackText.isEmpty || currentUser == null || email.isEmpty) return;
  //   if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Please enter a valid email.')),
  //     );
  //     return;
  //   }

  //   final uid = currentUser!.uid;
  //   final timestamp = DateTime.now();

  //   final feedbackData = {
  //     'email': email,
  //     'feedback': feedbackText,
  //     'rating': _rating,
  //     'timestamp': timestamp,
  //   };

  //   try {
  //     // Save feedback under users > uid > feedback > auto-id
  //     await _firestore
  //         .collection('users')
  //         .doc(uid)
  //         .collection('feedback')
  //         .add(feedbackData);

  //     // Optionally also save it to global feedbacks collection to show all
  //     await _firestore.collection('feedbacks').add({
  //       ...feedbackData,
  //       'uid': uid,
  //     });

  //     _emailController.clear();
  //     _feedbackController.clear();
  //     setState(() => _rating = 3.0);

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Feedback submitted successfully!')),
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
  //   }
  // }

   Future<void> _sendEmail(String message) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'aqsajamil973@gmail.com',
      queryParameters: {
        'subject': 'AINest Feedback',
        'body': message,
      },
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

 Future<void> submitFeedbackAndEmail() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final message = _messageController.text.trim();
    final uid = currentUser?.uid;
    if (uid == null) return;

    final feedbackData = {
      'email': email,
      'feedback': message,
      'rating': _rating,
      'timestamp': DateTime.now(),
    };

    try {
      await _firestore.collection('users').doc(uid).collection('feedback').add(feedbackData);
      await _firestore.collection('feedbacks').add({...feedbackData, 'uid': uid});

      await _sendEmail(message);

      _emailController.clear();
      _messageController.clear();
      setState(() => _rating = 3.0);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback submitted successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }


  int _selectedIndex = 3;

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

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Logout"),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _logoutUser(context);
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  void _logoutUser(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = isDark
        ? [Colors.deepPurple, Color(0xFF1E1E2C)]
        : [const Color(0xFFFFB6C1), const Color(0xFFD1C4E9), Color(0xFFB3E5FC)];

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: Text('Feedback', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15),),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          // padding: const EdgeInsets.all(20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
           child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(
                 padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                  // color: isDark
                  //     ? Colors.white10.withOpacity(0.2)
                  //     : Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                     BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  // crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Lottie.asset(
                        'assets/lottie/feedback.json',
                       height: 160,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Padding(
                    //   padding: const EdgeInsets.all(16.0),
                    //   child: Container(
                    //     decoration: BoxDecoration(
                    //       color: isDark
                    //           ? Colors.white.withOpacity(0.05)
                    //           : Colors.white.withOpacity(0.25),
                    //       borderRadius: BorderRadius.circular(20),
                    //       boxShadow: [
                    //         BoxShadow(
                    //           color: Colors.black.withOpacity(0.1),
                    //           blurRadius: 10,
                    //           offset: const Offset(0, 5),
                    //         ),
                    //       ],
                    //     ),
                    //     padding: const EdgeInsets.all(16.0),
                        // child: Form(
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              Text(
                                'We value your feedback. Let us know your thoughts below.',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.white70
                                      : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _emailController,
                               decoration: InputDecoration(
                              labelText: 'Your Email',
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                                validator: (value) {
                              if (value == null ||
                                  !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                                return 'Enter a valid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                              TextFormField(
                            controller: _messageController,
                            maxLines: 4,
                            decoration: InputDecoration(
                              labelText: 'Your Feedback',
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (value) =>
                                value == null || value.isEmpty ? 'Enter feedback' : null,
                          ),
                          const SizedBox(height: 12),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("Rate us:"),
                                  Row(
                                    children: List.generate(5, (i) {
                                      return IconButton(
                                        onPressed: () => setState(() => _rating = i + 1.0),
                                    icon: Icon(
                                          _rating > i ? Icons.star : Icons.star_border,
                                      color: Colors.amber,
                                        ),
                                  );
                                }),
                              ),
                            ],
                          ),
                              const SizedBox(height: 12),

                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                              icon: const Icon(Icons.send),
                              label: const Text("Submit"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    isDark ? Colors.deepPurpleAccent : Colors.blueAccent,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: submitFeedbackAndEmail,
                            ),
                          ),
                        ],
                      ),
                    ),
                            const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Recent Feedbacks",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 300, // fixed height to avoid overflow
                      child: StreamBuilder(
                        stream: _firestore
                            .collection('feedbacks')
                            .orderBy('timestamp', descending: true)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          final docs = snapshot.data!.docs;
                          if (docs.isEmpty) {
                            return const Center(child: Text("No feedbacks yet."));
                          }

                          return ListView.builder(
                            itemCount: docs.length,
                            itemBuilder: (context, index) {
                              final doc = docs[index];
                              final data = doc.data();

                              final feedback = data['feedback'] ?? 'No feedback';
                              final email = data['email'] ?? 'Anonymous';
                              final rating = (data['rating'] ?? 0).toInt();
                              final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
                              final reply = data['reply'] ?? "";
                              final repliedAt = (data['repliedAt'] as Timestamp?)?.toDate();

                              return Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                margin: const EdgeInsets.only(bottom: 8),
                                elevation: 2,
                                child: ListTile(
                                  title: Text(feedback),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("By: $email"),
                                      if (timestamp != null)
                                        Text(
                                          DateFormat("dd-MMM-yyyy HH:mm").format(timestamp),
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      Row(
                                        children: List.generate(5, (i) {
                                          return Icon(
                                            i < rating ? Icons.star : Icons.star_border,
                                            size: 16,
                                            color: Colors.amber,
                                          );
                                        }),
                                      ),
                                      const SizedBox(height: 6),

                                      /// 🔹 Show admin reply if available
                                      if (reply.isNotEmpty) ...[
                                        Text(
                                          "Admin reply:",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.deepPurple.shade700,
                                          ),
                                        ),
                                        Text(reply),
                                        if (repliedAt != null)
                                          Text(
                                            "(${DateFormat("dd-MMM-yyyy HH:mm").format(repliedAt)})",
                                            style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                                          ),
                                      ] else
                                        const Text(
                                          "No reply yet",
                                          style: TextStyle(color: Colors.grey),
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
    );
  }
}

class PolicyPage extends StatefulWidget {
  const PolicyPage({super.key, required this.toggleTheme});

  final VoidCallback toggleTheme;

  @override
  State<PolicyPage> createState() => _PolicyPageState();
}

class _PolicyPageState extends State<PolicyPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  Future<void> _sendEmail() async {
    if (_formKey.currentState!.validate()) {
      final Uri email = Uri(
        scheme: 'mailto',
        path: 'support@ainestapp.com',
        query:
            'subject=Support Request from ${_nameController.text}&body=${_messageController.text}\n\nFrom: ${_emailController.text}',
      );
      if (await canLaunchUrl(email)) {
        await launchUrl(email);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open email client')),
        );
      }
    }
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
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _logoutUser(context);
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  void _logoutUser(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
  }

  int _selectedIndex = 4;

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Privacy Policy & Support", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15),),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  colors: [Colors.deepPurple, Color(0xFF1E1E2C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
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
            padding: const EdgeInsets.all(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white10.withOpacity(0.2)
                        : Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.2),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Privacy Policy Section ---
                      Center(
                        child: Lottie.asset(
                          'assets/lottie/policy.json',
                          height: 180,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "AINest values your privacy. We securely store your personal information such as mood logs, fitness data, learning progress, and app interactions. This data is used solely to personalize your experience.",
                        style: GoogleFonts.poppins(
                          fontSize: 15.5,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Data Collection",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "We collect user-input data including entries from MindSpace, FlowOne, EatRight, Fitness, Circle Community, and Learning Hub. All data is encrypted and not shared with third parties.",
                        style: GoogleFonts.poppins(
                          fontSize: 15.5,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Data Retention",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "We retain user data for as long as you use the app. You can delete your data at any time by accessing the settings page.",
                        style: GoogleFonts.poppins(
                          fontSize: 15.5,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Divider(
                        color: isDark ? Colors.white30 : Colors.grey.shade400,
                      ),
                      const SizedBox(height: 20),

                      // --- Support Form Section ---
                      Text(
                        "Need Support?",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Your Name',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'Please enter your name'
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null ||
                                    value.isEmpty ||
                                    !value.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _messageController,
                              decoration: const InputDecoration(
                                labelText: 'How can we help you?',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 4,
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'Please enter your message'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _sendEmail,
                              icon: const Icon(Icons.send),
                              label: const Text("Submit Support Request"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurpleAccent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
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
    );
  }
}
