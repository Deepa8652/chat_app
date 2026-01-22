import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../storage/secure_storage.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List users = [];
  bool loading = true;
  String myId = "";

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  void loadUsers() async {
    myId = (await SecureStorage.getUserId())!;
    final res = await ApiService.getAllUsers(myId);

    setState(() {
      users = res;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Messages",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: loadUsers,
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          )
        ],
      ),
      body: Stack(
        children: [
          // 1. Background Gradient (Same as Auth Screens)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A1A2E), // Dark Navy
                  Color(0xFF16213E), // Deep Blue
                  Color(0xFF4B4376), // Muted Purple
                ],
              ),
            ),
          ),

          // 2. Main Content
          loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
                )
              : users.isEmpty
                  ? _buildEmptyState()
                  : _buildUserList(),
        ],
      ),
    );
  }

  // --- Widget: Empty State ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_outlined, size: 80, color: Colors.white.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            "No users found",
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  // --- Widget: User List with Animation ---
  Widget _buildUserList() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 100, left: 16, right: 16, bottom: 20),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final String name = user["name"] ?? "Unknown";
        final String username = user["username"] ?? "";
        
        // Staggered Animation Wrapper
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          // Delays the animation based on index to create a "waterfall" effect
          duration: Duration(milliseconds: 400 + (index * 100)), 
          curve: Curves.easeOut,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 50 * (1 - value)), // Slides up
              child: Opacity(
                opacity: value, // Fades in
                child: child,
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05), // Glassmorphism
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: _getAvatarColor(index), // Dynamic color
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : "?",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              title: Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                "@$username",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),
              trailing: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: Color(0xFF6C63FF),
                  size: 20,
                ),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      myId: myId,
                      friendId: user["_id"],
                      friendName: user["name"],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  // Helper to generate consistent colorful avatars
  Color _getAvatarColor(int index) {
    final colors = [
      const Color(0xFFFF6B6B), // Red
      const Color(0xFF4ECDC4), // Teal
      const Color(0xFFFFD93D), // Yellow
      const Color(0xFF6C63FF), // Purple
      const Color(0xFFFF9F43), // Orange
      const Color(0xFF2E86DE), // Blue
    ];
    return colors[index % colors.length];
  }
}