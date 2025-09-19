import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoCallPage extends StatefulWidget {
  const VideoCallPage({super.key});

  @override
  State<VideoCallPage> createState() => _VideoCallMVPState();
}

class _VideoCallMVPState extends State<VideoCallPage> {
  bool isCalling = false;
  bool isThinking = false;
  String characterBubbleText = "Hi! I'm Westeria!";
  final TextEditingController textController = TextEditingController();

  late VideoPlayerController wavingController;
  late VideoPlayerController thinkingController;

  String currentImage = "assets/westeria_basic.png";

  @override
  void initState() {
    super.initState();
    wavingController = VideoPlayerController.asset("assets/westeria_hello.mp4")
      ..initialize().then((_) => setState(() {}))
      ..setLooping(false);

    thinkingController =
        VideoPlayerController.asset("assets/westeria_thinking.mp4")
          ..initialize().then((_) => setState(() {}))
          ..setLooping(true);
  }

  @override
  void dispose() {
    wavingController.dispose();
    thinkingController.dispose();
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple[400],
        title: const Text("Video Call"),
      ),
      body: SafeArea(
        child: Center(child: isCalling ? callScreen() : preCallScreen()),
      ),
    );
  }

  /// ----- Pre-Call Screen -----
  Widget preCallScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/westeria_basic.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: startCall,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple[400],
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          icon: const Icon(Icons.call, size: 28),
          label: const Text(
            "Call Westeria",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  /// ----- Start Call -----
  void startCall() async {
    setState(() {
      isCalling = true;
      characterBubbleText = "Hi! I'm Westeria!";
    });

    wavingController.play();
    await Future.delayed(wavingController.value.duration);
    setState(() {
      wavingController.seekTo(Duration.zero);
    });
  }

  /// ----- Call Screen -----
  Widget callScreen() {
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            child: isThinking
                ? VideoPlayer(thinkingController)
                : Image.asset(currentImage, fit: BoxFit.cover),
          ),
        ),

        // Text Bubble
        Positioned(
          top: 50,
          right: 20,
          child: bubbleWidget(characterBubbleText),
        ),

        // User input field
        Positioned(
          bottom: 30,
          left: 20,
          right: 20,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: textController,
                  decoration: InputDecoration(
                    hintText: "Type something...",
                    filled: true,
                    fillColor: Colors.purple[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: handleUserInput,
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(14),
                  backgroundColor: Colors.purple[400],
                ),
                child: const Icon(Icons.send, size: 24),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// ----- Bubble Widget -----
  Widget bubbleWidget(String text) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(maxWidth: 200),
          decoration: BoxDecoration(
            color: Colors.purple[100],
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(2, 2),
              ),
            ],
          ),
          child: Text(text, style: const TextStyle(fontSize: 16)),
        ),
        Positioned(
          bottom: -6,
          left: 20,
          child: Transform.rotate(
            angle: 45 * 3.14 / 180,
            child: Container(width: 12, height: 12, color: Colors.purple[100]),
          ),
        ),
      ],
    );
  }

  /// ----- Handle User Input -----
  void handleUserInput() async {
    String input = textController.text.trim();
    if (input.isEmpty) {
      return;
    }
    textController.clear();

    setState(() {
      isThinking = true;
      characterBubbleText = "...";
      thinkingController.play();
    });

    await Future.delayed(const Duration(seconds: 2));

    thinkingController.pause();
    thinkingController.seekTo(Duration.zero);

    setState(() {
      isThinking = false;
      characterBubbleText = getPredefinedResponse(input);

      // Change expression image
      String expr = getResponseExpression(input);
      switch (expr) {
        case "idea":
          currentImage = "assets/westeria_idea.png";
          break;
        case "solution":
          currentImage = "assets/westeria_solution.png";
          break;
        case "happy":
          currentImage = "assets/westeria_basic.png";
          break;
        default:
          currentImage = "assets/westeria_basic.png";
      }
    });
  }

  /// ----- Predefined Responses -----
  String getPredefinedResponse(String input) {
    input = input.toLowerCase();

    // Greetings
    if (input.contains("hello") || input.contains("hi")) {
      return "Hello! Nice to see you!";
    }
    if (input.contains("how are you")) {
      return "I'm doing great! How about you?";
    }
    if (input.contains("bye") || input.contains("goodbye")) {
      return "Bye! Talk to you later!";
    }

    // Food / Health
    if (input.contains("food")) {
      return "I love talking about food! What's your favorite dish?";
    }
    if (input.contains("eat") || input.contains("meal")) {
      return "Healthy meals keep us happy!";
    }
    if (input.contains("fitness") || input.contains("exercise")) {
      return "Exercise is important! Do you work out often?";
    }

    // Love / Emotions
    if (input.contains("love") || input.contains("relationship")) {
      return "Love is beautiful!";
    }
    if (input.contains("friend")) {
      return "Friends make life fun!";
    }

    // Clothes / Colors / Beauty
    if (input.contains("dress") || input.contains("clothes")) {
      return "Fashion is so exciting!";
    }
    if (input.contains("color")) {
      return "Colors brighten up everything!";
    }
    if (input.contains("makeup") || input.contains("beauty")) {
      return "Beauty comes from confidence and care!";
    }

    // Fun / Hobbies
    if (input.contains("game") || input.contains("fun")) {
      return "Playing games is so fun!";
    }
    if (input.contains("movie") || input.contains("series")) {
      return "I love watching movies and series!";
    }

    // Random / generic
    if (input.contains("music")) {
      return "Music makes everything better!";
    }
    if (input.contains("school") || input.contains("college")) {
      return "Learning is important!";
    }
    if (input.contains("weather")) {
      return "Weather is nice today!";
    }
    if (input.contains("art")) {
      return "Art is a wonderful way to express yourself!";
    }
    if (input.contains("travel") || input.contains("place")) {
      return "Traveling opens the mind!";
    }

    // Unknown
    return "I do not have info right now.";
  }

  /// ----- Determine Expression -----
  String getResponseExpression(String input) {
    input = input.toLowerCase();
    if (input.contains("idea") || input.contains("think")) {
      return "idea";
    }
    if (input.contains("solution") || input.contains("fix")) {
      return "solution";
    }
    if (input.contains("good") ||
        input.contains("happy") ||
        input.contains("love") ||
        input.contains("fun") ||
        input.contains("excited") ||
        input.contains("nice")) {
      return "happy";
    }
    return "basic";
  }
}
