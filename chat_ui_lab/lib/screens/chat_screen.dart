import 'package:flutter/material.dart';
import '../models/chat_messages.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';


class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessages> messages = [];
  final ScrollController scrollController = ScrollController();

  void addMessage(String text, bool isUser) {
    setState(() {
      messages.add(ChatMessages(
        text: text,
        isUserMessage: isUser,
        timestamp: DateTime.now(),
      ));
    });
    scrollToBottom();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void>handleSend(String text) async {
    addMessage(text, true);


    try {
      final response = await Gemini.instance.text(text);

      // 2. Access the .output property to get the actual String content
      final botResponse = response?.output;

      if (botResponse != null && botResponse.isNotEmpty) {
        addMessage(botResponse, false);
      } else {
        addMessage("No response", false);
      }
    } catch (e) {
      // 3. Cleaned up string interpolation
      addMessage('Error: ${e.toString()}', false);
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chat UI ✅')),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(child: Text('Send message to start!'))
                : ListView.builder(
              controller: scrollController,
              reverse: true,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return MessageBubble(
                  message: messages[messages.length - 1 - index],
                );
              },
            ),
          ),
          InputBar(onSendMessage: (text) => handleSend(text)),
        ],
      ),
    );
  }
}