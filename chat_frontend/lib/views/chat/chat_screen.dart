import 'package:flutter/material.dart';
import '../../services/socket_service.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';

class ChatScreen extends StatefulWidget {
  final String myId;
  final String friendId;
  final String friendName;

  const ChatScreen({
    super.key,
    required this.myId,
    required this.friendId,
    required this.friendName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController = TextEditingController();
  List messages = [];
  final ScrollController _scrollController = ScrollController(); // Added for auto-scroll

  @override
  void initState() {
    super.initState();
    loadHistory();
    SocketService.setActiveChat(widget.friendId);
  }

  @override
  void dispose() {
    SocketService.clearActiveChat();
    messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void loadHistory() async {
    final res = await ApiService.getMessages(widget.myId, widget.friendId);
    setState(() {
      messages = res;
    });
    _scrollToBottom();
  }

  void sendMessage() {
    if (messageController.text.trim().isEmpty) return;

    final msgData = {
      "senderId": widget.myId,
      "receiverId": widget.friendId,
      "text": messageController.text.trim(),
    };

    SocketService.sendMessage(msgData, (ack) {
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
      // Small delay to ensure list renders before scrolling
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
        backgroundColor: const Color(0xFF1A1A2E).withOpacity(0.9), // Semi-transparent top
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: primaryColor,
              radius: 18,
              child: Text(
                widget.friendName.isNotEmpty ? widget.friendName[0].toUpperCase() : "?",
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              widget.friendName,
              style: const TextStyle(color: Colors.white, fontSize: 18),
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
              // Spacer for AppBar height since we used extendBodyBehindAppBar
              const SizedBox(height: 90), 

              // Message List
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg["sender"] == widget.myId;
                    return _buildMessageBubble(msg["text"], isMe);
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

  // --- Widget: Message Bubble ---
  Widget _buildMessageBubble(String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75, // Max 75% width
        ),
        decoration: BoxDecoration(
          // Gradient for Me, Solid Glass for Friend
          gradient: isMe
              ? const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF8C84FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isMe ? null : Colors.white.withOpacity(0.1),
          
          // Rounded corners with "Tail" effect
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
    );
  }

  // --- Widget: Input Area ---
  Widget _buildInputArea(Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E), // Solid dark background for input area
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
                    hintText: "Type a message...",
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
}