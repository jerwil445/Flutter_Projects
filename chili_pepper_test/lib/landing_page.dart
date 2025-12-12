import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chili_pepper_test/insert.dart'; // Import HomePage

class LandingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background image
          Image.asset(
            'assets/background_image/background.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          // Full-screen semi-transparent overlay
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withOpacity(0.3),
          ),
          // Content overlay
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Content container
              Container(
                padding: EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    // App Logo or Icon
                    // Container(
                    //   padding: EdgeInsets.all(20),
                    //   decoration: BoxDecoration(
                    //     color: Colors.white.withOpacity(0.2),
                    //     shape: BoxShape.circle,
                    //   ),
                    //   child: Icon(
                    //     Icons.local_fire_department,
                    //     size: 100,
                    //     color: Colors.white,
                    //   ),
                    // ),
                    // SizedBox(height: 30),

                    // App Logo with direct shadow on image layer
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 0,
                        vertical: 10,
                      ),
                      child: PhysicalModel(
                        color: const Color.fromARGB(0, 255, 255, 255),
                        elevation: 8,
                        shadowColor: const Color.fromARGB(
                          255,
                          7,
                          7,
                          7,
                        ).withOpacity(0.2),
                        child: Image.asset(
                          'assets/background_image/logo.png',
                          height: 210,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    // App Subtitle
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        'Identify chili pepper varieties with AI-powered image recognition',
                        style: GoogleFonts.robotoSlab(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),

              // Get Started Button with gradient background
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color.fromARGB(255, 206, 17, 17),
                      const Color.fromARGB(255, 230, 97, 9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      offset: Offset(0, 4),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    // Add transition when navigating to HomePage
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            HomePage(),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                              // Combine fade and slide up transition
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: Offset(
                                    0.0,
                                    0.3,
                                  ), // Start slightly below
                                  end: Offset.zero, // End at normal position
                                ).animate(animation),
                                child: FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              );
                            },
                        transitionDuration: Duration(
                          milliseconds: 600,
                        ), // 0.6 second transition
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Get Started',
                    style: GoogleFonts.robotoSlab(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Features
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    _buildFeatureItem(Icons.camera_alt, 'Snap & Identify'),
                    SizedBox(height: 15),
                    _buildFeatureItem(Icons.science, 'AI-Powered Recognition'),
                    SizedBox(height: 15),
                    _buildFeatureItem(Icons.info, 'Detailed Information'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.white, size: 20),
        SizedBox(width: 10),
        Text(
          text,
          style: GoogleFonts.robotoSlab(fontSize: 16, color: Colors.white),
        ),
      ],
    );
  }
}
