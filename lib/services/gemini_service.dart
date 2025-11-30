import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/config/app_config.dart';

import 'package:flutter/foundation.dart';

/// Gemini AI Service for advanced AI analysis
class GeminiService {
  late final GenerativeModel _model;
  bool _initialized = false;

  /// Initialize Gemini AI model
  Future<void> initialize() async {
    if (_initialized) return;

    if (!AppConfig.hasGeminiApiKey) {
      throw Exception(
        'Gemini API key not configured. Please add it to .env file',
      );
    }

    _model = GenerativeModel(
      model: 'gemini-2.0-flash-exp',
      apiKey: AppConfig.geminiApiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024,
      ),
    );

    _initialized = true;
  }

  /// Analyze image with AI and provide detailed description
  Future<String> analyzeImage(
    Uint8List imageBytes, {
    String? customPrompt,
  }) async {
    await initialize();

    final prompt =
        customPrompt ??
        '''
Analyze this image in detail and provide:
1. Main subjects and objects in the scene
2. Colors, lighting, and composition
3. Context and setting
4. Any notable features or interesting elements
5. Potential use cases or applications

Be descriptive and insightful.
''';

    try {
      final imagePart = DataPart('image/jpeg', imageBytes);
      final content = [
        Content.multi([TextPart(prompt), imagePart]),
      ];

      final response = await _model.generateContent(content);
      return response.text ?? 'No analysis available';
    } catch (e) {
      debugPrint('Error analyzing image with Gemini: $e');
      return 'Error analyzing image: ${e.toString()}';
    }
  }

  /// Generate creative description from ML labels
  Future<String> enhanceMLResults({
    required List<String> labels,
    required List<String> objects,
    String? detectedText,
  }) async {
    await initialize();

    final prompt =
        '''
Based on the following ML detection results, provide a creative and insightful description:

Labels detected: ${labels.join(', ')}
Objects found: ${objects.join(', ')}
${detectedText != null ? 'Text content: $detectedText' : ''}

Create a coherent narrative about what's in the image, potential context, and interesting insights.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'No enhanced description available';
    } catch (e) {
      debugPrint('Error enhancing ML results: $e');
      return 'Unable to generate enhanced description';
    }
  }

  /// Get suggestions for image usage
  Future<List<String>> getSuggestions(String imageDescription) async {
    await initialize();

    final prompt =
        '''
Based on this image description: "$imageDescription"

Provide 5 creative and practical suggestions for how this image could be used.
Format as a simple numbered list.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      // Parse suggestions from response
      final suggestions = text
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .where((line) => RegExp(r'^\d+\.').hasMatch(line))
          .map((line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
          .toList();

      return suggestions.isNotEmpty
          ? suggestions
          : ['No suggestions available'];
    } catch (e) {
      debugPrint('Error getting suggestions: $e');
      return ['Unable to generate suggestions'];
    }
  }

  /// Ask a question about the image
  Future<String> askQuestion(Uint8List imageBytes, String question) async {
    await initialize();

    try {
      final imagePart = DataPart('image/jpeg', imageBytes);
      final content = [
        Content.multi([TextPart(question), imagePart]),
      ];

      final response = await _model.generateContent(content);
      return response.text ?? 'No answer available';
    } catch (e) {
      debugPrint('Error asking question: $e');
      return 'Error: ${e.toString()}';
    }
  }

  /// Generate image caption
  Future<String> generateCaption(Uint8List imageBytes) async {
    await initialize();

    const prompt =
        'Generate a creative, engaging caption for this image suitable for social media. Keep it concise and impactful.';

    try {
      final imagePart = DataPart('image/jpeg', imageBytes);
      final content = [
        Content.multi([TextPart(prompt), imagePart]),
      ];

      final response = await _model.generateContent(content);
      return response.text ?? 'No caption generated';
    } catch (e) {
      debugPrint('Error generating caption: $e');
      return 'Unable to generate caption';
    }
  }

  /// Check if service is initialized and ready
  bool get isReady => _initialized && AppConfig.hasGeminiApiKey;
}
