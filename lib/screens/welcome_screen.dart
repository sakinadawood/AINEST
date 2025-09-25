import 'dart:async';
import 'package:ainest/screens/signin_screen.dart';
import 'package:ainest/screens/signup_screen.dart';
import 'package:ainest/widgets/custom_scaffold.dart';
import 'package:ainest/widgets/welcome_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final List<Offset> _bubbleOffsets = [
    const Offset(30, 100),
    const Offset(150, 220),
    const Offset(250, 50),
    const Offset(100, 400),
    const Offset(300, 350),
    const Offset(200, 600),
  ];
  final List<bool> _floatUp = List.generate(6, (index) => true);
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _playSplashSound();

    Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < _floatUp.length; i++) {
          _floatUp[i] = !_floatUp[i];
        }
      });
    });

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        _audioPlayer.stop();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        );
      }
    });
  }

  Future<void> _playSplashSound() async {
    await _audioPlayer.play(AssetSource('sounds/splashsound.wav'));
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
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
            // Bubbles
            ...List.generate(6, (index) {
              final offset = _bubbleOffsets[index];
              final double size = 60 + (index * 15);
              final double floatOffset = _floatUp[index] ? -12 : 12;

              return AnimatedPositioned(
                duration: const Duration(seconds: 2),
                curve: Curves.easeInOut,
                left: offset.dx,
                top: offset.dy + floatOffset,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05 + (index * 0.025)),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),

            // Center Logo + Text
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🖼 Logo Image (replace with your asset)
                  Image.asset(
                    'assets/images/logo.png', // 🔁 Make sure this path is correct
                    height: 150,
                  ),

                  const SizedBox(height: 20),

                  // App Name
                  Text(
                    "AINest",
                    style: GoogleFonts.poppins(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      foreground: Paint()
                        ..shader = const LinearGradient(
                          colors: [Color(0xFF604E52), Color(0xFF3E5861)],
                        ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Your Personalized Life Companion",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.black87,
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
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _navigateWithFade(BuildContext context, Widget page) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fade = Tween(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
          );
          return FadeTransition(opacity: fade, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color purple = Color(0xFFE5D1FA);
    const Color pink = Color(0xFFFAD3D1);

    return Scaffold(
      body: Stack(
        children: [
          // 🎞️ Animated background image
          Positioned.fill(
            child: Animate(
              effects: [
                FadeEffect(duration: 1200.ms),
                ScaleEffect(
                  begin: const Offset(1.1, 1.1),
                  end: const Offset(1.0, 1.0),
                  duration: 4.seconds,
                  curve: Curves.easeOut,
                ),
              ],
              child: Image.asset(
                'assets/images/bg1.jpg', // 🔁 Make sure this asset exists
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 🌫️ Optional semi-transparent overlay for readability
          Positioned.fill(
            child: Container(
              color: Colors.white.withOpacity(0.85),
            ),
          ),

          // 🧱 Foreground content (your original layout)
          CustomScaffold(
            child: Column(
              children: [
                Flexible(
                  flex: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Center(
                      child: Animate(
                        effects: [
                          FadeEffect(duration: 600.ms),
                          SlideEffect(
                            begin: const Offset(0, 0.2),
                            end: Offset.zero,
                            duration: 700.ms,
                          ),
                        ],
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Welcome Back!\n',
                                style: GoogleFonts.poppins(
                                  fontSize: 45.0,
                                  fontWeight: FontWeight.w700,
                                  foreground: Paint()
                                    ..shader = const LinearGradient(
                                      colors: [Color(0xFF604E52), Color(0xFF3E5861)]
                                    ).createShader(
                                      const Rect.fromLTWH(0, 0, 200, 70),
                                    ),
                                ),
                              ),
                              TextSpan(
                                text:
                                    '\nEnter personal details to your employee account',
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Flexible(
                //   flex: 1,
                //   child: Align(
                //     alignment: Alignment.bottomRight,
                //     child: Row(
                //       children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        Expanded(
                          child: WelcomeButton(
                            buttonText: 'Sign in',
                            onTap: () {
                              _navigateWithFade(context, const SignInScreen());
                            },
                            color: Colors.transparent,
                            textColor: Colors.black,
                          ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: WelcomeButton(
                            buttonText: 'Sign up',
                            onTap: () {
                              _navigateWithFade(context, const SignUpScreen());
                            },
                            color: Colors.white,
                            // textColor: lightColorScheme.primary,
                            textColor: Colors.black,
                          ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.2),
                       ),
                      ],
                    ),
                  ),
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}