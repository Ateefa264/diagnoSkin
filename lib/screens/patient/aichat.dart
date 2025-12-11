import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, dynamic>> messages = [];
  final TextEditingController _controller = TextEditingController();

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      messages.add({
        "from": "user",
        "text": _controller.text.trim(),
        "time": _getTimeNow(),
      });
    });

    String userMsg = _controller.text.trim();
    _controller.clear();

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        messages.add({
          "from": "ai",
          "text": _aiResponse(userMsg),
          "time": _getTimeNow(),
        });
      });
    });
  }

  String _getTimeNow() {
    final now = DateTime.now();
    return "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
  }

  String _aiResponse(String userMsg) {
    final msg = userMsg.toLowerCase();

    // Greeting
    if (msg.contains("hello") || msg.contains("hi") || msg.contains("hey")) {
      return "Hello! 👋 I'm your AI Skin Health Assistant. I can help with skin concerns, symptoms, and general wellness tips. What brings you here today?";
    }

    // Acne-related
    if (msg.contains("acne") ||
        msg.contains("pimple") ||
        msg.contains("breakout")) {
      return "Acne can be caused by excess oil, bacteria, hormones, or clogged pores. I recommend:\n• Wash face 2-3 times daily with gentle cleanser\n• Use non-comedogenic products\n• Apply benzoyl peroxide or salicylic acid treatments\n• Avoid touching your face\n\nIf severe, consult a dermatologist.";
    }

    // Dry skin
    if (msg.contains("dry skin") ||
        msg.contains("dryness") ||
        msg.contains("flaky")) {
      return "Dry skin needs extra care:\n• Use gentle, fragrance-free cleansers\n• Apply moisturizer within 3 minutes of washing\n• Drink plenty of water (2-3 liters daily)\n• Avoid hot showers\n• Use a humidifier in dry environments\n\nConsider ingredients like hyaluronic acid or glycerin.";
    }

    // Sensitivity/Eczema
    if (msg.contains("sensitive") ||
        msg.contains("eczema") ||
        msg.contains("itchy")) {
      return "Sensitive skin or eczema needs careful attention:\n• Use hypoallergenic, fragrance-free products\n• Avoid harsh soaps\n• Keep skin well-moisturized\n• Use warm (not hot) water\n• Identify and avoid triggers\n• Wear soft fabrics\n\nSee a dermatologist if symptoms persist.";
    }

    // Wrinkles/Aging
    if (msg.contains("wrinkle") ||
        msg.contains("aging") ||
        msg.contains("anti-aging")) {
      return "Anti-aging skincare tips:\n• Use sunscreen daily (SPF 30+)\n• Moisturize regularly\n• Try retinoids to boost collagen\n• Use vitamin C serum for brightness\n• Stay hydrated and sleep well\n• Avoid smoking and excessive sun\n\nConsultation with a dermatologist can help with advanced treatments.";
    }

    // Sun protection
    if (msg.contains("sun") || msg.contains("sunburn") || msg.contains("spf")) {
      return "Sun protection is essential:\n• Apply broad-spectrum SPF 30+ daily\n• Reapply every 2 hours or after swimming\n• Wear protective clothing, hats, and sunglasses\n• Avoid peak sun hours (10 AM - 4 PM)\n• Use sunscreen even on cloudy days\n\nSunscreen prevents skin cancer and premature aging!";
    }

    // Rashes
    if (msg.contains("rash") || msg.contains("hives")) {
      return "Rashes can have various causes:\n• Contact dermatitis (from irritants)\n• Allergic reactions\n• Fungal or bacterial infections\n\nSteps to take:\n• Stop using suspected irritants\n• Keep the area clean and dry\n• Apply over-the-counter hydrocortisone cream\n• Take an antihistamine if itchy\n\nSee a dermatologist if it worsens or lasts >2 weeks.";
    }

    // Moles/Spots
    if (msg.contains("mole") ||
        msg.contains("spot") ||
        msg.contains("freckle")) {
      return "For moles and spots:\n• Monitor them for changes (ABCDE rule)\n  A - Asymmetry\n  B - Border irregularity\n  C - Color variation\n  D - Diameter >6mm\n  E - Evolution (changing)\n\nIf you notice changes, consult a dermatologist promptly. Regular check-ups are recommended.";
    }

    // Hair problems
    if (msg.contains("hair loss") ||
        msg.contains("hair fall") ||
        msg.contains("bald")) {
      return "Hair loss can be caused by stress, genetics, nutritional deficiencies, or medical conditions.\n\nHelp your hair:\n• Reduce stress through exercise and meditation\n• Eat protein, iron, and vitamin B-rich foods\n• Use gentle hair products\n• Avoid excessive heat styling\n• Consider biotin or collagen supplements\n\nConsult a dermatologist if hair loss is significant.";
    }

    // Nail problems
    if (msg.contains("nail") || msg.contains("fungal")) {
      return "Nail health tips:\n• Keep nails dry and clean\n• Trim nails straight across\n• Avoid harsh chemicals\n• Wear breathable shoes\n• Don't share nail tools\n\nFor fungal infections:\n• Use antifungal creams or lacquers\n• Keep nails trimmed short\n• Avoid public pools and showers without protection\n\nSee a dermatologist for persistent issues.";
    }

    // Dark circles/Puffy eyes
    if (msg.contains("dark circle") ||
        msg.contains("puffy eye") ||
        msg.contains("eye bag")) {
      return "To reduce dark circles and puffiness:\n• Get 7-9 hours of quality sleep\n• Reduce salt intake\n• Apply cold compresses in the morning\n• Use eye creams with caffeine or vitamin K\n• Stay hydrated\n• Elevate your head while sleeping\n• Reduce screen time before bed\n\nConsultation with a dermatologist can help with advanced treatments.";
    }

    // General skincare routine
    if (msg.contains("skincare") || msg.contains("routine")) {
      return "Basic skincare routine (morning & night):\n1. Cleanser - Remove dirt and oil\n2. Toner/Essence - Balance pH\n3. Serum - Target specific concerns\n4. Moisturizer - Hydrate skin\n5. Sunscreen - (mornings only)\n\nTips:\n• Choose products for your skin type\n• Be consistent\n• Introduce new products one at a time\n• Patch test first if you have sensitive skin";
    }

    // General wellness
    if (msg.contains("health") ||
        msg.contains("diet") ||
        msg.contains("exercise")) {
      return "Healthy skin comes from within:\n• Eat a balanced diet rich in fruits, vegetables, and omega-3s\n• Stay hydrated - drink 8+ glasses of water daily\n• Exercise regularly (improves circulation)\n• Get 7-9 hours of sleep\n• Manage stress through meditation or yoga\n• Limit alcohol and caffeine\n• Avoid smoking\n\nA healthy lifestyle reflects on your skin!";
    }

    // Thank you/Appreciation
    if (msg.contains("thank") ||
        msg.contains("thanks") ||
        msg.contains("appreciate")) {
      return "You're welcome! 😊 Feel free to ask more questions about skin health anytime. Take care!";
    }

    // Default response
    return "I understand. Could you provide more details? I can help with:\n• Acne, dryness, sensitivity\n• Anti-aging and wrinkles\n• Sun protection\n• Hair and nail health\n• Dark circles and puffiness\n• General skincare routines\n\nWhat specific concern would you like help with?";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.purple[100],
              child: const Text("AI", style: TextStyle(color: Colors.black)),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "AI Assistant",
                  style: TextStyle(color: Colors.black, fontSize: 16),
                ),
                Text(
                  "AI • Online",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        actions: const [
          Icon(Icons.more_vert, color: Colors.black54),
          SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg["from"] == "user";
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blueGrey[800] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.7,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg["text"],
                          style: TextStyle(
                            color: isUser ? Colors.white : Colors.black,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          msg["time"],
                          style: TextStyle(
                            color: isUser ? Colors.grey[300] : Colors.grey[600],
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Input field
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.purple),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
