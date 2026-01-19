import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key}); // Added super.key

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();

  void addMessage(String text, bool isUser) {
    if (!mounted) return; // Guard to prevent calls after dispose
    setState(() {
      messages.add(ChatMessage(
        text: text,
        isUserMessage: isUser,
        timestamp: DateTime.now(),
      ));
    });
    scrollToBottom();
  }

  void scrollToBottom() {
    if (scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollController.animateTo(
          // Since reverse: true is used, we scroll to 0
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> handleSend(String text) async {
    addMessage(text, true);

    try {
      final response = await Gemini.instance.text(text);

      // FIX: Access response.output to get the String
      final botResponse = response?.output;

      if(botResponse != null && botResponse.isNotEmpty) {
        addMessage(botResponse, false);
      } else {
        addMessage('No response from Gemini.', false);
      }

    } catch (e) {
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
      appBar: AppBar(title: const Text('Chat UI ✅')),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(child: Text('Send message to start!'))
                : ListView.builder(
              controller: scrollController,
              reverse: true, // Newest messages at the bottom
              itemCount: messages.length,
              itemBuilder: (context, index) {
                // Because reverse: true, we index from the end
                return MessageBubble(
                  message: messages[messages.length - 1 - index],
                );
              },
            ),
          ),
          InputBar(onSendMessage: handleSend),
        ],
      ),
    );
  }
}