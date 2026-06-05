import 'package:flutter/material.dart';
import 'dart:math';
import 'package:speech_to_text/speech_to_text.dart';

void main() {
  runApp(const EmotionBuddyApp());
}

class EmotionBuddyApp extends StatelessWidget {
  const EmotionBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Emotion Buddy',
      theme: ThemeData(
        primarySwatch: Colors.amber,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const ChatScreen(),
    );
  }
}

class Message {
  final String text;
  final bool isUser;

  Message(this.text, this.isUser);
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}


class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();

  SpeechToText speech = SpeechToText();
  bool isListening = false;

  final List<Message> messages = [
    Message(
      "Hi 👋 I'm Speak Up Buddy. How are you feeling today?",
      false,
    ),
  ];

   String getResponse(String input) {
     input = input.toLowerCase();

   if (
     input.contains("hi") ||
     input.contains("hello") ||
     input.contains("hey")
   ) {
     return "Hi 😊 I'm here with you. Tell me what's on your mind.";
   }

     // SAD
     if (
       input.contains("sad") ||
       input.contains("upset") ||
       input.contains("down") ||
       input.contains("unhappy") ||
       input.contains("bad")
     ) {
       List<String> responses = [
         "I'm really sorry you're feeling sad 💛 I'm here with you.",
         "That sounds really hard. Do you want to talk about it?",
         "You're not alone — I'm listening to you.",
         "I care about how you're feeling. Take your time.",
       ];

       return responses[Random().nextInt(responses.length)];
     }

     // HAPPY / POSITIVE
     else if (
       input.contains("happy") ||
       input.contains("good") ||
       input.contains("great") ||
       input.contains("excited") ||
       input.contains("awesome")
     ) {
       List<String> responses = [
         "That’s amazing 😊 I’m really happy for you!",
         "Yay! That’s wonderful 🎉",
         "I love hearing that you feel good 💛",
         "That’s great news — keep going! 🌟",
       ];

       return responses[Random().nextInt(responses.length)];
     }

     // ANGRY
     else if (
       input.contains("angry") ||
       input.contains("mad") ||
       input.contains("frustrated") ||
       input.contains("annoyed")
     ) {
       List<String> responses = [
         "I hear that you're upset 💛 That sounds frustrating.",
         "It's okay to feel angry. I'm listening to you.",
         "That sounds really tough. Do you want to talk about it?",
         "I'm here with you — you're not alone.",
       ];

       return responses[Random().nextInt(responses.length)];
     }

     // NERVOUS / ANXIOUS / WORRIED / SCARED
     else if (
       input.contains("nervous") ||
       input.contains("anxious") ||
       input.contains("worried") ||
       input.contains("scared")
     ) {
       List<String> responses = [
         "It's okay to feel nervous 💛 I'm here with you.",
         "Take a slow breath — you're safe right now.",
         "I'm listening. Do you want to tell me more?",
         "That sounds worrying — you're not alone.",
       ];

       return responses[Random().nextInt(responses.length)];
     }

     else if (
       input.contains("cookie") ||
       input.contains("ate") ||
       input.contains("school") ||
       input.contains("today") ||
       input.contains("and") ||
       input.contains("then") ||
       input.contains("because")
     ) {
       List<String> responses = [
         "That sounds interesting , tell me more",
         "Okay, I’m listening — go on.",
         "What happened next?",
         "Mh hmph, keep going 👍",
       ];

       return responses[Random().nextInt(responses.length)];
     }

     // FALLBACK (DEFAULT)
     else {
       return "I’m listening 😊 go on, I want to hear more.";
     }
   }

Future<void> startListening() async {
  if (isListening) {
    await speech.stop();
    setState(() => isListening = false);
    return;
  }

  bool available = await speech.initialize(
    onStatus: (status) => print("STATUS: $status"),
    onError: (error) => print("ERROR: $error"),
  );

  print("Speech ready: $available");

  if (available) {
    setState(() => isListening = true);

    speech.listen(
      partialResults: true,
      listenMode: ListenMode.dictation,
      cancelOnError: true,
      onResult: (result) {
        print("HEARD: ${result.recognizedWords}");

        setState(() {
          controller.text = result.recognizedWords;
        });
      },
    );
  }
}

  void sendMessage() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(Message(text, true));
      messages.add(Message(getResponse(text), false));
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    backgroundColor: Colors.white,
      appBar: AppBar(
                       title: Text("Speak Up Buddy - AI Emotion Buddy 🤍"),
                       centerTitle: true,
                       backgroundColor: Colors.amber,
                       foregroundColor: Colors.black,


      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
                     itemCount: messages.length,
                     itemBuilder: (context, index) {
                       return Align(
                         alignment: messages[index].isUser
                             ? Alignment.centerRight
                             : Alignment.centerLeft,
                         child: Container(
                           margin: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                           padding: EdgeInsets.all(12),
                           decoration: BoxDecoration(
                             color: messages[index].isUser
                                 ? Colors.amber[300]
                                 : Colors.grey[200],
                             borderRadius: BorderRadius.circular(16),
                           ),
                           child: Text(
                             messages[index].text,
                             style: TextStyle(fontSize: 16),

                           ),
                         ),
                       );

              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                                const SizedBox(width: 8),

                                IconButton(
                                  icon: Icon(
                                    isListening ? Icons.mic : Icons.mic_none,
                                  ),
                                  onPressed: startListening,
                                ),

                                ElevatedButton(
                                  onPressed: sendMessage,
                                  child: const Text("Send"),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                }