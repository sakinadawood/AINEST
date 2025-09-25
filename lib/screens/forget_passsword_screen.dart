import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:particles_flutter/particles_flutter.dart';
import '../widgets/custom_scaffold.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _formForgetPasswordKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  final Color purple = const Color(0xFF6FC5FB);
  final Color pink = const Color(0xFFFFA3AB);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Particles background
        Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.85,
            width: double.infinity,
            child: CircularParticle(
              key: UniqueKey(),
              awayRadius: 80,
              numberOfParticles: 100,
              speedOfParticles: 1.5,
              height: double.infinity,
              width: double.infinity,
              onTapAnimation: true,
              particleColor: purple.withOpacity(0.3),
              awayAnimationDuration: const Duration(milliseconds: 600),
              maxParticleSize: 4,
              isRandSize: true,
              isRandomColor: false,
              awayAnimationCurve: Curves.easeInOutBack,
              enableHover: false,
              connectDots: false,
            ),
          ),
        ),

        // Main UI
        CustomScaffold(
          child: Column(
            children: [
              const Expanded(flex: 1, child: SizedBox(height: 10)),
              Expanded(
                flex: 7,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(25.0, 40.0, 25.0, 20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(40.0),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: purple.withOpacity(0.07),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formForgetPasswordKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontSize: 30.0,
                              fontWeight: FontWeight.w900,
                              foreground: Paint()
                                ..shader =
                                    LinearGradient(
                                      colors: [purple, pink],
                                    ).createShader(
                                      const Rect.fromLTWH(0, 0, 200, 70),
                                    ),
                            ),
                          ).animate().shimmer(duration: 1200.ms).fadeIn(),

                          const SizedBox(height: 12.0),

                          const Text(
                            'Enter your email and we\'ll send you a link to reset your password.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14.5,
                              color: Colors.black54,
                            ),
                          ),

                          const SizedBox(height: 40.0),

                          _buildAnimatedBorderField(
                            controller: _emailController,
                            label: 'Email',
                            hint: 'Enter your email',
                            icon: Icons.email_outlined,
                          ),

                          const SizedBox(height: 25.0),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                if (_formForgetPasswordKey.currentState!
                                    .validate()) {
                                  try {
                                    await FirebaseAuth.instance
                                        .sendPasswordResetEmail(
                                          email: _emailController.text.trim(),
                                        );

                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text('Email Sent'),
                                        content: const Text(
                                          'A password reset link has been sent to your email.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(
                                                context,
                                              ); // Close the dialog
                                              Navigator.pushReplacementNamed(
                                                context,
                                                '/signin',
                                              ); // 👈 Navigate
                                            },
                                            child: const Text('Go to Sign In'),
                                          ),
                                        ],
                                      ),
                                    );
                                  } on FirebaseAuthException catch (e) {
                                    String error = 'Something went wrong';
                                    if (e.code == 'user-not-found') {
                                      error = 'No user found for this email';
                                    } else if (e.code == 'invalid-email') {
                                      error = 'Invalid email address';
                                    }

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(error)),
                                    );
                                  }
                                }
                              },

                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6FC5FB),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              child: Text(
                                'Send Reset Link',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 25.0),

                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text(
                              'Back to Sign In',
                              style: TextStyle(
                                color: Colors.black54,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedBorderField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return Animate(
      effects: const [FadeEffect(duration: Duration(milliseconds: 800))],
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [purple.withOpacity(0.8), pink.withOpacity(0.8)],
          ),
        ),
        padding: const EdgeInsets.all(1.7),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextFormField(
            controller: controller,
            validator: (value) =>
                value == null || value.isEmpty ? 'Please enter $label' : null,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
              // floatingLabelBehavior: FloatingLabelBehavior.auto,
              prefixIcon: Animate(
                effects: const [
                  SlideEffect(
                    duration: Duration(milliseconds: 400),
                    begin: Offset(-1, 0),
                  ),
                  FadeEffect(duration: Duration(milliseconds: 400)),
                ],
                child: Icon(icon, color: const Color(0xFFC137D9)),
              ),
              labelText: label,
              labelStyle: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.black26),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
