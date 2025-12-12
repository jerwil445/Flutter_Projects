import 'package:flutter/material.dart';
import 'chili_pepper_data.dart';
import 'chili_pepper_detail.dart';
import 'package:google_fonts/google_fonts.dart';

class ChiliPepperClassesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final chiliPeppers = getChiliPeppers();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Chili Pepper Classes',
          style: GoogleFonts.robotoSlab(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,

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
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: chiliPeppers.length,
        itemBuilder: (context, index) {
          final pepper = chiliPeppers[index];
          return Card(
            margin: EdgeInsets.only(bottom: 12),
            elevation: 3,
            child: ListTile(
              contentPadding: EdgeInsets.all(12),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  pepper.imagePath,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Return a placeholder widget if image fails to load
                    return Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[300],
                      child: Icon(Icons.error, color: Colors.red),
                    );
                  },
                ),
              ),
              title: Text(
                pepper.name,
                style: GoogleFonts.robotoSlab(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChiliPepperDetailPage(pepper: pepper),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
