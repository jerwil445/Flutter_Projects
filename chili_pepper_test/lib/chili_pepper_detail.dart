import 'package:flutter/material.dart';
import 'chili_pepper_data.dart';
import 'package:google_fonts/google_fonts.dart';

class ChiliPepperDetailPage extends StatelessWidget {
  final ChiliPepper pepper;

  const ChiliPepperDetailPage({Key? key, required this.pepper})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          pepper.name,
          style: GoogleFonts.robotoSlab(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color.fromARGB(255, 206, 17, 17),
                const Color.fromARGB(255, 230, 97, 9),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pepper Image
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  pepper.imagePath,
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Return a placeholder widget if image fails to load
                    return Container(
                      width: double.infinity,
                      height: 250,
                      color: Colors.grey[300],
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error, size: 50, color: Colors.red),
                          SizedBox(height: 10),
                          Text('Failed to load image'),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 20),

            // Pepper Name
            Text(
              pepper.name,
              style: GoogleFonts.robotoSlab(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),

            // Description Title
            Text(
              'Description',
              style: GoogleFonts.robotoSlab(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),

            // Description Text
            Text(
              pepper.description,
              style: GoogleFonts.robotoSlab(fontSize: 16, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
