import 'dart:ui';
import 'package:ainest/screens/upgrade_modal.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback toggleTheme;
  final ValueNotifier<bool> isDarkModeNotifier;

  final bool isDarkMode;
  const ProfilePage({
    super.key,
    required this.toggleTheme,
    required this.isDarkMode,
    required this.isDarkModeNotifier,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  
  final user = FirebaseAuth.instance.currentUser;
   final FirebaseAuth _auth = FirebaseAuth.instance;
  String mood = '';
  String reason = '';
  String aiSuggestion = '';
  DateTime? timestamp;
  bool _showMood = false;
  String updatedName = '';

   Future<void> _confirmLogout() async {
    final doLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Logout')),
        ],
      ),
    );

    if (doLogout == true) {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
      await _auth.signOut();
      Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
    }
  }

  void _logoutUser(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
  }

    int _selectedIndex = 5;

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

  Future<void> _fetchLatestCheckin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final moodRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('checkins')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();

    final snapshot = await moodRef;
    if (snapshot.docs.isNotEmpty) {
      final data = snapshot.docs.first.data();
      setState(() {
        mood = data['mood'] ?? '';
        reason = data['label'] ?? '';
        aiSuggestion = data['ai_suggestion'] ?? '';
        timestamp = (data['timestamp'] as Timestamp).toDate();
        _showMood = false; // Reset before fade-in
      });
      // Trigger fade-in after short delay
      await Future.delayed(Duration(milliseconds: 100));
      setState(() {
        _showMood = true;
      });
    } else {
      setState(() {
        mood = '';
        reason = 'No mood data found';
        _showMood = true;
      });
    }
  }

  Future<void> _logout() async {
    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/signin');
  }

void _openSettings() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => SettingsPage(
        toggleTheme: widget.toggleTheme,
        isDarkMode: widget.isDarkModeNotifier.value,
        isDarkModeNotifier: widget.isDarkModeNotifier,
      ),
    ),
  );
}

  Future<String> getDisplayName() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();
    return doc.data()?['displayName'] ?? user!.displayName ?? 'Guest User';
  }

String _getInitials(User? user) {
  if (user == null) return '?';
  
  // Use displayName if available
  final displayName = user.displayName;
  if (displayName != null && displayName.trim().isNotEmpty) {
    return displayName.trim()[0].toUpperCase();
  }

  // Fallback: Use email initial
  final email = user.email;
  if (email != null && email.isNotEmpty) {
    return email[0].toUpperCase();
  }

  return '?';
}

 String _formatTimestamp(DateTime? dt) {
    if (dt == null) return 'Unknown';
    return DateFormat('MMM d, yyyy • h:mm a').format(dt);
  }
  
  @override
  void initState() {
    super.initState();
    _fetchLatestCheckin();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
     final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final gradient = isDark
        ? [Colors.deepPurple, const Color(0xFF1E1E2C)]
        : [
            const Color(0xFFFFB6C1),
            const Color(0xFFD1C4E9),
            const Color(0xFFB3E5FC),
          ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          "Profile",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
            tooltip: 'Settings',
          ),
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.toggleTheme,
            tooltip: 'Toggle theme',
          ),
        ],
      ),
     body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
          ),

          // Subtle blur layer for glassy feel
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18), child: Container(color: Colors.black.withOpacity(0.06))),

          // Content (scrollable to avoid pixel overflow)
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
                children: [
               const SizedBox(height: 42), // spacing to account for app bar overlap
                  // Avatar
                  CircleAvatar(
                  radius: 52,
                  backgroundColor: Colors.white,
                  backgroundImage: user?.photoURL != null
                      ? NetworkImage(user!.photoURL!)
                      : null,
                  child: user?.photoURL == null
                      ? Text(
                           _getInitials(user),
                           style: GoogleFonts.poppins(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                FutureBuilder<String>(
                  future: getDisplayName(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    }
                    return Text(
                      snapshot.data ?? 'Guest User',
                      style: GoogleFonts.poppins(
                         fontSize: screenWidth * 0.05,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
                Text(
                  user?.email ?? "No email",
                  style: GoogleFonts.poppins(color: Colors.grey[700], fontSize: screenWidth * 0.04,),
                ),
                const SizedBox(height: 30),

                // 📊 Mood Stats
                 Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 6)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Latest Mood Check-in", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
                        const SizedBox(height: 12),

                          if (_showMood)
                             Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // mood + date row
                              Row(
                                children: [
                                  // mood emoji(s) - smaller to avoid huge text
                                  
                          Text("🧠 Mood: $mood", style: const TextStyle(fontSize: 20),),
                          const SizedBox(width: 12),
                          // Text("📋 Reason: $reason",
                          //   style: GoogleFonts.poppins(
                          //     fontSize: 16,
                          //     color: Colors.black87,
                          //   ),
                          // ),
                          Flexible(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Text(
                                        //   mood.isNotEmpty ? mood.toUpperCase() : 'UNKNOWN',
                                        //   style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
                                        // ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _formatTimestamp(timestamp),
                                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                          Text("💡 AI Suggestion:",
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text(
                                aiSuggestion,
                                style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87, fontStyle: FontStyle.italic),
                              ),
                            ],
                          )
                         else
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text("No recent mood check-in found.", style: GoogleFonts.poppins(fontSize: 14)),
                          ),
                      ],
                    ),
                  ),
                    const SizedBox(height: 26),
                  // Buttons row (settings & logout)
                  Row(
                    children: [
                      // Expanded(
                      //   child: OutlinedButton.icon(
                      //     onPressed: _openSettings,
                      //     icon: const Icon(Icons.settings_outlined),
                      //     label: const Text("Settings"),
                      //     style: OutlinedButton.styleFrom(
                      //       padding: const EdgeInsets.symmetric(vertical: 14),
                      //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      //     ),
                      //   ),
                      // ),
                      // const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _confirmLogout,
                          icon: const Icon(Icons.logout),
                          label: const Text("Logout"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),

        /// maps mood string to an emoji (fallback to simple smile)
       bottomNavigationBar: Container(
        decoration: BoxDecoration(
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
              selectedItemColor: Colors.orange,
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
                BottomNavigationBarItem(icon: Icon(Icons.person), label: 'You'),
              ],
            ),
          ),
        // ),
      ),
    );
  }

   String _moodToEmoji(String moodRaw) {
    final m = moodRaw.toLowerCase();
    final map = {
      'happy': '😄',
      'sad': '😢',
      'angry': '😠',
      'anxious': '😟',
      'excited': '🤩',
      'tired': '😴',
      'confused': '😕',
      'calm': '😌',
      'motivated': '💪',
      'neutral': '🙂',
      'unknown': '🙂',
    };
    return map[m] ?? (m.isNotEmpty ? m.characters.first : '🙂');
  }
}

// ⚙️ SETTINGS PAGE IMPLEMENTATION
class SettingsPage extends StatefulWidget {
    final ValueNotifier<bool> isDarkModeNotifier;
  final VoidCallback toggleTheme;
  final bool isDarkMode;

  const SettingsPage({
    super.key,
    required this.toggleTheme,
    required this.isDarkMode,
    required this.isDarkModeNotifier,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  final TextEditingController _nameController = TextEditingController();
  final user = FirebaseAuth.instance.currentUser;
  bool _isSaving = false;

Future<void> _saveThemePreference(bool isDark) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({'isDarkMode': isDark}, SetOptions(merge: true));
    }
  }

  Future<void> _saveChanges(bool isDark) async {
    setState(() => _isSaving = true);

    await FirebaseFirestore.instance.collection('users').doc(user!.uid).set({
      'displayName': _nameController.text,
      'theme': isDark ? 'dark' : 'light',
    }, SetOptions(merge: true));

    setState(() => _isSaving = false);
    Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance.collection('users').doc(user!.uid).get().then((doc) {
      _nameController.text = doc.data()?['displayName'] ?? user!.displayName ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
     final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Settings",
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
           fontSize: screenWidth * 0.05,),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ProfilePage(
                  toggleTheme: widget.toggleTheme,
                  isDarkMode:  widget.isDarkModeNotifier.value,
                  isDarkModeNotifier: widget.isDarkModeNotifier,
                ),
              ),
            );
          },
        ),
      ),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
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
          ), 

            // Glass effect overlay
           BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(color: Colors.black.withOpacity(0.1)),
          ),

             SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Change Name Card
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Change Name", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: "Enter your name",
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.9),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Dark Mode Toggle Card
                  GlassCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Dark Mode", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                        ValueListenableBuilder<bool>(
                          valueListenable: widget.isDarkModeNotifier,
                          builder: (context, val, _) {
                            return Switch(
                              value: val,
                              onChanged: (newVal) {
                                widget.isDarkModeNotifier.value = newVal;
                                _saveThemePreference(newVal);
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                   const SizedBox(height: 20),

                  // 🚀 Upgrade Option
                  GlassCard(
                    child: ListTile(
                      leading: const Icon(Icons.upgrade),
                      title: const Text(
                        "Upgrade",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const UpgradeModal()),
                        );
                      },
                    ),
                  ),

              const Spacer(),
            // Save Changes Button
                  _isSaving
                      ? const CircularProgressIndicator()
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              _saveChanges(widget.isDarkModeNotifier.value);
                            },
                            icon: const Icon(Icons.save),
                            label: const Text("Save Changes"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              textStyle: const TextStyle(fontSize: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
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

// Glass-style card widget
class GlassCard extends StatelessWidget {
  final Widget child;

  const GlassCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3), // Glass effect or use white
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}