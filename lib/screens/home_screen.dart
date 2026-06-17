import 'dart:typed_data';

import 'package:facial_filter_app/screens/editor_screen.dart';
import 'package:facial_filter_app/screens/ghosting_camera_screen.dart';
import 'package:facial_filter_app/screens/live_camera_screen.dart';
import 'package:facial_filter_app/services/image_processor.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _pickAndOpen(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, maxWidth: 1920);
    if (file == null || !context.mounted) return;

    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not decode image')),
        );
      }
      return;
    }

    final processor = ImageProcessor();
    final normalized = processor.normalizeForPreview(decoded);

    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          sourceImage: normalized,
          sourceBytes: Uint8List.fromList(img.encodePng(normalized)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'Facial Filter App',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Real-time facial filters powered by Digital Image Processing.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white60,
                    ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    _ActionCard(
                      icon: Icons.photo_library_outlined,
                      title: 'Gallery',
                      subtitle: 'Import photo for filter stack',
                      onTap: () => _pickAndOpen(context, ImageSource.gallery),
                    ),
                    _ActionCard(
                      icon: Icons.camera_alt_outlined,
                      title: 'Live Camera',
                      subtitle: 'Real-time filters while shooting',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LiveCameraScreen(),
                          ),
                        );
                      },
                    ),
                    _ActionCard(
                      icon: Icons.blur_on,
                      title: 'Ghosting Mode',
                      subtitle: 'Live frame averaging',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const GhostingCameraScreen(),
                          ),
                        );
                      },
                    ),
                    _ActionCard(
                      icon: Icons.school_outlined,
                      title: 'DIP Concepts',
                      subtitle: 'Point, spatial, temporal filters',
                      onTap: () => _showConcepts(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showConcepts(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('Filter → DIP Mapping', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            _ConceptRow('Negative', 'Point processing: s = 255 − r'),
            _ConceptRow('Brightness', 'Linear transform: s = r + β'),
            _ConceptRow('Ghosting', 'Temporal averaging over N frames'),
            _ConceptRow('Sketch', 'Grayscale → invert → blur → color dodge'),
            _ConceptRow('Blur BG', 'Gaussian kernel + elliptical mask'),
            _ConceptRow('Denoise', 'Box filter / low-pass smoothing'),
            _ConceptRow('Masking', 'Region-selective point transform'),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
              const Spacer(),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConceptRow extends StatelessWidget {
  const _ConceptRow(this.filter, this.concept);
  final String filter;
  final String concept;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(filter, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(concept, style: const TextStyle(color: Colors.white70))),
        ],
      ),
    );
  }
}
