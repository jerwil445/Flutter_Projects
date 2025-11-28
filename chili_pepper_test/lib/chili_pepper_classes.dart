import 'package:flutter/material.dart';
import 'chili_pepper_data.dart';
import 'chili_pepper_detail.dart';

class ChiliPepperClassesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final chiliPeppers = getChiliPeppers();

    return Scaffold(
      appBar: AppBar(
        title: Text('Chili Pepper Classes'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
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
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
