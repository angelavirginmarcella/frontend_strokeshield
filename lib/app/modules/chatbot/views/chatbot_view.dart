import 'package:flutter/material.dart';

class ChatbotView extends StatefulWidget {
  const ChatbotView({super.key});

  @override
  State<ChatbotView> createState() => _ChatbotViewState();
}

class _ChatbotViewState extends State<ChatbotView> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> messages = [];
  List<String> chats = ['Obrolan 1'];
  int activeChat = 0;

  // 🎨 Warna tema pastel Stroke Shield
  final Color primaryColor = const Color(0xFFFFB6C1); // pink pastel lembut
  final Color secondaryColor = const Color(0xFFFFE4E8); // pink muda sangat lembut
  final Color bubbleBot = const Color(0xFFFFFFFF); // putih
  final Color textBot = Colors.black87;

  bool isSidebarOpen = false;

  void sendMessage() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      messages.add({'text': _controller.text, 'isUser': true});
      _controller.clear();

      // Simulasi respons bot
      Future.delayed(const Duration(milliseconds: 700), () {
        setState(() {
          messages.add({
            'text':
                'Halo, aku SS 💗\nAku siap bantu kamu seputar kesehatan stroke!',
            'isUser': false
          });
        });
      });
    });
  }

  void newChat() {
    setState(() {
      chats.add('Obrolan ${chats.length + 1}');
      activeChat = chats.length - 1;
      messages = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: secondaryColor, // 🎀 lembut dan cerah
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text(
          'Chatbot SS 💬',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            setState(() => isSidebarOpen = !isSidebarOpen);
          },
        ),
      ),
      body: Stack(
        children: [
          // === AREA CHAT ===
          Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? Center(
                        child: Text(
                          "Hai! Aku SS 👋\nMulai percakapan baru yuk!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          return Align(
                            alignment: msg['isUser']
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: msg['isUser']
                                    ? primaryColor
                                    : bubbleBot,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.2),
                                    blurRadius: 3,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                msg['text'],
                                style: TextStyle(
                                  color: msg['isUser']
                                      ? Colors.white
                                      : textBot,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              // === INPUT PESAN ===
              Container(
                color: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: "Ketik pesan...",
                          filled: true,
                          fillColor: secondaryColor,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: primaryColor,
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // === SIDEBAR ===
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            left: isSidebarOpen ? 0 : -250,
            top: 0,
            bottom: 0,
            child: Container(
              width: 250,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                  )
                ],
              ),
              padding:
                  const EdgeInsets.only(top: 60, left: 12, right: 12, bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "SS Chat 💗",
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: newChat,
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text("Obrolan Baru"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: chats.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: Icon(Icons.chat_bubble_outline,
                              color: index == activeChat
                                  ? primaryColor
                                  : Colors.grey),
                          title: Text(
                            chats[index],
                            style: TextStyle(
                              color: index == activeChat
                                  ? primaryColor
                                  : Colors.black87,
                            ),
                          ),
                          onTap: () {
                            setState(() {
                              activeChat = index;
                              isSidebarOpen = false;
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
