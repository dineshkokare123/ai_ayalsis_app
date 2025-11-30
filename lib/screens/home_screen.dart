import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_theme.dart';
import '../widgets/glass_widgets.dart';
import 'analysis_screen.dart';
import 'package:image_picker/image_picker.dart';

/// Home screen with feature cards and navigation
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AnalysisScreen(imagePath: image.path),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: AppTheme.accentPink,
          ),
        );
      }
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
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 200,
                floating: false,
                pinned: true,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  title:
                      Text(
                            'Smart AI Vision',
                            style: Theme.of(context).textTheme.headlineMedium,
                          )
                          .animate()
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.3, end: 0),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient.scale(0.3),
                    ),
                    child: Center(
                      child:
                          Icon(
                                Icons.remove_red_eye,
                                size: 80,
                                color: Colors.white.withValues(alpha: 0.3),
                              )
                              .animate(
                                onPlay: (controller) => controller.repeat(),
                              )
                              .shimmer(
                                duration: 2000.ms,
                                color: AppTheme.accentBlue.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                    ),
                  ),
                ),
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Welcome Card
                    GlassContainer(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Unlock the Power of AI',
                                style: Theme.of(context).textTheme.displaySmall,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Analyze images with cutting-edge machine learning and AI technology.',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms)
                        .slideX(begin: -0.2, end: 0),

                    const SizedBox(height: 32),

                    // Action Buttons
                    Text(
                      'Choose Image Source',
                      style: Theme.of(context).textTheme.titleLarge,
                    ).animate().fadeIn(delay: 400.ms, duration: 600.ms),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child:
                              GradientButton(
                                    text: 'Camera',
                                    icon: Icons.camera_alt,
                                    onPressed: () =>
                                        _pickImage(ImageSource.camera),
                                    gradient: AppTheme.primaryGradient,
                                  )
                                  .animate()
                                  .fadeIn(delay: 600.ms, duration: 600.ms)
                                  .scale(begin: const Offset(0.8, 0.8)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child:
                              GradientButton(
                                    text: 'Gallery',
                                    icon: Icons.photo_library,
                                    onPressed: () =>
                                        _pickImage(ImageSource.gallery),
                                    gradient: AppTheme.secondaryGradient,
                                  )
                                  .animate()
                                  .fadeIn(delay: 800.ms, duration: 600.ms)
                                  .scale(begin: const Offset(0.8, 0.8)),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Features Section
                    Text(
                      'AI Features',
                      style: Theme.of(context).textTheme.titleLarge,
                    ).animate().fadeIn(delay: 1000.ms, duration: 600.ms),

                    const SizedBox(height: 16),

                    // Feature Cards Grid
                    ..._buildFeatureCards(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFeatureCards() {
    final features = [
      {
        'icon': Icons.label,
        'title': 'Image Labeling',
        'description': 'Identify objects, scenes, and concepts in images',
        'gradient': AppTheme.primaryGradient,
        'delay': 1200,
      },
      {
        'icon': Icons.camera_enhance,
        'title': 'Object Detection',
        'description': 'Locate and classify multiple objects in real-time',
        'gradient': AppTheme.secondaryGradient,
        'delay': 1400,
      },
      {
        'icon': Icons.text_fields,
        'title': 'Text Recognition (OCR)',
        'description': 'Extract text from images with high accuracy',
        'gradient': AppTheme.primaryGradient,
        'delay': 1600,
      },
      {
        'icon': Icons.face,
        'title': 'Face Detection',
        'description': 'Detect faces and analyze facial features',
        'gradient': AppTheme.secondaryGradient,
        'delay': 1800,
      },
      {
        'icon': Icons.auto_awesome,
        'title': 'Gemini AI Analysis',
        'description': 'Get detailed AI-powered image insights',
        'gradient': AppTheme.primaryGradient,
        'delay': 2000,
      },
      {
        'icon': Icons.psychology,
        'title': 'Smart Suggestions',
        'description': 'Receive AI-generated creative suggestions',
        'gradient': AppTheme.secondaryGradient,
        'delay': 2200,
      },
    ];

    return features.map((feature) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child:
            FeatureCard(
                  icon: feature['icon'] as IconData,
                  title: feature['title'] as String,
                  description: feature['description'] as String,
                  gradient: feature['gradient'] as Gradient,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Select an image to use ${feature['title']}',
                        ),
                        backgroundColor: AppTheme.accentPurple,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                )
                .animate()
                .fadeIn(
                  delay: Duration(milliseconds: feature['delay'] as int),
                  duration: 600.ms,
                )
                .slideX(begin: -0.2, end: 0),
      );
    }).toList();
  }
}
