import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Profile",
          style: GoogleFonts.robotoSlab(
            fontSize: 20,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 240, 55, 55),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color.fromARGB(255, 206, 17, 17),
                const Color.fromARGB(255, 230, 97, 9),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFE63946), // Hot Red
                      Color(0xFFF77F00), // Spicy Orange
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Centered profile picture from assets
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey[300],
                          backgroundImage: AssetImage(
                            'assets/profile/unnamed.jpg',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    // Name below the profile picture
                    Center(
                      child: Text(
                        "Jerwil Umpad",
                        style: GoogleFonts.robotoSlab(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 5),
                    // Email
                    Center(
                      child: Text(
                        "jerwil.umpad@example.com",
                        style: GoogleFonts.robotoSlab(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    // Premium badge
                    Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          textAlign: TextAlign.center,
                          "Turning everyday moments into spicy adventures.",
                          style: GoogleFonts.robotoSlab(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15),

              // Stats Section
              Center(
                child: Text(
                  "Statistics",
                  style: GoogleFonts.robotoSlab(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE63946),
                  ),
                ),
              ),
              SizedBox(height: 15),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildStatItem(
                      icon: Icons.topic,
                      title: "Class Topic:",
                      value: "Chili Pepper",
                      color: Color(0xFFE63946),
                    ),

                    Divider(height: 1),
                    _buildStatItem(
                      icon: Icons.favorite,
                      title: "Favorite Chili",
                      value: "Bird's Eye Chili",
                      color: Color.fromARGB(255, 24, 153, 24),
                    ),
                    Divider(height: 1),
                    _buildStatItem(
                      icon: Icons.bar_chart,
                      title: "Highest Accuracy",
                      value: "98.7%",
                      color: Color(0xFFF4D35E),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 25),

              // Chili Pepper Classes Section
              Center(
                child: Text(
                  "Chili Pepper Classes",
                  style: GoogleFonts.robotoSlab(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE63946),
                  ),
                ),
              ),
              SizedBox(height: 15),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildClassItem("Jalapeño"),
                    Divider(height: 1),
                    _buildClassItem("Habanero"),
                    Divider(height: 1),
                    _buildClassItem("Cayenne"),
                    Divider(height: 1),
                    _buildClassItem("Serrano"),
                    Divider(height: 1),
                    _buildClassItem("Ghost Pepper"),
                    Divider(height: 1),
                    _buildClassItem("Carolina Reaper"),
                    Divider(height: 1),
                    _buildClassItem("Thai Chili"),
                    Divider(height: 1),
                    _buildClassItem("Poblano"),
                    Divider(height: 1),
                    _buildClassItem("Anaheim"),
                    Divider(height: 1),
                    _buildClassItem("Bird's Eye Chili"),
                  ],
                ),
              ),
              SizedBox(height: 25),

              // Achievements Section
              // Text(
              //   "Achievements",
              //   style: GoogleFonts.robotoSlab(
              //     fontSize: 20,
              //     fontWeight: FontWeight.bold,
              //     color: Color(0xFFE63946),
              //   ),
              // ),
              SizedBox(height: 15),
              // Container(
              //   decoration: BoxDecoration(
              //     color: Colors.white,
              //     borderRadius: BorderRadius.circular(12),
              //     boxShadow: [
              //       BoxShadow(
              //         color: Colors.grey.withOpacity(0.1),
              //         spreadRadius: 1,
              //         blurRadius: 5,
              //         offset: Offset(0, 2),
              //       ),
              //     ],
              //   ),
              //   child: Column(
              //     children: [
              //       _buildAchievementItem(
              //         icon: Icons.local_fire_department,
              //         title: "Spice Explorer",
              //         description: "Classified 10 different chili types",
              //         unlocked: true,
              //       ),
              //       Divider(height: 1),
              //       _buildAchievementItem(
              //         icon: Icons.camera,
              //         title: "Photo Enthusiast",
              //         description: "Took 25 photos of chili peppers",
              //         unlocked: true,
              //       ),
              //       Divider(height: 1),
              //       _buildAchievementItem(
              //         icon: Icons.science,
              //         title: "Accuracy Master",
              //         description: "Achieved 95%+ accuracy 5 times",
              //         unlocked: false,
              //       ),
              //       Divider(height: 1),
              //       _buildAchievementItem(
              //         icon: Icons.emoji_events,
              //         title: "Chili Expert",
              //         description: "Unlock all achievements",
              //         unlocked: false,
              //       ),
              //     ],
              //   ),
              // // ),
              // SizedBox(height: 25),

              // Settings Section
              // Text(
              //   "Settings",
              //   style: GoogleFonts.robotoSlab(
              //     fontSize: 20,
              //     fontWeight: FontWeight.bold,
              //     color: Color(0xFFE63946),
              //   ),
              // ),
              // SizedBox(height: 15),
              // Container(
              //   decoration: BoxDecoration(
              //     color: Colors.white,
              //     borderRadius: BorderRadius.circular(12),
              //     boxShadow: [
              //       BoxShadow(
              //         color: Colors.grey.withOpacity(0.1),
              //         spreadRadius: 1,
              //         blurRadius: 5,
              //         offset: Offset(0, 2),
              //       ),
              //     ],
              //   ),
              //   child: Column(
              //     children: [
              //       _buildSettingItem(
              //         icon: Icons.notifications,
              //         title: "Notifications",
              //         trailing: Switch(
              //           value: true,
              //           onChanged: (value) {},
              //           activeColor: Color(0xFFE63946),
              //         ),
              //       ),
              //       Divider(height: 1),
              //       _buildSettingItem(
              //         icon: Icons.dark_mode,
              //         title: "Dark Mode",
              //         trailing: Switch(
              //           value: false,
              //           onChanged: (value) {},
              //           activeColor: Color(0xFFE63946),
              //         ),
              //       ),
              //       Divider(height: 1),
              //       _buildSettingItem(
              //         icon: Icons.language,
              //         title: "Language",
              //         trailing: Text(
              //           "English",
              //           style: GoogleFonts.robotoSlab(
              //             fontSize: 16,
              //             color: Colors.grey[600],
              //           ),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              // SizedBox(height: 25),

              // Logout Button
              // Center(
              //   child: ElevatedButton(
              //     onPressed: () {
              //       // Show confirmation dialog
              //       showDialog(
              //         context: context,
              //         builder: (BuildContext context) {
              //           return AlertDialog(
              //             title: Text(
              //               "Logout",
              //               style: GoogleFonts.robotoSlab(
              //                 fontWeight: FontWeight.bold,
              //               ),
              //             ),
              //             content: Text(
              //               "Are you sure you want to logout?",
              //               style: GoogleFonts.robotoSlab(),
              //             ),
              //             actions: [
              //               TextButton(
              //                 onPressed: () {
              //                   Navigator.of(context).pop();
              //                 },
              //                 child: Text(
              //                   "Cancel",
              //                   style: GoogleFonts.robotoSlab(
              //                     color: Colors.grey[600],
              //                   ),
              //                 ),
              //               ),
              //               TextButton(
              //                 onPressed: () {
              //                   Navigator.of(context).pop();
              //                   // Add logout functionality here
              //                   ScaffoldMessenger.of(context).showSnackBar(
              //                     SnackBar(
              //                       content: Text('Logged out successfully'),
              //                     ),
              //                   );
              //                 },
              //                 child: Text(
              //                   "Logout",
              //                   style: GoogleFonts.robotoSlab(
              //                     color: Color(0xFFE63946),
              //                     fontWeight: FontWeight.bold,
              //                   ),
              //                 ),
              //               ),
              //             ],
              //           );
              //         },
              //       );
              //     },
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: Color(0xFFE63946),
              //       foregroundColor: Colors.white,
              //       padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(30),
              //       ),
              //     ),
              //     child: Text(
              //       "Logout",
              //       style: GoogleFonts.robotoSlab(
              //         fontSize: 18,
              //         fontWeight: FontWeight.bold,
              //       ),
              //     ),
              //   ),
              // ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.robotoSlab(
                fontSize: 16,
                color: Colors.grey[800],
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.robotoSlab(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementItem({
    required IconData icon,
    required String title,
    required String description,
    required bool unlocked,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: unlocked
                  ? Color(0xFF2A9D8F).withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: unlocked ? Color(0xFF2A9D8F) : Colors.grey,
              size: 24,
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.robotoSlab(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: unlocked ? Colors.grey[800] : Colors.grey[500],
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  description,
                  style: GoogleFonts.robotoSlab(
                    fontSize: 14,
                    color: unlocked ? Colors.grey[600] : Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),
          Icon(
            unlocked ? Icons.lock_open : Icons.lock,
            color: unlocked ? Color(0xFF2A9D8F) : Colors.grey,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFFE63946).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Color(0xFFE63946), size: 24),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.robotoSlab(
                fontSize: 16,
                color: Colors.grey[800],
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildClassItem(String className) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        className,
        style: GoogleFonts.robotoSlab(fontSize: 16, color: Colors.grey[800]),
      ),
    );
  }
}
