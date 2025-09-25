import 'dart:async';
import 'dart:convert';

import 'package:ainest/screens/home_screen.dart';
import 'package:ainest/screens/signin_screen.dart';
import 'package:ainest/widgets/custom_scaffold.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:particles_flutter/particles_flutter.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  final _formSignupKey = GlobalKey<FormState>();
  bool agreePersonalData = true;
  bool isSigningUp = false;
  bool isPasswordVisible = false;

  final Color purple = const Color(0xFF6FC5FB);
  final Color pink = const Color(0xFFFFA3AB);

  Future<void> sendWelcomeEmail(String name, String email) async {
    const serviceId = 'service_24ozyq4';
    const templateId = 'template_c69eerd';
    const userId = 'woBsAbruIFngB4Umr';

    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final response = await http.post(
      url,
      headers: {
        'origin': 'http://localhost',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'service_id': serviceId,
        'template_id': templateId,
        'user_id': userId,
        'template_params': {
          'user_name': name,
          'user_email': email,
          'app_link': 'http://localhost:55377', // Replace with your app's link
        },
      }),
    );

    if (response.statusCode == 200) {
      print('✅ Email sent successfully!');
    } else {
      print('❌ Failed to send email: ${response.body}');
    }
  }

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

        // Main Content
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
                      key: _formSignupKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Get Started',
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

                          const SizedBox(height: 30),

                          _buildAnimatedBorderField(
                            label: 'Full Name',
                            hint: 'Enter your full name',
                            icon: Icons.person_outline,
                            controller: nameController,
                          ),
                          const SizedBox(height: 25),
                          _buildAnimatedBorderField(
                            label: 'Email',
                            hint: 'Enter your email',
                            icon: Icons.email_outlined,
                            controller: emailController,
                          ),
                          const SizedBox(height: 25),
                          _buildAnimatedBorderField(
                            label: 'Password',
                            hint: 'Create a password',
                            icon: Icons.lock_outline,
                            obscure: !isPasswordVisible,
                            controller: passController,
                            isPassword: true,
                            suffixIcon: IconButton(
                              icon: Icon(
                                isPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(
                                  () => isPasswordVisible = !isPasswordVisible,
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            children: [
                              Checkbox(
                                value: agreePersonalData,
                                onChanged: (val) =>
                                    setState(() => agreePersonalData = val!),
                                activeColor: purple,
                              ),
                              const Text('I agree to the '),
                              Text(
                                'processing of personal data',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: pink,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                if (_formSignupKey.currentState!.validate() &&
                                    agreePersonalData) {
                                  setState(() => isSigningUp = true);

                                  final name = nameController.text.trim();
                                  final email = emailController.text.trim();
                                  final password = passController.text.trim();

                                  try {
                                    final userCredential = await FirebaseAuth
                                        .instance
                                        .createUserWithEmailAndPassword(
                                          email: email,
                                          password: password,
                                        );

                                        // 🔤 Update Display Name in Firebase Auth
                                        await userCredential.user!.updateDisplayName(name);
                                        await userCredential.user!.reload(); // optional but useful for immediate UI reflection


                                    // 🔐 Send Email Verification
                                    await userCredential.user!
                                        .sendEmailVerification();
                                        
                                    // 💾 Save to Firestore
                                    await FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(userCredential.user!.uid)
                                        .set({
                                          'uid': userCredential.user!.uid,
                                          'name': name,
                                          'email': email,
                                          'plan_type': 'free_trial', // ✅ Default free plan
                                          'is_premium': false,  // Default false rakho
                                          'trial_start': Timestamp.now(), // Jab trial shuru hua
                                          'trial_end': Timestamp.fromDate(
                                            DateTime.now().add(Duration(days: 30)), // 🔹 7 din ka free trial
                                            // Agar 1 month dena ho to: Duration(days: 30)
                                          ),
                                          'created_at': Timestamp.now(),
                                        });

                                    // 📧 Send Welcome Email via EmailJS
                                    await sendWelcomeEmail(name, email);

                                    // ✅ Inform the user

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Verification email sent. Please check your inbox.',
                                        ),
                                      ),
                                    );

                                    // 🔄 Navigate to
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => EmailVerificationScreen(
                                          user: userCredential.user!,
                                          userName: name,
                                        ),
                                      ),
                                    );

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Signup successful!'),
                                      ),
                                    );

                                    // _formSignupKey.currentState?.reset();
                                    nameController.clear();
                                    emailController.clear();
                                    passController.clear();
                                  } on FirebaseAuthException catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.message ?? 'Signup failed',
                                        ),
                                      ),
                                    );
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Something went wrong'),
                                      ),
                                    );
                                  }

                                  setState(() => isSigningUp = false);
                                } else if (!agreePersonalData) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Please agree to the processing of personal data',
                                      ),
                                    ),
                                  );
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
                                isSigningUp ? 'Signing Up...' : 'Sign Up',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),

                          //const SizedBox(height: 30),

                          // Row(
                          //   children: [
                          //     Expanded(child: Divider(color: Colors.grey[300])),
                          //     const Padding(
                          //       padding: EdgeInsets.symmetric(horizontal: 10),
                          //       child: Text('Sign up with'),
                          //     ),
                          //     Expanded(child: Divider(color: Colors.grey[300])),
                          //   ],
                          // ),
                          // const SizedBox(height: 25),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          //   children: [
                          //     Logo(Logos.facebook_f),
                          //     Logo(Logos.twitter),
                          //     // GestureDetector(
                          //     // onTap: isSigningUp ? null : _signUpWithGoogle,
                          //     // child:
                          //     Logo(Logos.google),
                          //     // ),
                          //     Logo(Logos.apple),
                          //   ],
                          // ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Already have an account? "),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SignInScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Sign In',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: purple,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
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
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscure = false,
    bool isPassword = false,
    Widget? suffixIcon,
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
            obscureText: isPassword ? !isPasswordVisible : false,
            obscuringCharacter: '*',
            validator: (value) =>
                value == null || value.isEmpty ? 'Please enter $label' : null,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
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
              suffixIcon: suffixIcon,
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

  // Morphing animated circle social icons
  Widget _morphIcon(IconData iconData) {
    return Animate(
      effects: const [
        SlideEffect(
          begin: Offset(1, 0),
          end: Offset.zero,
          duration: Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        ),
        FadeEffect(duration: Duration(milliseconds: 400)),
      ],
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.shade200,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Icon(iconData, size: 24, color: Colors.black87),
      ),
    );
  }
}

class EmailVerificationScreen extends StatefulWidget {
  final String userName;
  final User user;

  const EmailVerificationScreen({
    super.key,
    required this.user,
    required this.userName,
  });

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  Timer? _checkEmailTimer;
  Timer? _resendCooldownTimer;
  bool _isEmailVerified = false;
  bool _isSendingAgain = false;
  int _cooldownSeconds = 0;
  bool isVerified = false;
  bool isChecking = false;

  @override
  void initState() {
    super.initState();
    _isEmailVerified = FirebaseAuth.instance.currentUser!.emailVerified;

    if (!_isEmailVerified) {
      FirebaseAuth.instance.currentUser!.sendEmailVerification();
      _startVerificationCheckTimer();
    }
  }

  void _startVerificationCheckTimer() {
    _checkEmailTimer = Timer.periodic(
      Duration(seconds: 5),
      (_) => _checkEmailVerified(),
    );
  }

  Future<void> _checkEmailVerified() async {
    setState(() => isChecking = true);
    await widget.user.reload(); // reload user data
    final refreshedUser = FirebaseAuth.instance.currentUser;

    if (refreshedUser != null && refreshedUser.emailVerified) {
      setState(() => isVerified = true);
      _checkEmailTimer?.cancel();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            toggleTheme: () {}, // Pass your toggle function here
          ),
        ),
      );
    } else {
      setState(() => isChecking = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Email not verified yet.')));
    }
  }

  void _startCooldown() {
    _cooldownSeconds = 30;
    _resendCooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_cooldownSeconds > 0) {
          _cooldownSeconds--;
        } else {
          _resendCooldownTimer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _checkEmailTimer?.cancel();
    _resendCooldownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isEmailVerified
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.mark_email_read_outlined,
                      size: 80,
                      color: Colors.deepPurple,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Verify your email",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "A verification link has been sent to your email. Please verify to continue.",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),

                    // 🔁 Resend Email Button
                    ElevatedButton.icon(
                      onPressed: _isSendingAgain
                          ? null
                          : () async {
                              setState(() => _isSendingAgain = true);
                              await FirebaseAuth.instance.currentUser!
                                  .sendEmailVerification();
                              setState(() => _isSendingAgain = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Verification email resent."),
                                ),
                              );
                            },
                      icon: const Icon(Icons.refresh),
                      label: const Text("Resend Email"),
                    ),
                    const SizedBox(height: 15),

                    // 🔽 Go to Login Button
                    TextButton(
                      onPressed: () {
                        FirebaseAuth.instance.signOut(); // Optional
                        Navigator.pushReplacementNamed(context, '/signin');
                      },
                      child: const Text(
                        "Go to Login",
                        style: TextStyle(color: Colors.deepPurple),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
