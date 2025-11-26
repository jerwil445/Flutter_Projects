import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_v2/tflite_v2.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import 'dart:math';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final dbRef = FirebaseDatabase.instance.ref("predictions");
  File? _image;
  String _predictionResult = '';
  double _accuracy = 0.0;
  bool _isLoading = false;
  bool _isCameraActive = false;
  List<String> _labels = [];
  CameraController? _controller;
  List<CameraDescription> _cameras = [];

  @override
  void initState() {
    super.initState();
    _loadModel();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        _controller = CameraController(_cameras[0], ResolutionPreset.medium);
        await _controller!.initialize();
        // Add setState to update UI after initialization
        setState(() {});
      }
    } catch (e) {
      print("Error initializing camera: $e");
    }
  }

  Future<void> _loadModel() async {
    try {
      await Tflite.loadModel(
        model: "assets/tflite/model_unquant.tflite",
        labels: "assets/tflite/labels.txt",
      );

      // Load labels separately to display them properly
      String labelsData = await DefaultAssetBundle.of(
        context,
      ).loadString("assets/tflite/labels.txt");
      setState(() {
        _labels = labelsData.split('\n')..removeWhere((label) => label.isEmpty);
      });
    } catch (e) {
      print("Error loading model: $e");
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
          _isLoading = true;
        });

        await _predictImage(_image!);
      }
    } catch (e) {
      print("Error picking image: $e");
      setState(() {
        _isLoading = false;
      });
      // Show error to user
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
    }
  }

  Future<void> _toggleCamera() async {
    if (_isCameraActive) {
      // Closing camera
      // Dispose the controller first
      if (_controller != null) {
        try {
          await _controller!.dispose();
        } catch (e) {
          print("Error stopping camera: $e");
        } finally {
          _controller = null;
        }
      }

      setState(() {
        _isCameraActive = false;
      });
    } else {
      // Opening camera
      if (_cameras.isEmpty) {
        // If cameras haven't been initialized yet, initialize them
        await _initializeCamera();
      }

      if (_cameras.isNotEmpty) {
        try {
          // Dispose any existing controller
          if (_controller != null) {
            await _controller!.dispose();
          }

          // Create new controller
          _controller = CameraController(_cameras[0], ResolutionPreset.medium);
          await _controller!.initialize();

          setState(() {
            _isCameraActive = true;
          });
        } catch (e) {
          print("Error starting camera: $e");

          // Make sure to clean up controller on error
          if (_controller != null) {
            _controller = null;
          }

          setState(() {
            _isCameraActive = false;
          });

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error starting camera: $e')));
        }
      }
    }
  }

  Future<void> _captureImage() async {
    // Check if controller is still valid before using it
    if (_controller != null && _controller!.value.isInitialized) {
      try {
        // Take the picture first
        final XFile file = await _controller!.takePicture();

        // Set state immediately to indicate we're processing
        setState(() {
          _image = File(file.path);
          _isCameraActive = false;
          _isLoading = true;
        });

        // Now dispose the controller after taking the picture
        await _controller!.dispose();
        _controller = null;

        // Process the image
        await _predictImage(_image!);
      } catch (e) {
        print("Error capturing image: $e");

        // Make sure to dispose controller even if there's an error
        if (_controller != null) {
          await _controller!.dispose();
          _controller = null;
        }

        setState(() {
          _isLoading = false;
          _isCameraActive = false;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error capturing image: $e')));
      }
    } else {
      // Controller is not valid, show error
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Camera not initialized')));

      setState(() {
        _isCameraActive = false;
      });
    }
  }

  Future<void> _predictImage(File image) async {
    try {
      var recognitions = await Tflite.runModelOnImage(
        path: image.path,
        numResults: 10, // Number of results to return
        threshold: 0.1, // Minimum confidence threshold
        imageMean: 127.5,
        imageStd: 127.5,
      );

      if (recognitions != null && recognitions.isNotEmpty) {
        // Get the highest confidence prediction
        var highest = recognitions[0];
        String className = highest['label'];
        double confidence = highest['confidence'];

        setState(() {
          _predictionResult = className;
          _accuracy = confidence;
          _isLoading = false;
        });

        // Save to Firebase
        await _saveToFirebase(className, confidence);
      } else {
        setState(() {
          _predictionResult = 'No prediction';
          _accuracy = 0.0;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error predicting image: $e");
      setState(() {
        _predictionResult = 'Error occurred';
        _accuracy = 0.0;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveToFirebase(String className, double accuracy) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final id = Random().nextInt(100000);

      await dbRef.push().set({
        "id": id,
        "className": className,
        "accuracy": accuracy.toStringAsFixed(4),
        "timestamp": timestamp,
      });

      print("Data saved to Firebase successfully");
    } catch (e) {
      print("Error saving to Firebase: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chili Pepper Classifier")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              'Select an image of a chili pepper to classify',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            // Camera preview or image display
            Container(
              height: 250,
              width: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 10),
                            Text(
                              'Analyzing image...',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : _isCameraActive &&
                          _controller != null &&
                          _controller!.value.isInitialized
                    ? CameraPreview(_controller!)
                    : _image != null
                    ? Image.file(_image!, fit: BoxFit.cover)
                    : Icon(Icons.image, size: 50, color: Colors.grey),
              ),
            ),

            SizedBox(height: 10),
            if (_predictionResult.isNotEmpty)
              SizedBox(
                height: 120, // adjust this value
                width: 350, // adjust this value
                child: Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center, // optional
                      children: [
                        Text(
                          'Prediction Result',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          _predictionResult,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Accuracy: ${(_accuracy * 100).toStringAsFixed(2)}%',
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Saved to Firebase',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _toggleCamera,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    textStyle: TextStyle(fontSize: 16),
                  ),
                  child: Text(_isCameraActive ? "Close Camera" : "Open Camera"),
                ),
                SizedBox(width: 20),
                if (_isCameraActive)
                  ElevatedButton(
                    onPressed: _captureImage,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      textStyle: TextStyle(fontSize: 16),
                    ),
                    child: Text("Capture"),
                  )
                else
                  ElevatedButton(
                    onPressed: _pickImage,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      textStyle: TextStyle(fontSize: 16),
                    ),
                    child: Text("Pick Image"),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    Tflite.close();
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }
}
