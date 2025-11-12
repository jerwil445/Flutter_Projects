import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dbRef = FirebaseDatabase.instance.ref("detection_results");

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detection Results'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder(
        stream: dbRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
            return const Center(child: Text("No results found"));
          }

          final data = Map<String, dynamic>.from(
            snapshot.data!.snapshot.value as Map,
          );
          final entries = data.entries.toList().reversed.toList();

          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final result = Map<String, dynamic>.from(entries[index].value);
              return Card(
                margin: const EdgeInsets.all(8),
                color: Colors.white,
                elevation: 3,
                child: ListTile(
                  leading: const Icon(
                    Icons.local_fire_department,
                    color: Colors.redAccent,
                  ),
                  title: Text(result["class_name"] ?? "Unknown"),
                  subtitle: Text(
                    "Accuracy: ${result["accuracy"]}%\n${result["timestamp"]}",
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
