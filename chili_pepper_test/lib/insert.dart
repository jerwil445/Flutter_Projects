import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_v2/tflite_v2.dart';
import 'package:camera/camera.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'dart:io';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';

// Define a class to hold prediction data
class PredictionData {
  final String label;
  final double confidence;

  PredictionData({required this.label, required this.confidence});
}

// Function to get description for a chili pepper class
String _getChiliPepperDescription(String className) {
  final chiliPeppers = [
    {
      'name': 'Jalapeño',
      'description':
          'Medium-sized chili pepper (2,500-8,000 SHU). Commonly eaten raw, pickled, or smoked. Popular in Mexican cuisine.',
    },
    {
      'name': 'Habanero',
      'description':
          'Very hot heart-shaped pepper (100,000-350,000 SHU). Comes in various colors. Popular in Caribbean and Central American dishes.',
    },
    {
      'name': 'Cayenne',
      'description':
          'Hot chili pepper (30,000-50,000 SHU). Often dried and ground into spice. Used to season spicy dishes.',
    },
    {
      'name': 'Serrano',
      'description':
          'Hot pepper hotter than jalapeño (10,000-23,000 SHU). Commonly consumed raw in Mexican salsas.',
    },
    {
      'name': 'Ghost Pepper',
      'description':
          'Extremely hot pepper (1,001,304 SHU). Holds former world record. Has a sweet-fruity taste that masks its heat.',
    },
    {
      'name': 'Carolina Reaper',
      'description':
          'World\'s hottest chili pepper (over 2 million SHU). Bumpy texture with sweet-fruity taste. Cross between Pakistani Naga and Red Habanero.',
    },
    {
      'name': 'Thai Chili',
      'description':
          'Small but very hot pepper (50,000-100,000 SHU). Essential in Southeast Asian cuisine. Used fresh in salsas and sauces.',
    },
    {
      'name': 'Poblano',
      'description':
          'Mild heart-shaped pepper (1,000-2,000 SHU). Often stuffed with cheese or meat. Becomes mulato pepper when dried.',
    },
    {
      'name': 'Anaheim',
      'description':
          'Mild chili pepper (500-2,500 SHU). Often used for stuffing. Popular in chile relleno and chili con carne.',
    },
    {
      'name':
          'Bird’s Eye Chili', // Changed from Bird\'s Eye Chili to match the labels.txt file exactly
      'description':
          'Small but fiery hot pepper (50,000-100,000 SHU). Resembles a bird\'s eye. Widely used in Thai and Vietnamese cuisine.',
    },
  ];

  // Find matching description
  for (var pepper in chiliPeppers) {
    if (pepper['name'] == className) {
      return pepper['description']!;
    }
  }

  // Handle case variations and partial matches
  for (var pepper in chiliPeppers) {
    if (pepper['name']!.toLowerCase() == className.toLowerCase()) {
      return pepper['description']!;
    }
    // Handle truncated names from labels.txt (e.g., "Ghost Pepper (Bhut..." -> "Ghost Pepper")
    if (className.contains(pepper['name']!) ||
        pepper['name']!.contains(className)) {
      return pepper['description']!;
    }
  }

  return 'Description not available.';
}

// Custom StyleHook to apply Google Fonts
class CustomStyleHook extends StyleHook {
  @override
  TextStyle textStyle(Color color, String? fontFamily) {
    return GoogleFonts.robotoSlab(
      textStyle: TextStyle(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  @override
  double get activeIconSize => 25.0;

  @override
  double get iconSize => 20.0;

  @override
  double get activeIconMargin => 5.0;
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final dbRef = FirebaseDatabase.instance.ref("predictions");
  File? _image;
  String _predictionResult = '';
  double _accuracy = 0.0;
  DateTime _predictionTime =
      DateTime.now(); // Add this line to store the prediction time
  bool _isLoading = false;
  bool _isCameraActive = false;
  bool _hasShownWelcomePopup =
      false; // Flag to track if welcome popup has been shown
  List<String> _labels = [];
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  List<PredictionData> _allPredictions = []; // Store all predictions

  @override
  void initState() {
    super.initState();
    _loadModel();
    _initializeCamera();
    // Show welcome popup when the page first loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShownWelcomePopup) {
        _showWelcomePopup();
      }
    });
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
        numResults: 20, // Increase number of results to capture all classes
        threshold:
            0.0001, // Very low threshold to capture even tiny confidence values
        imageMean: 127.5,
        imageStd: 127.5,
      );

      if (recognitions != null && recognitions.isNotEmpty) {
        // Get the highest confidence prediction
        var highest = recognitions[0];
        String className = highest['label'];
        double confidence = highest['confidence'];

        // Store all predictions
        List<PredictionData> allPreds = [];
        for (var recognition in recognitions) {
          // Only add predictions with valid labels and confidence values
          if (recognition['label'] != null &&
              recognition['confidence'] != null) {
            allPreds.add(
              PredictionData(
                label: recognition['label'],
                confidence: recognition['confidence'] is double
                    ? recognition['confidence']
                    : double.tryParse(recognition['confidence'].toString()) ??
                          0.0,
              ),
            );
          }
        }

        setState(() {
          _predictionResult = className;
          _accuracy = confidence;
          _allPredictions = allPreds;
          _isLoading = false;
          _predictionTime = DateTime.now(); // Store the timestamp
        });

        // Save to Firebase
        await _saveToFirebase(className, confidence);
      } else {
        setState(() {
          _predictionResult = 'No prediction';
          _accuracy = 0.0;
          _allPredictions = [];
          _isLoading = false;
          _predictionTime = DateTime.now(); // Store the timestamp
        });
      }
    } catch (e) {
      print("Error predicting image: $e");
      setState(() {
        _predictionResult = 'Error occurred';
        _accuracy = 0.0;
        _allPredictions = [];
        _isLoading = false;
        _predictionTime = DateTime.now(); // Store the timestamp
      });
    }
  }

  Future<void> _saveToFirebase(String className, double accuracy) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final id = Random().nextInt(100000);

      // Convert all predictions to a map format for Firebase
      List<Map<String, dynamic>> predictionsForFirebase = [];
      for (var pred in _allPredictions) {
        predictionsForFirebase.add({
          'label': pred.label,
          'confidence': pred.confidence,
        });
      }

      await dbRef.push().set({
        "id": id,
        "className": className,
        "accuracy": accuracy.toStringAsFixed(4),
        "timestamp": timestamp,
        "allPredictions": predictionsForFirebase, // Store all predictions
      });

      print("Data saved to Firebase successfully");
    } catch (e) {
      print("Error saving to Firebase: $e");
    }
  }

  // Function to build the detailed prediction breakdown
  Widget _buildPredictionBreakdown() {
    if (_allPredictions.isEmpty) return Container();

    // Sort predictions by confidence (highest first)
    List<PredictionData> sortedPredictions = List.from(_allPredictions);
    sortedPredictions.sort((a, b) => b.confidence.compareTo(a.confidence));

    // Calculate total confidence of displayed predictions
    double totalConfidence = sortedPredictions.fold(
      0.0,
      (sum, pred) => sum + pred.confidence,
    );

    // Normalize predictions to ensure they sum to exactly 100%
    List<PredictionData> normalizedPredictions = [];
    double cumulativeSum = 0.0;

    for (int i = 0; i < sortedPredictions.length; i++) {
      double normalizedConfidence;
      if (i == sortedPredictions.length - 1) {
        // For the last item, use the remaining percentage to ensure total is exactly 100%
        normalizedConfidence = 1.0 - cumulativeSum;
      } else {
        // Normalize proportionally
        normalizedConfidence =
            sortedPredictions[i].confidence / totalConfidence;
        cumulativeSum += normalizedConfidence;
      }

      normalizedPredictions.add(
        PredictionData(
          label: sortedPredictions[i].label,
          confidence: normalizedConfidence,
        ),
      );
    }

    // Recalculate total confidence after normalization
    double normalizedTotalConfidence = normalizedPredictions.fold(
      0.0,
      (sum, pred) => sum + pred.confidence,
    );

    // Calculate remaining percentage for classes other than the top prediction
    double topPredictionConfidence = normalizedPredictions.first.confidence;
    double remainingPercentage =
        normalizedTotalConfidence - topPredictionConfidence;

    return Container(
      width: 350,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Prediction Breakdown',
                style: GoogleFonts.robotoSlab(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Top Prediction: ${normalizedPredictions.first.label} (${(topPredictionConfidence * 100).toStringAsFixed(2)}%)',
                style: GoogleFonts.robotoSlab(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Remaining ${((remainingPercentage) * 100).toStringAsFixed(2)}% distributed among ${normalizedPredictions.length - 1} other classes:',
                style: GoogleFonts.robotoSlab(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: 8),
              // Wrap the predictions in a scrollable container
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: 200, // Limit the height to prevent overflow
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...normalizedPredictions.map((pred) {
                        double percentage = pred.confidence * 100;
                        bool isTopPrediction =
                            pred == normalizedPredictions.first;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Row(
                                  children: [
                                    if (isTopPrediction)
                                      Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 16,
                                      ),
                                    SizedBox(width: isTopPrediction ? 4 : 0),
                                    Expanded(
                                      child: Text(
                                        pred.label,
                                        style: GoogleFonts.robotoSlab(
                                          fontSize: 10,
                                          fontWeight: isTopPrediction
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  '${percentage.toStringAsFixed(2)}%',
                                  style: GoogleFonts.robotoSlab(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                              Expanded(
                                flex: 5,
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    return Container(
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: pred.confidence,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: isTopPrediction
                                                ? const Color.fromARGB(
                                                    255,
                                                    252,
                                                    92,
                                                    0,
                                                  )
                                                : const Color.fromARGB(
                                                    255,
                                                    248,
                                                    189,
                                                    25,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      SizedBox(height: 8),
                      Text(
                        'Total: ${(normalizedTotalConfidence * 100).toStringAsFixed(2)}%',
                        style: GoogleFonts.robotoSlab(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Chili Pepper Classifier",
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
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline, color: Colors.white),
            onPressed: _showWelcomePopup, // Reuse the existing popup method
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Enhanced DrawerHeader with custom height
            Container(
              height: 100, // Custom height for the drawer header
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFE63946), // Hot Red
                    Color(0xFFF77F00), // Spicy Orange
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Container(
                    //   padding: EdgeInsets.all(8),
                    //   decoration: BoxDecoration(
                    //     color: Colors.white.withOpacity(0.2),
                    //     shape: BoxShape.circle,
                    //   ),
                    //   child: Icon(
                    //     Icons.local_fire_department,
                    //     size: 40,
                    //     color: Colors.white,
                    //   ),
                    // ),
                    // SizedBox(height: 12),
                    Text(
                      "Chili Pepper Classifier",
                      style: GoogleFonts.robotoSlab(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    // SizedBox(height: 8),
                    Text(
                      "AI-Powered Identification",
                      style: GoogleFonts.robotoSlab(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: Text(
                'Accurate Result',
                style: GoogleFonts.robotoSlab(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                // Navigate to the accurate result page
                Navigator.pushNamed(context, '/accurate-result');
              },
            ),
            ListTile(
              leading: const Icon(Icons.show_chart),
              title: Text(
                'Graph',
                style: GoogleFonts.robotoSlab(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                // Navigate to the graph page
                Navigator.pushNamed(context, '/graph');
              },
            ),
            ListTile(
              leading: const Icon(Icons.category),
              title: Text(
                'Chili pepper classes',
                style: GoogleFonts.robotoSlab(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                // Navigate to the chili pepper classes page
                Navigator.pushNamed(context, '/chili-pepper-classes');
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        // Make the entire body scrollable
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Welcome section with instructions - hidden when image is selected or camera is active
              // if (!_isCameraActive && _image == null)
              //   Container(
              //     padding: EdgeInsets.all(16),
              //     decoration: BoxDecoration(
              //       color: Colors.grey[100],
              //       borderRadius: BorderRadius.circular(12),
              //       boxShadow: [
              //         BoxShadow(
              //           color: Colors.grey.withOpacity(0.2),
              //           spreadRadius: 1,
              //           blurRadius: 5,
              //           offset: Offset(0, 2),
              //         ),
              //       ],
              //     ),
              //     child: Column(
              //       crossAxisAlignment: CrossAxisAlignment.start,
              //       children: [
              //         Text(
              //           'Welcome to Chili Pepper Classifier!',
              //           style: GoogleFonts.robotoSlab(
              //             fontSize: 20,
              //             fontWeight: FontWeight.bold,
              //             color: Color(0xFFE63946),
              //           ),
              //         ),
              //         SizedBox(height: 8),
              //         Text(
              //           'Identify chili pepper varieties with AI-powered image recognition.',
              //           style: GoogleFonts.robotoSlab(
              //             fontSize: 14,
              //             color: Colors.grey[700],
              //           ),
              //         ),
              //         SizedBox(height: 12),
              //         Text(
              //           'How to use:',
              //           style: GoogleFonts.robotoSlab(
              //             fontSize: 16,
              //             fontWeight: FontWeight.bold,
              //             color: Colors.grey[800],
              //           ),
              //         ),
              //         SizedBox(height: 4),
              //         _buildInstructionItem(
              //           1,
              //           'Use the camera button below to take a photo of a chili pepper',
              //         ),
              //         _buildInstructionItem(
              //           2,
              //           'Or use the gallery button to select an existing image',
              //         ),
              //         _buildInstructionItem(
              //           3,
              //           'The AI will analyze the image and provide a prediction',
              //         ),
              //       ],
              //     ),
              //   ),
              if (!_isCameraActive && _image == null) SizedBox(height: 20),

              // Camera/Image container with enhanced initial state
              Container(
                height: 350,
                width: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _isLoading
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
                          : Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.photo_camera,
                                    size: 60,
                                    color: Colors.grey[400],
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'No image selected',
                                    style: GoogleFonts.robotoSlab(
                                      fontSize: 18,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Take a photo or select from gallery',
                                    style: GoogleFonts.robotoSlab(
                                      fontSize: 14,
                                      color: Colors.grey[500],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                      // Overlay prediction result on top of the image/camera
                      // Only show overlay when there's a prediction result and not during active camera preview
                      if (_predictionResult.isNotEmpty && !_isCameraActive)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _accuracy > 0.5
                                  ? const Color.fromARGB(
                                      255,
                                      0,
                                      0,
                                      0,
                                    ).withOpacity(0.5)
                                  : Colors.white.withOpacity(0.8),
                              border: Border(
                                top: BorderSide(color: Colors.green, width: 2),
                                left: BorderSide(color: Colors.green, width: 2),
                                right: BorderSide(
                                  color: Colors.green,
                                  width: 2,
                                ),
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Prediction: $_predictionResult',
                                  style: GoogleFonts.robotoSlab(
                                    fontSize: 18,

                                    color: _accuracy > 0.5
                                        ? const Color.fromARGB(255, 253, 22, 22)
                                        : Colors.black,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Accuracy: ${(_accuracy * 100).toStringAsFixed(2)}%',
                                  style: GoogleFonts.robotoSlab(
                                    fontSize: 16,
                                    color: _accuracy > 0.5
                                        ? Colors.green
                                        : Colors.black,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Time: ${_predictionTime.toLocal().toString().split('.').first}',
                                  style: GoogleFonts.robotoSlab(
                                    fontSize: 14,
                                    color: _accuracy > 0.5
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Saved to Firebase',
                                  style: GoogleFonts.robotoSlab(
                                    fontSize: 14,
                                    color: _accuracy > 0.5
                                        ? Colors.green
                                        : Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 10),
              // Show the predicted class above the prediction breakdown
              if (_allPredictions.isNotEmpty)
                Text(
                  'Predicted Class: $_predictionResult',
                  style: GoogleFonts.robotoSlab(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              SizedBox(height: 8),
              // Show the description of the predicted class
              if (_allPredictions.isNotEmpty)
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: Offset(0, 1), // horizontal, vertical
                      ),
                    ],
                  ),
                  child: Text(
                    _getChiliPepperDescription(_predictionResult),
                    style: GoogleFonts.robotoSlab(
                      fontSize: 11,
                      height: 1.3,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              SizedBox(height: 8),
              // Add the prediction breakdown section
              if (_allPredictions.isNotEmpty) _buildPredictionBreakdown(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: StyleProvider(
        style: CustomStyleHook(),
        child: ConvexAppBar(
          style: TabStyle
              .fixedCircle, // Changed from react to fixedCircle for less curve
          height: 40, // Reduced height for less padding
          curveSize: 60, // Reduced curve size
          backgroundColor: const Color.fromARGB(255, 240, 55, 55),
          gradient: LinearGradient(
            colors: [
              const Color.fromARGB(255, 206, 17, 17),
              const Color.fromARGB(255, 230, 97, 9),
            ],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          items: [
            TabItem(
              icon: Icon(
                Icons.image,
                color: const Color.fromARGB(255, 255, 255, 255),
              ),
              title: 'Gallery',
            ),
            TabItem(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isCameraActive ? Icons.camera : Icons.camera_alt,
                  color: _isCameraActive
                      ? Colors.green
                      : const Color.fromARGB(
                          255,
                          240,
                          55,
                          55,
                        ), // Red color to match theme
                  size: 20,
                ),
              ),
              title: _isCameraActive ? 'Capture' : 'Camera',
            ),
            TabItem(
              icon: Icon(Icons.person, color: Colors.white),
              title: 'Profile',
            ),
          ],
          initialActiveIndex: 1,
          onTap: (int i) {
            switch (i) {
              case 0: // Gallery
                // Close camera if active
                if (_isCameraActive) {
                  _toggleCamera();
                }
                _pickImage();
                break;
              case 1: // Camera
                if (_isCameraActive) {
                  _captureImage();
                } else {
                  _toggleCamera();
                }
                break;
              case 2: // Profile
                // Close camera if active
                if (_isCameraActive) {
                  _toggleCamera();
                }
                // Navigate to ProfilePage and clear image when returning
                Navigator.pushNamed(context, '/profile').then((_) {
                  // Reset image when returning from profile
                  if (mounted) {
                    setState(() {
                      _image = null;
                      _predictionResult = '';
                      _allPredictions = [];
                    });
                  }
                });
                break;
            }
          },
        ),
      ),
    );
  }

  // Helper method to build instruction items
  Widget _buildInstructionItem(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Color(0xFFE63946),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: GoogleFonts.robotoSlab(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.robotoSlab(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Show welcome popup when the page first loads
  void _showWelcomePopup() {
    setState(() {
      _hasShownWelcomePopup = true; // Mark popup as shown
    });

    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Welcome to Chili Pepper Classifier!',
            style: GoogleFonts.robotoSlab(
              fontWeight: FontWeight.bold,
              color: Color(0xFFE63946), // Red color to match theme
            ),
            textAlign: TextAlign.center,
          ),
          titleTextStyle: GoogleFonts.robotoSlab(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Color(0xFFE63946), // Red color to match theme
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Identify chili pepper varieties with AI-powered image recognition.',
                  style: GoogleFonts.robotoSlab(color: Colors.grey[800]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Text(
                  'How to use:',
                  style: GoogleFonts.robotoSlab(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                _buildInstructionItem(
                  1,
                  'Use the camera button to take a photo of a chili pepper',
                ),
                _buildInstructionItem(
                  2,
                  'Or use the gallery button to select an existing image',
                ),
                _buildInstructionItem(
                  3,
                  'The AI will analyze the image and provide a prediction',
                ),
                _buildInstructionItem(
                  4,
                  'View detailed results and historical data in the other tabs',
                ),
              ],
            ),
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(
                    0xFFE63946,
                  ), // Red background color to match theme
                  foregroundColor: Colors.white, // White text color
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text('Okay'),
              ),
            ),
          ],
        );
      },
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
