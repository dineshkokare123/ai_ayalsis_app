import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// ML Kit Service for various AI features
class MLKitService {
  // Lazy initialization for better performance
  ImageLabeler? _imageLabeler;
  ObjectDetector? _objectDetector;
  TextRecognizer? _textRecognizer;
  FaceDetector? _faceDetector;

  /// Initialize Image Labeler
  ImageLabeler get imageLabeler {
    _imageLabeler ??= ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.5),
    );
    return _imageLabeler!;
  }

  /// Initialize Object Detector
  ObjectDetector get objectDetector {
    if (_objectDetector == null) {
      final options = ObjectDetectorOptions(
        mode: DetectionMode.single,
        classifyObjects: true,
        multipleObjects: true,
      );
      _objectDetector = ObjectDetector(options: options);
    }
    return _objectDetector!;
  }

  /// Initialize Text Recognizer
  TextRecognizer get textRecognizer {
    _textRecognizer ??= TextRecognizer();
    return _textRecognizer!;
  }

  /// Initialize Face Detector
  FaceDetector get faceDetector {
    if (_faceDetector == null) {
      final options = FaceDetectorOptions(
        enableClassification: true,
        enableLandmarks: true,
        enableTracking: true,
      );
      _faceDetector = FaceDetector(options: options);
    }
    return _faceDetector!;
  }

  /// Label images using ML Kit
  Future<List<ImageLabel>> labelImage(InputImage inputImage) async {
    try {
      final labels = await imageLabeler.processImage(inputImage);
      return labels;
    } catch (e) {
      debugPrint('Error labeling image: $e');
      return [];
    }
  }

  /// Detect objects in image
  Future<List<DetectedObject>> detectObjects(InputImage inputImage) async {
    try {
      final objects = await objectDetector.processImage(inputImage);
      return objects;
    } catch (e) {
      debugPrint('Error detecting objects: $e');
      return [];
    }
  }

  /// Extract text from image (OCR)
  Future<RecognizedText?> recognizeText(InputImage inputImage) async {
    try {
      final recognizedText = await textRecognizer.processImage(inputImage);
      return recognizedText;
    } catch (e) {
      debugPrint('Error recognizing text: $e');
      return null;
    }
  }

  /// Detect faces in image
  Future<List<Face>> detectFaces(InputImage inputImage) async {
    try {
      final faces = await faceDetector.processImage(inputImage);
      return faces;
    } catch (e) {
      debugPrint('Error detecting faces: $e');
      return [];
    }
  }

  /// Process image file and return InputImage
  InputImage inputImageFromFile(File file) {
    return InputImage.fromFile(file);
  }

  /// Process image from bytes
  InputImage inputImageFromBytes(Uint8List bytes, int width, int height) {
    // Define metadata required by ML Kit for raw bytes
    final metadata = InputImageMetadata(
      size: Size(width.toDouble(), height.toDouble()),
      rotation: InputImageRotation.rotation0deg, // Assuming no rotation
      format: InputImageFormat.nv21, // Common format for camera previews
      bytesPerRow:
          width, // Bytes per row is usually the image width for simple formats
    );

    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }

  /// Dispose all resources
  Future<void> dispose() async {
    await _imageLabeler?.close();
    await _objectDetector?.close();
    await _textRecognizer?.close();
    await _faceDetector?.close();
  }
}

/// ML Analysis Result
class MLAnalysisResult {
  final List<ImageLabel> labels;
  final List<DetectedObject> objects;
  final RecognizedText? recognizedText;
  final List<Face> faces;
  final DateTime timestamp;

  MLAnalysisResult({
    required this.labels,
    required this.objects,
    this.recognizedText,
    required this.faces,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  bool get hasLabels => labels.isNotEmpty;
  bool get hasObjects => objects.isNotEmpty;
  bool get hasText => recognizedText != null && recognizedText!.text.isNotEmpty;
  bool get hasFaces => faces.isNotEmpty;

  String get summary {
    final parts = <String>[];
    if (hasLabels) parts.add('${labels.length} labels');
    if (hasObjects) parts.add('${objects.length} objects');
    if (hasText) parts.add('text detected');
    if (hasFaces) parts.add('${faces.length} faces');
    return parts.isEmpty ? 'No analysis results' : parts.join(', ');
  }
}
