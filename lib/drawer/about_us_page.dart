import 'package:flutter/material.dart';

class AboutUsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          "About Us",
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
            // Hero Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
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
                      Icons.security,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    "Womengo",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Empowering Women's Safety",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            // Our Story Section
            _buildSection(
              title: "Our Story",
              icon: Icons.history_edu,
              content:
                  "Womengo was born from a simple yet powerful vision: to create a world where every woman feels safe and empowered to move freely. Founded in 2024, our journey began when we recognized the urgent need for innovative safety solutions in today's digital age.\n\nWhat started as a small team of passionate developers and safety advocates has grown into a comprehensive platform dedicated to women's security. We believe that technology should be a force for good, and that's exactly what we're building with Womengo.",
            ),

            // Mission & Vision Section
            _buildSection(
              title: "Mission & Vision",
              icon: Icons.visibility,
              content:
                  "Our mission is to provide women with reliable, accessible, and innovative safety tools that give them confidence and peace of mind in their daily lives.\n\nWe envision a future where safety is not a luxury but a fundamental right accessible to every woman, regardless of her location or circumstances. Through continuous innovation and community support, we're working towards making this vision a reality.",
            ),

            // Team Work Section
            _buildSection(
              title: "Team Work",
              icon: Icons.group,
              content:
                  "At Womengo, we believe in the power of collaboration and diverse perspectives. Our team consists of dedicated professionals from various backgrounds:\n\n• Safety experts and law enforcement consultants\n• Experienced software developers and designers\n• Women's rights advocates and community leaders\n• Data security and privacy specialists\n\nTogether, we bring decades of combined experience in technology, safety, and women's empowerment to create the most effective safety platform possible.",
            ),

            // Our Beliefs Section
            _buildSection(
              title: "Our Beliefs",
              icon: Icons.favorite,
              content:
                  "We are guided by core beliefs that shape everything we do:\n\n🔒 **Privacy First**: Your personal information is sacred and we protect it with the highest security standards.\n\n🤝 **Community Support**: We believe in building strong, supportive communities that look out for each other.\n\n💪 **Empowerment**: Every woman deserves to feel confident and in control of her safety.\n\n🌍 **Accessibility**: Safety tools should be available to women everywhere, regardless of their economic status.\n\n🔄 **Continuous Improvement**: We constantly evolve and improve based on user feedback and emerging safety needs.",
            ),

            // Values Section
            _buildSection(
              title: "Our Values",
              icon: Icons.star,
              content:
                  "**Trust**: We build trust through transparency and reliability.\n\n**Innovation**: We continuously innovate to provide cutting-edge safety solutions.\n\n**Empathy**: We understand the real challenges women face and design with empathy.\n\n**Integrity**: We operate with honesty and ethical practices in everything we do.\n\n**Impact**: We measure our success by the positive impact we have on women's lives.",
            ),

            // Contact Section
            Container(
              margin: EdgeInsets.all(24),
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.contact_support,
                    size: 48,
                    color: Colors.white,
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Get in Touch",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Have questions or suggestions? We'd love to hear from you.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildContactItem(
                          Icons.email, "Email", "support@womengo.com"),
                      _buildContactItem(
                          Icons.phone, "Phone", "+1 (555) 123-4567"),
                      _buildContactItem(
                          Icons.location_on, "Location", "Global"),
                    ],
                  ),
                ],
              ),
            ),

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

  Widget _buildSection({
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Text(
            content,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              height: 1.6,
            ),
          ),
        ],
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
