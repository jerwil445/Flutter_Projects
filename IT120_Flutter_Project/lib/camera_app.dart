import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:tflite_v2/tflite_v2.dart';
import 'package:firebase_database/firebase_database.dart';
import 'results_page.dart';

class CameraApp extends StatefulWidget {
  const CameraApp({super.key});

  @override
  State<CameraApp> createState() => _CameraAppState();
}

class _CameraAppState extends State<CameraApp> {
  CameraController? _cameraController;
  bool _isDetecting = false;
  String _resultText =
      "Choose to capture from your camera or gallery to test chili pepper detection.";

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _loadModel();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final camera = cameras.first;
    _cameraController = CameraController(camera, ResolutionPreset.medium);
    await _cameraController?.initialize();
    setState(() {});
  }

  Future<void> _loadModel() async {
    await Tflite.loadModel(
      model: "assets/model/chili_model.tflite",
      labels: "assets/model/labels.txt",
    );
  }

  Future<void> _runModelOnImage(File image) async {
    if (_isDetecting) return;
    setState(() => _isDetecting = true);

    var recognitions = await Tflite.runModelOnImage(
      path: image.path,
      imageMean: 0.0,
      imageStd: 255.0,
      numResults: 1,
      threshold: 0.5,
    );

    if (recognitions != null && recognitions.isNotEmpty) {
      String label = recognitions[0]['label'];
      double confidence = recognitions[0]['confidence'] * 100;

      // ✅ Store in Firebase
      final dbRef = FirebaseDatabase.instance.ref("detection_results");
      await dbRef.push().set({
        "class_name": label,
        "accuracy": confidence.toStringAsFixed(2),
        "timestamp": DateTime.now().toIso8601String(),
      });

      setState(() {
        _resultText =
            "🌶 Detected: $label\nAccuracy: ${confidence.toStringAsFixed(2)}%";
      });
    } else {
      setState(() {
        _resultText = "No chili detected.";
      });
    }

    setState(() => _isDetecting = false);
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    Tflite.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFD3291D), Color(0xFF11A81D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Chili Peppers',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Courier',
            fontSize: 24,
          ),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu, color: Colors.white),
            onSelected: (value) {
              if (value == 'results') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ResultsPage()),
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'results', child: Text('View Results')),
            ],
          ),
        ],
      ),
      body: _cameraController == null || !_cameraController!.value.isInitialized
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(flex: 3, child: CameraPreview(_cameraController!)),
                Expanded(
                  flex: 2,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF11A81D), Color(0xFFD3291D)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _resultText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _isDetecting
                              ? null
                              : () async {
                                  final image = await _cameraController!
                                      .takePicture();
                                  await _runModelOnImage(File(image.path));
                                },
                          icon: const Icon(Icons.camera_alt),
                          label: const Text("Capture"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
