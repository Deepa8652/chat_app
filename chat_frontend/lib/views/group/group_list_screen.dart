import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../storage/secure_storage.dart';
import 'create_group_screen.dart';
import 'group_chat_screen.dart';

class GroupListScreen extends StatefulWidget {
  const GroupListScreen({super.key});

  @override
  State<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends State<GroupListScreen> {
  List groups = [];
  bool loading = true;
  String myId = "";

  @override
  void initState() {
    super.initState();
    loadGroups();
  }

  void loadGroups() async {
    myId = (await SecureStorage.getUserId())!;
    final res = await ApiService.getMyGroups(myId);

    if (mounted) {
      setState(() {
        groups = res;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6C63FF);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Your Groups",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              setState(() => loading = true);
              loadGroups();
            },
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        elevation: 10,
        child: Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF8C84FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Icon(Icons.group_add_rounded, size: 28),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
          );
          loadGroups(); // refresh list after returning
        },
      ),
      body: Stack(
        children: [
          // 1. Background Gradient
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
              ? const Center(child: CircularProgressIndicator(color: primaryColor))
              : groups.isEmpty
                  ? _buildEmptyState()
                  : _buildGroupList(),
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
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.groups_3_outlined, 
              size: 64, 
              color: Colors.white.withOpacity(0.4)
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "No groups yet",
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Create a group to start chatting",
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // --- Widget: Animated Group List ---
  Widget _buildGroupList() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 100, left: 16, right: 16, bottom: 80),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final g = groups[index];
        final String groupName = g["name"] ?? "Unnamed Group";

        // Staggered Animation
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 300 + (index * 100)),
          curve: Curves.easeOut,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 50 * (1 - value)),
              child: Opacity(opacity: value, child: child),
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
                backgroundColor: _getGroupColor(groupName),
                child: const Icon(Icons.people_alt_rounded, color: Colors.white),
              ),
              title: Text(
                groupName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                "Tap to enter chat",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 13,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white54,
                size: 16,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GroupChatScreen(
                      groupId: g["_id"],
                      groupName: groupName,
                      myId: myId,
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

  // Helper to generate consistent colors based on group name
  Color _getGroupColor(String name) {
    final colors = [
      const Color(0xFFFF6B6B), // Red
      const Color(0xFF4ECDC4), // Teal
      const Color(0xFFFFD93D), // Yellow
      const Color(0xFF6C63FF), // Purple
      const Color(0xFFFF9F43), // Orange
      const Color(0xFF2E86DE), // Blue
    ];
    // Use hash code to pick a color so the same group always gets the same color
    return colors[name.hashCode.abs() % colors.length];
  }
}