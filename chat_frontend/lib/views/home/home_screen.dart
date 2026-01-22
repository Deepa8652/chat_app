import 'package:flutter/material.dart';
import '../../storage/secure_storage.dart';
import '../auth/login_screen.dart';
import '../chat/chat_list_screen.dart';
import '../group/group_list_screen.dart';
import '../../services/socket_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    verifyToken();
    _tabController = TabController(length: 2, vsync: this);
  }

  void verifyToken() async {
    final token = await SecureStorage.getToken();
    final userId = await SecureStorage.getUserId();

    if (token == null || userId == null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  void logout() async {
    await SecureStorage.clearAll();
    SocketService.disconnect();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6C63FF);

    return Scaffold(
      // 1. We extend body so gradients from children look seamless
      // extendBodyBehindAppBar: true, 
      // Note: If we extend body, the children lists need top padding. 
      // For this design, a solid (but gradient) app bar is safer.
      
      appBar: AppBar(
        title: const Text(
          "Social Hub", 
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        elevation: 0,
        // Gradient Background for AppBar
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1A1A2E), 
                Color(0xFF16213E), 
              ],
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded, size: 20),
              color: Colors.white.withOpacity(0.8),
              onPressed: logout,
              tooltip: "Logout",
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            height: 45,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(25),
            ),
            child: TabBar(
              controller: _tabController,
              // Clean "Bubble" Indicator
              indicator: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withOpacity(0.5),
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 18),
                      SizedBox(width: 8),
                      Text("Chats"),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.groups_outlined, size: 18),
                      SizedBox(width: 8),
                      Text("Groups"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      // The body contains the lists which already have their own gradients.
      // We wrap them in a dark container to ensure no white flashes during swipes.
      body: Container(
        color: const Color(0xFF16213E),
        child: TabBarView(
          controller: _tabController,
          children: const [
            // Ensure ChatListScreen and GroupListScreen remove their own Scaffolds/AppBars 
            // if you want a purely nested look, BUT this works fine as is because 
            // the children function as independent screens.
            ChatListScreen(),
            GroupListScreen(),
          ],
        ),
      ),
    );
  }
}