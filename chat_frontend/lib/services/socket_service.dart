import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  static IO.Socket? socket;

  static void connect(String userId) {
    print("🔌 Trying to connect socket...");

    socket = IO.io(
      "http://10.0.2.2:5000", // 🔥 IMPORTANT for emulator
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .build(),
    );

    socket!.onConnect((_) {
      print("✅ SOCKET CONNECTED");
      socket!.emit("join", userId);
    });

    socket!.onDisconnect((_) {
      print("❌ SOCKET DISCONNECTED");
    });

    socket!.onConnectError((err) {
      print("❌ SOCKET CONNECT ERROR: $err");
    });
  }

  static void setActiveChat(String chatId) {
  socket?.emit("active_chat", chatId);
}

static void clearActiveChat() {
  socket?.emit("clear_active_chat");
}


  static void disconnect() {
    socket?.disconnect();
    socket = null;
  }

  // ================= 1-1 =================
  static void sendMessage(
    Map<String, dynamic> data,
    Function(dynamic) ack,
  ) {
    print("📤 Sending 1-1: $data");
    socket?.emitWithAck("send_message", data, ack: ack);
  }

  static void onReceiveMessage(Function(dynamic) handler) {
    socket?.off("receive_message");
    socket?.on("receive_message", handler);
  }

  // ================= GROUP =================
  static void joinGroup(String groupId) {
    print("👥 Joining group: $groupId");
    socket?.emit("join_group", groupId);
  }

  static void sendGroupMessage(
    Map<String, dynamic> data,
    Function(dynamic) ack,
  ) {
    print("📤 Sending GROUP: $data");
    socket?.emitWithAck("send_group_message", data, ack: ack);
  }

  static void onReceiveGroupMessage(Function(dynamic) handler) {
    socket?.off("receive_group_message");
    socket?.on("receive_group_message", handler);
  }
}
