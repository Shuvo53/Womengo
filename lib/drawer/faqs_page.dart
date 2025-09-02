import 'package:flutter/material.dart';

class FAQsPage extends StatelessWidget {
  final List<FAQItem> faqItems = [
    FAQItem(
      question: "What is Womengo?",
      answer:
          "Womengo is a safety-focused mobile application designed to help women feel safer while traveling. It provides real-time location sharing, emergency contacts, and safety features to ensure your well-being.",
    ),
    FAQItem(
      question: "How do I add emergency contacts?",
      answer:
          "Go to the Safety Network section in the app. Tap the '+' button to add new emergency contacts. You can add phone numbers and email addresses of trusted friends and family members.",
    ),
    FAQItem(
      question: "How does the location sharing work?",
      answer:
          "Womengo uses GPS to track your location in real-time. You can share your location with your emergency contacts, and they can see your current position on a map. Location sharing can be turned on/off as needed.",
    ),
    FAQItem(
      question: "Is my personal information secure?",
      answer:
          "Yes, we take your privacy seriously. All personal data is encrypted and stored securely. We never share your information with third parties without your explicit consent.",
    ),
    FAQItem(
      question: "How do I make an emergency call?",
      answer:
          "In case of emergency, tap the emergency button on the home screen. This will immediately call your emergency contacts and share your current location with them.",
    ),
    FAQItem(
      question: "Can I use Womengo offline?",
      answer:
          "Some features require an internet connection, but basic safety features like emergency contacts and offline maps are available without internet access.",
    ),
    FAQItem(
      question: "How do I report a safety concern?",
      answer:
          "Use the 'Report Issue' feature in the app settings. You can report safety concerns, suspicious activities, or any issues you encounter while using the app.",
    ),
    FAQItem(
      question: "What should I do if I feel unsafe?",
      answer:
          "1. Tap the emergency button immediately\n2. Call local emergency services (911)\n3. Share your location with trusted contacts\n4. Move to a well-lit, public area if possible",
    ),
    FAQItem(
      question: "How do I customize my safety settings?",
      answer:
          "Go to Settings > Safety Preferences. You can customize notification settings, location sharing preferences, and emergency contact settings according to your needs.",
    ),
    FAQItem(
      question: "Is Womengo available in my country?",
      answer:
          "Womengo is available in most countries. Check your app store to see if it's available in your region. We're continuously expanding our service areas.",
    ),
    FAQItem(
      question: "How do I update my profile information?",
      answer:
          "Go to your Profile section in the app settings. You can update your personal information, emergency contacts, and safety preferences at any time.",
    ),
    FAQItem(
      question: "What should I do if the app isn't working properly?",
      answer:
          "First, try restarting the app. If the issue persists, check your internet connection and ensure you have the latest version. You can also contact our support team for assistance.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          "Frequently Asked Questions",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header section
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.help_outline,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "Need Help?",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Find answers to common questions about Womengo",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    width: 60,
                    height: 3,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),

            // FAQ List
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: faqItems
                    .map((faqItem) => FAQCard(faqItem: faqItem))
                    .toList(),
              ),
            ),

            SizedBox(height: 24),

            // Contact Support Section
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.support_agent,
                    size: 48,
                    color: Colors.white,
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Still Need Help?",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Can't find what you're looking for? Our support team is here to help you 24/7.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildContactItem(
                          Icons.email, "Email", "support@womengo.com"),
                      _buildContactItem(
                          Icons.phone, "Phone", "+1 (555) 123-4567"),
                      _buildContactItem(
                          Icons.chat, "Live Chat", "Available 24/7"),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Footer
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    "© 2024 Womengo. All rights reserved.",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Making the world safer, one woman at a time.",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  FAQItem({required this.question, required this.answer});
}

class FAQCard extends StatefulWidget {
  final FAQItem faqItem;

  FAQCard({required this.faqItem});

  @override
  _FAQCardState createState() => _FAQCardState();
}

class _FAQCardState extends State<FAQCard> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        initiallyExpanded: false,
        onExpansionChanged: (expanded) {
          setState(() {
            isExpanded = expanded;
          });
        },
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.help_outline,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          widget.faqItem.question,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        trailing: Icon(
          isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
          color: Colors.white70,
        ),
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              widget.faqItem.answer,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
