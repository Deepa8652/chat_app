import 'package:flutter/material.dart';
import '../../services/socket_service.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';

class GroupChatScreen extends StatefulWidget {
  final String groupId;
  final String groupName;
  final String myId;

  const GroupChatScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.myId,
  });

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController(); // Added for auto-scroll
  List messages = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
    SocketService.setActiveChat(widget.groupId);
  }

  @override
  void dispose() {
    SocketService.clearActiveChat();
    messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void loadHistory() async {
    final res = await ApiService.getGroupMessages(widget.groupId);
    setState(() {
      messages = res;
    });
    _scrollToBottom();
  }

  void sendMessage() {
    print("📤 UI SEND BUTTON PRESSED");

    if (messageController.text.trim().isEmpty) return;

    final msgData = {
      "senderId": widget.myId,
      "groupId": widget.groupId,
      "text": messageController.text.trim(),
    };

    SocketService.sendGroupMessage(msgData, (ack) {
      print("✅ GROUP ACK: $ack");

      if (ack["success"] == true) {
        setState(() {
          messages.add(ack["message"]);
        });
        _scrollToBottom();
      }
    });

    messageController.clear();
  }

  // Helper to scroll to latest message
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6C63FF);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E).withOpacity(0.9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.groups_rounded, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.groupName,
                style: const TextStyle(color: Colors.white, fontSize: 18),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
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
                  Color(0xFF2E2E4E), // Slightly lighter
                ],
              ),
            ),
          ),

          // 2. Chat Content
          Column(
            children: [
              const SizedBox(height: 90), // Spacing for AppBar

              // Message List
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    // Handle case where sender is an object or string ID
                    final senderId = msg["sender"] is Map ? msg["sender"]["_id"] : msg["sender"];
                    final senderName = msg["sender"] is Map ? msg["sender"]["name"] : null;
                    
                    final isMe = senderId == widget.myId;

                    return _buildGroupMessageBubble(msg["text"], isMe, senderId, senderName);
                  },
                ),
              ),

              // Input Area
              _buildInputArea(primaryColor),
            ],
          ),
        ],
      ),
    );
  }

  // --- Widget: Group Message Bubble ---
  Widget _buildGroupMessageBubble(String text, bool isMe, String senderId, String? senderName) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar for Others
          if (!isMe) 
            CircleAvatar(
              radius: 14,
              backgroundColor: _getAvatarColor(senderId),
              child: Text(
                senderName != null ? senderName[0].toUpperCase() : "?",
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          
          if (!isMe) const SizedBox(width: 8),

          // Message Bubble
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                // Sender Name Label (Optional, if available)
                if (!isMe && senderName != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 2),
                    child: Text(
                      senderName,
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10),
                    ),
                  ),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    // Gradient for Me, Solid Glass for Others
                    gradient: isMe
                        ? const LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF8C84FF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: isMe ? null : Colors.white.withOpacity(0.1),
                    
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(2),
                      bottomRight: isMe ? const Radius.circular(2) : const Radius.circular(16),
                    ),
                  ),
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Widget: Input Area ---
  Widget _buildInputArea(Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: messageController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Message group...",
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            
            // Send Button
            GestureDetector(
              onTap: sendMessage,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [primaryColor, const Color(0xFF8C84FF)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Generate consistent colors for User IDs so User A always has the same color
  Color _getAvatarColor(String id) {
    if (id.isEmpty) return Colors.grey;
    final int hash = id.codeUnits.fold(0, (p, c) => p + c);
    final colors = [
      const Color(0xFFFF6B6B),
      const Color(0xFF4ECDC4),
      const Color(0xFFFFD93D),
      const Color(0xFFFF9F43),
      const Color(0xFF2E86DE),
      const Color(0xFF6C63FF),
    ];
    return colors[hash % colors.length];
  }
}