import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../core/theme/app_theme.dart';
import '../widgets/glass_widgets.dart';
import '../services/ml_kit_service.dart';
import '../services/gemini_service.dart';

/// Analysis screen showing all ML/AI results
class AnalysisScreen extends StatefulWidget {
  final String imagePath;

  const AnalysisScreen({super.key, required this.imagePath});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen>
    with SingleTickerProviderStateMixin {
  final MLKitService _mlKitService = MLKitService();
  final GeminiService _geminiService = GeminiService();

  bool _isAnalyzing = false;

  List<ImageLabel> _labels = [];
  List<DetectedObject> _objects = [];
  String _recognizedText = '';
  List<Face> _faces = [];
  String _geminiAnalysis = '';
  String _geminiCaption = '';

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _analyzeImage();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mlKitService.dispose();
    super.dispose();
  }

  Future<void> _analyzeImage() async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final inputImage = InputImage.fromFile(File(widget.imagePath));

      // Run ML Kit analyses in parallel
      final results = await Future.wait([
        _mlKitService.labelImage(inputImage),
        _mlKitService.detectObjects(inputImage),
        _mlKitService.recognizeText(inputImage),
        _mlKitService.detectFaces(inputImage),
      ]);
      setState(() {
        _labels = results[0] as List<ImageLabel>;
        _objects = results[1] as List<DetectedObject>;
        final recognizedText =
            results[2] as RecognizedText?; // <-- FIX: Cast to RecognizedText?
        _recognizedText = recognizedText != null ? recognizedText.text : '';
        _faces = results[3] as List<Face>;
      });

      // Run Gemini AI analysis
      try {
        final imageBytes = await File(widget.imagePath).readAsBytes();
        final analysis = await _geminiService.analyzeImage(imageBytes);
        final caption = await _geminiService.generateCaption(imageBytes);

        setState(() {
          _geminiAnalysis = analysis;
          _geminiCaption = caption;
        });
      } catch (e) {
        debugPrint('Gemini analysis error: $e');
        setState(() {
          _geminiAnalysis =
              'Gemini AI analysis unavailable. Please configure your API key in the .env file.';
          _geminiCaption = 'Caption generation unavailable.';
        });
      }
    } catch (e) {
      debugPrint('Analysis error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error analyzing image: $e'),
            backgroundColor: AppTheme.accentPink,
          ),
        );
      }
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryDark,
              AppTheme.secondaryDark,
              AppTheme.primaryDark,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'AI Analysis',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const Spacer(),
                    if (_isAnalyzing)
                      const GradientLoadingIndicator(size: 30, strokeWidth: 3),
                  ],
                ),
              ),

              // Image Preview
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassContainer(
                  padding: EdgeInsets.zero,
                  child: ClipRRounded(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.file(
                      File(widget.imagePath),
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ).animate().fadeIn(duration: 600.ms).scale(),
              ),

              const SizedBox(height: 16),

              // Tab Bar
              GlassContainer(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(4),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicator: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white60,
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'Labels'),
                    Tab(text: 'Objects'),
                    Tab(text: 'Text'),
                    Tab(text: 'Faces'),
                    Tab(text: 'AI Analysis'),
                    Tab(text: 'Caption'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildLabelsTab(),
                    _buildObjectsTab(),
                    _buildTextTab(),
                    _buildFacesTab(),
                    _buildGeminiAnalysisTab(),
                    _buildCaptionTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabelsTab() {
    if (_isAnalyzing) {
      return const Center(child: GradientLoadingIndicator());
    }

    if (_labels.isEmpty) {
      return _buildEmptyState('No labels detected');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _labels.length,
      itemBuilder: (context, index) {
        final label = _labels[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child:
              GlassContainer(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.label,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Confidence: ${(label.confidence * 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 60,
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: label.confidence,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                  .animate()
                  .fadeIn(delay: Duration(milliseconds: index * 50))
                  .slideX(begin: -0.2, end: 0),
        );
      },
    );
  }

  Widget _buildObjectsTab() {
    if (_isAnalyzing) {
      return const Center(child: GradientLoadingIndicator());
    }

    if (_objects.isEmpty) {
      return _buildEmptyState('No objects detected');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _objects.length,
      itemBuilder: (context, index) {
        final obj = _objects[index];
        final labels = obj.labels;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child:
              GlassContainer(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: AppTheme.secondaryGradient,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.camera_enhance,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'Object ${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        if (labels.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ...labels.map(
                            (label) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    label.text,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${(label.confidence * 100).toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.6,
                                      ),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                  .animate()
                  .fadeIn(delay: Duration(milliseconds: index * 50))
                  .slideX(begin: -0.2, end: 0),
        );
      },
    );
  }

  Widget _buildTextTab() {
    if (_isAnalyzing) {
      return const Center(child: GradientLoadingIndicator());
    }

    if (_recognizedText.isEmpty) {
      return _buildEmptyState('No text detected');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: GlassContainer(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.text_fields,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Recognized Text',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SelectableText(
              _recognizedText,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 16,
                height: 1.6,
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 600.ms),
    );
  }

  Widget _buildFacesTab() {
    if (_isAnalyzing) {
      return const Center(child: GradientLoadingIndicator());
    }

    if (_faces.isEmpty) {
      return _buildEmptyState('No faces detected');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _faces.length,
      itemBuilder: (context, index) {
        final face = _faces[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child:
              GlassContainer(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: AppTheme.secondaryGradient,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.face,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'Face ${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (face.smilingProbability != null)
                          _buildFaceAttribute(
                            'Smiling',
                            face.smilingProbability!,
                          ),
                        if (face.leftEyeOpenProbability != null)
                          _buildFaceAttribute(
                            'Left Eye Open',
                            face.leftEyeOpenProbability!,
                          ),
                        if (face.rightEyeOpenProbability != null)
                          _buildFaceAttribute(
                            'Right Eye Open',
                            face.rightEyeOpenProbability!,
                          ),
                      ],
                    ),
                  )
                  .animate()
                  .fadeIn(delay: Duration(milliseconds: index * 50))
                  .slideX(begin: -0.2, end: 0),
        );
      },
    );
  }

  Widget _buildFaceAttribute(String label, double probability) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          Text(
            '${(probability * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeminiAnalysisTab() {
    if (_isAnalyzing) {
      return const Center(child: GradientLoadingIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: GlassContainer(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Gemini AI Analysis',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SelectableText(
              _geminiAnalysis.isEmpty
                  ? 'Analyzing with Gemini AI...'
                  : _geminiAnalysis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 16,
                height: 1.6,
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 600.ms),
    );
  }

  Widget _buildCaptionTab() {
    if (_isAnalyzing) {
      return const Center(child: GradientLoadingIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.secondaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.title,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'AI Generated Caption',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SelectableText(
                  _geminiCaption.isEmpty
                      ? 'Generating caption...'
                      : _geminiCaption,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 18,
                    height: 1.6,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 600.ms),
          const SizedBox(height: 16),
          if (_geminiCaption.isNotEmpty)
            GradientButton(
              text: 'Copy Caption',
              icon: Icons.copy,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _geminiCaption));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Caption copied to clipboard!'),
                    backgroundColor: AppTheme.accentPurple,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: GlassContainer(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.info_outline,
              size: 64,
              color: Colors.white.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 600.ms),
    );
  }
}

// Custom ClipRRect widget
class ClipRRounded extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;

  const ClipRRounded({
    super.key,
    required this.child,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(borderRadius: borderRadius, child: child);
  }
}
