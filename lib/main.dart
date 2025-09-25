import 'package:ainest/screens/circle_community.dart';
import 'package:ainest/screens/eatright.dart';
import 'package:ainest/screens/growhub.dart';
import 'package:ainest/screens/art.dart';
import 'package:ainest/screens/adminpanel.dart';
import 'package:ainest/screens/home_screen.dart';
import 'package:ainest/screens/info_pages.dart';
import 'package:ainest/screens/flowzone.dart';
import 'package:ainest/screens/mind_space.dart';
import 'package:ainest/screens/profile.dart';
import 'package:ainest/screens/signin_screen.dart';
import 'package:ainest/screens/welcome_screen.dart';
import 'package:ainest/theme/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';
import 'firebase_options.dart';

// ✅ Global Dark Mode Controller
final ValueNotifier<bool> isDarkMode = ValueNotifier(false);

// ✅ Load theme from Firestore if user exists
Future<void> loadUserTheme() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final theme = doc.data()?['theme'];
    if (theme == 'dark') {
      isDarkMode.value = true;
    } else {
      isDarkMode.value = false;
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await loadUserTheme();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkMode,
      builder: (context, isDark, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'AINest',
          theme: isDark ? darkMode : lightMode,
           /// ✅ Auth Flow
          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasData && snapshot.data != null) {
                // ✅ Check if user is admin
                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('users')
                      .doc(snapshot.data!.uid)
                      .get(),
                  builder: (context, adminSnap) {
                    if (!adminSnap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final userData =
                        adminSnap.data!.data() as Map<String, dynamic>?;

                    if (userData != null && userData['role'] == 'admin') {
                      /// 🛠 Admin user → Show AdminSplash
                      return const AdminSplash();
                    } else {
                      /// Normal user → Home
                      return HomeScreen(toggleTheme: toggleTheme);
                    }
                  },
                );
              } else {
                /// Guest → Splash Screen
                return const SplashScreen();
              }
            },
          ),
          routes: {
            '/signin': (context) => const SignInScreen(),
            '/home': (context) => HomeScreen(toggleTheme: toggleTheme),

            // Info pages
            '/about': (context) => AboutUsPage(toggleTheme: toggleTheme),
            '/faq': (context) => FAQPage(toggleTheme: toggleTheme),
            '/feedback': (context) => FeedbackPage(toggleTheme: toggleTheme),
            '/policy': (context) => PolicyPage(toggleTheme: toggleTheme),

            // Profile and Settings
            '/Profile': (context) => ProfilePage(
              toggleTheme: toggleTheme,
              isDarkMode: isDarkMode.value, // ✅ Get the bool value
              isDarkModeNotifier: isDarkMode, 
            ),
            // '/settings': (context) => SettingsPage(
            //   toggleTheme: toggleTheme,
            //   isDarkMode: isDarkMode.value,
            //   isDarkModeNotifier: isDarkMode,
            // ),

            // Flowzone
            '/flow_welcome': (context) => const Splashflow(),
            '/Flowpage': (context) => const Flowzone(),
            // '/To-Do': (context) => const SmartToDoPage(),
            // '/Pomodoro': (context) => const PomodoroPage(),
            // '/Stats': (context) => const StatsPage(),
            // '/AiTips': (context) => const AITipsPage(),

            // Mind Space
            '/wellness_welcome': (context) => const SplashDecisions(),
            '/mindspace': (context) => const MindSpacePage(),
            // '/emotional': (context) => const EmotionalResetPage(),
            // '/mood': (context) => const MoodTrackerPage(),
            // '/journal': (context) => const JournalingPage(),
            // '/sound': (context) => const AmbientSoundsPage(),
            // '/meditation': (context) => const MeditationApp(),

            // EatRight
            '/eatright_welcome': (context) => const SplashEatRight(),
            '/eatright': (context) => const EatRightPage(),

            // GrowHub
            '/learnwelcome': (context) => const LearnOnboarding(),
            '/learnhub': (context) => const GrowHubPage(),

            // Circle Community
            '/community_welcome': (context) => const SplashCircle(),
            '/community_home': (context) => const JoinCirclePage(),
            // '/circle_screen': (context) => const CircleProfilePage(circleId: ''),
            // '/chat': (context) => const AnonymousChatRoom(),
            // '/buddy_chat': (context) => const BuddyMatchApp(),
            // '/cir_profile': (context) => const CircleCommunityPage(),

             // art
            '/art_welcome': (context) => const ArtSplash(),
            
            '/creative-art': (context) => const CreativeArtGalleryPage(),
            // '/mood-art': (context) => const MoodToArtPage(),
            // '/sketchbook': (context) => const DigitalSketchbookPage(),
            // '/gallery': (context) => const GalleryPage(),
            // '/tutorial': (context) => const ArtTutorialsPage(),
            // '/artidea': (context) => const AIArtIdeasPage(),

             // 🛠 Admin Panel
            '/adminsplash': (context) => const AdminSplash(),
            '/dashboard': (context) =>
                const AdminLayout(child: DashboardContent()),
            '/users': (context) =>
                const AdminLayout(child: UsersTab()),

                 // 🌿 MindSpace Section
  // '/mindspace/mindspace_admin': (context) =>
  //     const AdminLayout(child: MindSpaceAdminPage()),

  '/mindspace/moodtracker': (context) =>
      const AdminLayout(child: MoodTrackerTab()),

  '/mindspace/journaling': (context) =>
      const AdminLayout(child: JournalingTab()),

  '/mindspace/emotionalReset': (context) =>
      const AdminLayout(child: EmotionalResetTab()),

       '/mindspace/ambientSounds': (context) =>
      const AdminLayout(child: AmbientSoundsTab()),

  '/mindspace/meditations/allmeditations': (context) =>
      const AdminLayout(child: GuidedMeditationsTab()),

      // FlowZone
            '/flowzone/todo': (context) =>
      const AdminLayout(child: SmartToDoTab()),
            '/flowzone/pomo': (context) =>
      const AdminLayout(child: PomodoroTab()),
      '/flowzone/tips': (context) =>
      const AdminLayout(child: AITipsTab()),

      // Art
            '/art/gallery': (context) =>
      const AdminLayout(child: GalleryTab()),
            '/art/moodtoart': (context) =>
      const AdminLayout(child: MoodToArtTab()),
      '/art/artideas': (context) =>
      const AdminLayout(child: AIArtIdeasTab()),
      '/art/arttutorial': (context) =>
      const AdminLayout(child: ArtTutorialsTab()),

       // GrowHub
            '/growhub/fivemin': (context) =>
      const AdminLayout(child: FiveMinAiLearningTab()),
            '/growhub/progress': (context) =>
      const AdminLayout(child: ProgressTrackerTab()),
      '/growhub/challenge': (context) =>
      const AdminLayout(child: DailyChallengeTab()),

       // EatRight
            '/eatright/mealplanner': (context) =>
      const AdminLayout(child: MealPlannerTab()),
            '/eatright/grocerylist': (context) =>
      const AdminLayout(child: GroceryListTab()),
      '/eatright/trackfoodmood': (context) =>
      const AdminLayout(child: TrackFoodMoodTab()),
      '/eatright/nutri_tips': (context) =>
      const AdminLayout(child: NutritionTipsTab()),

       // Circle
            '/circle/joincircle': (context) =>
      const AdminLayout(child: JoinCircleTab()),
            '/circle/anonymouschatroom': (context) =>
      const AdminLayout(child: AnonymousChatRoomTab()),
      '/circle/buddyprofile': (context) =>
      const AdminLayout(child: BuddyMatchFlowTab()),
      '/circle/moodwall': (context) =>
      const AdminLayout(child: MoodWallTab()),

      '/adminfeedback': (context) =>
      const AdminLayout(child: FeedbackAdminPage()),
      '/premium': (context) =>
      const AdminLayout(child: PremiumAdminPage()),
      '/admin_setting': (context) =>
      const AdminLayout(child: DashboardSettingsPage()),

                       // ✅ Admin Panel Routes
            // '/adminsplash': (context) => const AdminPanelPage(),
            // '/dashboard': (context) => const DashboardContent(),
            // '/users': (context) => UserEngagementChartBox(),

            // // MindSpace
            // '/mindspace/mindspace_admin': (context) => const MindSpaceAdminPage(),
            // '/mindspace/moodtracker': (context) => const MoodTrackerTab(),
            // '/mindspace/journaling': (context) => const JournalingTab(),
            // '/mindspace/emotionalReset': (context) => const EmotionalResetTab(),
            // '/mindspace/ambientSounds': (context) => const AmbientSoundsTab(),

            // // Guided Meditations
            // '/mindspace/meditations/morning': (context) => const GuidedMeditationsTab(),
            // '/mindspace/meditations/stress': (context) => const GuidedMeditationsTab(),
            // '/mindspace/meditations/gratitude': (context) => const GuidedMeditationsTab(),
            // '/mindspace/meditations/night': (context) => const GuidedMeditationsTab(),

            // // Feedback & Premium
            // '/adminfeedback': (context) => const FeedbackAdminPage(),
            // '/premium': (context) => const PremiumAdminPage(),

            // // MindSpace
            // '/flowzone/flowzone_admin': (context) => const FlowZoneAdminPage(),
            // '/flowzone/todo': (context) => const SmartToDoTab(),
            // '/flowzone/pomo': (context) => const PomodoroTab(),
            // '/flowzone/ai': (context) => const AITipsTab(),

            // // Art
            // '/arts/art_admin': (context) => const ArtAdminPage(),
            // '/arts/gallery': (context) => const GalleryTab(),
            // '/arts/mood_to_art': (context) => const MoodToArtTab(),
            // '/arts/tutorials': (context) => const ArtTutorialsTab(),
            // '/arts/ai_ideas': (context) => const AIArtIdeasTab(),
            // '/arts/sketchbook': (context) => const DigitalSketchbookTab(),

            // // learn
            // '/growhub/five_min_ai': (context) => const  FiveMinAiLearningTab(),
            // '/growhub/articles': (context) => const LearningArticlesTab(),
            // '/growhub/progress': (context) => const ProgressTrackerTab(),
            // '/growhub/daily_challenge': (context) => const DailyChallengeTab(),
            // '/growhub/videos': (context) => const LearningVideosTab(),

            // // eat
            // '/eatright/meal_planner': (context) => const MealPlannerTab(),
            // '/eatright/nearby_restaurants': (context) => const NearbyRestaurantsTab(),
            // '/eatright/grocery_list': (context) => const GroceryListTab(),
            // '/eatright/recipes': (context) => const RecipesTab(),
            // '/eatright/trm ack_food_mood': (context) => const TrackFoodMoodTab(),
            // '/eatright/nutrition_tips': (context) => const NutritionTipsTab(),

            // // Circle
            // '/circle/join_circle': (context) => const JoinCircleTab(),
            // '/circle/anonymous_chat': (context) => const AnonymousChatRoomTab(),
            // '/circle/buddy_match': (context) => const BuddyMatchFlowTab(),
            // '/circle/mood_wall': (context) => const MoodWallTab(),
          },
        );
      },
    );
  }

   // ✅ Global Theme Toggle Function
  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
  }
}