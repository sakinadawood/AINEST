import 'package:ainest/screens/adminpanel.dart';
import 'package:ainest/screens/forget_passsword_screen.dart';
import 'package:ainest/screens/home_screen.dart';
import 'package:ainest/screens/signup_screen.dart';
import 'package:ainest/widgets/custom_scaffold.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:particles_flutter/particles_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formSignInKey = GlobalKey<FormState>();
  bool rememberPassword = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isPasswordVisible = false;

  final Color purple = const Color(0xFF6FC5FB);
  final Color pink = const Color(0xFFFFA3AB);
  final Color bgWhite = Colors.white;

  // 🆕 Helper function to check if user is admin
Future<bool> isAdminUser(String uid) async {
  final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
  if (doc.exists) {
    final data = doc.data();
    return data?['role'] == 'admin';
  }
  return false;
}

void loginWithGoogle() async {
  try {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

    if (googleUser == null) return; // User cancelled sign-in

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken, // Make sure you're using correct version
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

   final User? user = userCredential.user;

    if (user != null) {
      final userName = user.displayName ?? 'User';
      final userEmail = user.email ?? '';
      final uid = user.uid;

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (!userDoc.exists) {
         final DateTime now = DateTime.now();
  final DateTime trialEnds = now.add(const Duration(days: 30)); // 🔹 1 week trial

        // 🆕 Add user to Firestore
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'uid': uid,
          'name': userName,
          'email': userEmail,
          'photoURL': user.photoURL ?? '',
          'created_at': Timestamp.now(),
          'login_provider': 'google',
          'plan_type': 'free_trial', // ✅ Default free plan
          'is_premium': false,        // 🔹 Default false
          'trial_start': Timestamp.fromDate(now),
          'trial_end': Timestamp.fromDate(trialEnds),
          'role': 'user', // 🔹 Default role
          'last_login': Timestamp.now(),  
        });
      }
      else {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'last_login': Timestamp.now(),
        });
      }

      // ✅ Add log for login
      await addLog(uid, "login", provider: "google");

      // ✅ Send Welcome Email via EmailJS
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
            'user_name': userName,
            'user_email': userEmail,
          },
        }),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ Welcome email sent successfully");
      } else {
        debugPrint("❌ Failed to send email: ${response.body}");
      }

       // ✅ Check admin role
        bool isAdmin = await isAdminUser(uid);

        if (isAdmin) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminSplash()));
        } else {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(toggleTheme: () {  },)));
        }
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Google sign-in failed: $e")),
    );
  }
}

Future<void> addLog(String uid, String event, {String provider = "email"}) async {
  await FirebaseFirestore.instance.collection('logs').add({
    'uid': uid,
    'event': event, // login/logout
    'timestamp': FieldValue.serverTimestamp(),
    'login_provider': provider,
    'device': "web", // aap chahe to platform check karke set kar sakti ho
  });
}

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Particle background just under the white card
        Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.85,
            width: double.infinity,
            child: CircularParticle(
              key: UniqueKey(),
              awayRadius: 80,
              numberOfParticles: 120,
              speedOfParticles: 1.5,
              height: double.infinity,
              width: double.infinity,
              onTapAnimation: true,
              particleColor: purple.withOpacity(0.3),
              awayAnimationDuration: const Duration(milliseconds: 600),
              maxParticleSize: 4,
              isRandSize: true,
              isRandomColor: false, // ✅ REQUIRED NOW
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
              const Expanded(flex: 1, child: SizedBox()),

              Expanded(
                flex: 7,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(25.0, 40.0, 25.0, 20.0),
                  decoration: BoxDecoration(
                    color: bgWhite,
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
                      key: _formSignInKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Heading
                          Text(
                                'Welcome Back',
                                style: GoogleFonts.poppins(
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
                              )
                              .animate()
                              .shimmer(duration: 1200.ms)
                              // .slideY(begin: -0.4)
                              .fadeIn(),

                          const SizedBox(height: 30),

                          // Email field
                          _buildModernInput(
                            label: "Email Address",
                            hint: "Enter your email",
                            icon: Icons.email_outlined,
                            obscure: false,
                            controller: emailController,
                          ),
                          const SizedBox(height: 20),

                          // Password field
                          _buildModernInput(
                            label: "Password",
                            hint: "Enter your password",
                            icon: Icons.lock_outline,
                            obscure: true,
                            controller: passwordController,
                            isPassword: true,
                          ),
                          const SizedBox(height: 25),

                          // Remember me + Forgot
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                    value: rememberPassword,
                                    onChanged: (val) {
                                      setState(() {
                                        rememberPassword = val!;
                                      });
                                    },
                                    activeColor: purple,
                                  ),
                                  const Text(
                                    'Remember me',
                                    style: TextStyle(color: Colors.black45),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ForgetPasswordScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Forgot password?',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: pink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),

                          // Sign In Button
                          Animate(
                            effects: const [
                              SlideEffect(
                                begin: Offset(-1, 0),
                                end: Offset.zero,
                                duration: Duration(milliseconds: 500),
                              ),
                              FadeEffect(duration: Duration(milliseconds: 500)),
                            ],
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (_formSignInKey.currentState!.validate()) {

                                    try {
                                      final UserCredential userCredential =
                                          await FirebaseAuth.instance
                                              .signInWithEmailAndPassword(
                                                email: emailController.text
                                                    .trim(),
                                                password: passwordController
                                                    .text
                                                    .trim(),
                                              );

                                              final user = userCredential.user;

                                      // ✅ Navigate to Home after successful login
                                     if (user != null && user.emailVerified) {

                                      // ✅ Update last_login
                                      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
                                        'last_login': Timestamp.now(),
                                      });

                                      // ✅ Add log for login
                                      await addLog(user.uid, "login", provider: "email");

                                       // ✅ Check admin role
                                      bool isAdmin = await isAdminUser(user.uid);
                                      if (isAdmin) {
                                        // 🔹 Navigate to Admin Panel
                                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminSplash()));
                                      } else {
                                        // 🔹 Normal user → go to Home
                                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(toggleTheme: () {  },)));
                                      }
                                    } else {
                                      // ❌ Email is not verified
                                      await FirebaseAuth.instance.signOut();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("Please verify your email before logging in.")),
                                      );
                                       // Optionally: resend verification
                                    await user?.sendEmailVerification();
                                  }
                                    } on FirebaseAuthException catch (e) {
                                      String message = 'Login failed';
                                      if (e.code == 'user-not-found') {
                                        message =
                                            'No user found for that email.';
                                      } else if (e.code == 'wrong-password') {
                                        message = 'Incorrect password.';
                                      }
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text(message)),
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
                                  'Sign In',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),

                          // Divider
                          Row(
                            children: [
                              Expanded(
                                child: Divider(color: Colors.grey.shade300),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'Or sign in with',
                                  style: TextStyle(color: Colors.black45),
                                ),
                              ),
                              Expanded(
                                child: Divider(color: Colors.grey.shade300),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                       // Social Icons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // Logo(Logos.facebook_f),
                            // Logo(Logos.twitter),
                           GestureDetector(
                              onTap: loginWithGoogle,
                              child: Logo(Logos.google),
                            ),
                            // Logo(Logos.apple), // ← Moved this inside the Row
                          ],
                        ),

                          const SizedBox(height: 20),

                          // Sign Up text
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Don\'t have an account? ',
                                style: TextStyle(color: Colors.black45),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SignUpScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Sign up',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: pink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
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

  // Stylish morph-style animated text input field
  Widget _buildModernInput({
    required String label,
    required String hint,
    required IconData icon,
    required bool obscure,
    required TextEditingController controller,
    bool isPassword = false,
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
            obscureText: isPassword ? !isPasswordVisible : obscure,
            obscuringCharacter: '•',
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
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        isPasswordVisible
                           ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                    )
                  : null,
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
