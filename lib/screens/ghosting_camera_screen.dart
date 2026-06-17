import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/services/camera_frame_processor.dart';
import 'package:facial_filter_app/services/export_service.dart';
import 'package:facial_filter_app/widgets/histogram_overlay.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

/// Live camera mode: temporal frame averaging for ghosting / motion blur.
class GhostingCameraScreen extends StatefulWidget {
  const GhostingCameraScreen({super.key});

  @override
  State<GhostingCameraScreen> createState() => _GhostingCameraScreenState();
}

class _GhostingCameraScreenState extends State<GhostingCameraScreen> {
  CameraController? _controller;
  CameraDescription? _camera;
  bool _initialized = false;
  String? _error;

  FilterParams _params = const FilterParams(ghostFrameCount: 6);
  late GhostFrameProcessor _processor;

  CameraImage? _latestFrame;
  ui.Image? _previewUiImage;
  img.Image? _previewImage;

  double _fps = 0;
  Timer? _processTimer;
  bool _processing = false;

  final _export = ExportService();

  @override
  void initState() {
    super.initState();
    _processor = GhostFrameProcessor(maxFrames: _params.ghostFrameCount);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _error = 'No camera found');
        return;
      }

      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      _camera = front;

      _controller = CameraController(
        front,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await _controller!.initialize();

      // Steady ~8 FPS processing — avoids jitter from dropping random frames.
      _processTimer = Timer.periodic(
        const Duration(milliseconds: 125),
        (_) => _processLatestFrame(),
      );

      await _controller!.startImageStream((frame) {
        _latestFrame = frame;
      });

      if (mounted) setState(() => _initialized = true);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _processLatestFrame() async {
    final frame = _latestFrame;
    if (frame == null || _processing || !mounted) return;

    _processing = true;
    final sw = Stopwatch()..start();

    final rgba = _processor.process(frame, _camera!);

    if (rgba == null || !mounted) {
      _processing = false;
      return;
    }

    sw.stop();

    // Build histogram source from averaged RGBA (small buffer, no JPEG).
    final histImage = img.Image.fromBytes(
      width: _processor.displayWidth,
      height: _processor.displayHeight,
      bytes: rgba.buffer,
      numChannels: 4,
    );

    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      _processor.displayWidth,
      _processor.displayHeight,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    final uiImage = await completer.future;
    _previewUiImage?.dispose();

    if (!mounted) {
      uiImage.dispose();
      _processing = false;
      return;
    }

    setState(() {
      _previewUiImage = uiImage;
      _previewImage = histImage;
      _fps = 1000 / sw.elapsedMilliseconds.clamp(1, 9999);
      _processing = false;
    });
  }

  Future<void> _saveFrame() async {
    if (_previewImage == null) return;
    try {
      await _export.savePng(_previewImage!, prefix: 'ghost');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved to gallery')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is StateError && e.message == 'Gallery permission denied'
                ? 'Could not save — allow Photos access in Settings'
                : 'Save failed: $e',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _processTimer?.cancel();
    _controller?.stopImageStream();
    _controller?.dispose();
    _previewUiImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aspect = _controller?.value.aspectRatio ?? 9 / 16;
    final bufferLabel =
        '${_processor.bufferedCount}/${_params.ghostFrameCount} frames';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ghosting Mode'),
        actions: [
          IconButton(
            tooltip: 'Save current frame',
            icon: const Icon(Icons.save_alt),
            onPressed: _previewImage == null ? null : _saveFrame,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ColoredBox(
              color: Colors.black,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_error != null)
                    Center(child: Text(_error!))
                  else if (!_initialized)
                    const Center(child: CircularProgressIndicator())
                  else
                    Center(
                      child: AspectRatio(
                        aspectRatio: aspect,
                        child: ClipRect(
                          child: _previewUiImage != null
                              ? RawImage(
                                  image: _previewUiImage,
                                  fit: BoxFit.cover,
                                )
                              : const ColoredBox(color: Colors.black12),
                        ),
                      ),
                    ),
                  if (_initialized && !_processor.isReady)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(strokeWidth: 2),
                            const SizedBox(height: 12),
                            Text(
                              'Building motion buffer… $bufferLabel',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  HistogramOverlay(
                    image: _previewImage,
                    params: _params,
                    visible: _processor.isReady,
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _infoChip(
                      icon: Icons.blur_on,
                      label: 'Motion trail',
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: FpsCounter(fps: _fps),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: _infoChip(
                      icon: Icons.layers,
                      label: bufferLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How it works',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Averages the last N camera frames. Hold still for a sharp image; '
                  'move slowly to see a smooth ghost / motion trail.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Trail length (N)',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${_params.ghostFrameCount} frames',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Slider(
                  value: _params.ghostFrameCount.toDouble(),
                  min: 3,
                  max: 15,
                  divisions: 12,
                  label: '${_params.ghostFrameCount}',
                  onChanged: (v) {
                    final count = v.round();
                    setState(() {
                      _params = _params.copyWith(ghostFrameCount: count);
                      _processor.maxFrames = count;
                      _processor.reset();
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}
