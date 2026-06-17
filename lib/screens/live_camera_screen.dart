import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/models/filter_type.dart';
import 'package:facial_filter_app/services/camera_image_utils.dart';
import 'package:facial_filter_app/services/export_service.dart';
import 'package:facial_filter_app/services/live_camera_processor.dart';
import 'package:facial_filter_app/widgets/filter_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

/// Live camera — smooth preview; filters run on the image stream (not takePicture).
class LiveCameraScreen extends StatefulWidget {
  const LiveCameraScreen({super.key});

  @override
  State<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends State<LiveCameraScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  bool _initialized = false;
  String? _error;

  CameraImage? _latestFrame;
  bool _streaming = false;
  Timer? _processTimer;
  int _processingGeneration = 0;

  FilterId? _liveFilter;
  FilterParams _liveParams = const FilterParams();
  ui.Image? _filteredFrame;
  img.Image? _captureImage;
  double _fps = 0;
  bool _filterBusy = false;
  String? _filterStatus;

  final _export = ExportService();

  CameraDescription get _camera => _cameras[_cameraIndex];

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _error = 'No camera found');
        return;
      }
      _cameraIndex = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      if (_cameraIndex < 0) _cameraIndex = 0;
      await _startController(_cameras[_cameraIndex]);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _startController(CameraDescription camera) async {
    await _stopStreamProcessing();

    await _controller?.dispose();
    _filteredFrame?.dispose();
    _filteredFrame = null;

    setState(() {
      _captureImage = null;
      _liveFilter = null;
      _filterStatus = null;
      _initialized = false;
    });

    _controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    await _controller!.initialize();

    if (mounted) setState(() => _initialized = true);
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;
    final activeFilter = _liveFilter;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _startController(_cameras[_cameraIndex]);
    if (activeFilter != null) {
      setState(() => _liveFilter = activeFilter);
      await _startStreamProcessing();
    }
  }

  Future<void> _startStreamProcessing() async {
    final controller = _controller;
    final filter = _liveFilter;
    if (controller == null || filter == null || !controller.value.isInitialized) {
      return;
    }

    if (!_streaming) {
      await controller.startImageStream((f) => _latestFrame = f);
      _streaming = true;
    }

    _processTimer?.cancel();
    final interval = isLiveFastFilter(filter) ? 90 : 200;
    _processTimer = Timer.periodic(
      Duration(milliseconds: interval),
      (_) => _processStreamFrame(),
    );
    _processStreamFrame();
  }

  Future<void> _stopStreamProcessing() async {
    _processTimer?.cancel();
    _processTimer = null;
    _latestFrame = null;

    if (_streaming && _controller != null) {
      try {
        await _controller!.stopImageStream();
      } catch (_) {}
      _streaming = false;
    }
  }

  Future<void> _processStreamFrame() async {
    final filter = _liveFilter;
    final controller = _controller;
    if (filter == null || controller == null || !mounted || _filterBusy) return;

    final frame = _latestFrame;
    if (frame == null) return;

    _filterBusy = true;
    final gen = ++_processingGeneration;
    final sw = Stopwatch()..start();

    try {
      var image = CameraImageUtils.convert(frame);
      if (image == null) {
        if (mounted && gen == _processingGeneration) {
          setState(() => _filterStatus = 'Waiting for frames…');
        }
        return;
      }

      image = CameraImageUtils.orientForPortraitPreview(image, _camera);
      image = CameraImageUtils.resize(image, 360);

      final previewAspect = CameraImageUtils.portraitAspectRatio(controller);
      image = CameraImageUtils.cropCover(image, previewAspect);

      final filtered = isLiveFastFilter(filter)
          ? LiveCameraProcessor.applyFilterSync(image, filter, _liveParams)
          : await LiveCameraProcessor.applyFilterAsync(image, filter, _liveParams);

      if (filtered == null || !mounted || gen != _processingGeneration) return;

      final rgba = CameraImageUtils.toRgba(filtered);
      final completer = Completer<ui.Image>();
      ui.decodeImageFromPixels(
        rgba,
        filtered.width,
        filtered.height,
        ui.PixelFormat.rgba8888,
        completer.complete,
      );
      final uiFrame = await completer.future;

      if (!mounted || gen != _processingGeneration) {
        uiFrame.dispose();
        return;
      }

      sw.stop();
      final old = _filteredFrame;
      setState(() {
        _filteredFrame = uiFrame;
        _captureImage = filtered;
        _fps = 1000 / sw.elapsedMilliseconds.clamp(1, 9999);
        _filterStatus = null;
      });
      old?.dispose();
    } catch (e) {
      debugPrint('Live filter error: $e');
      if (mounted && gen == _processingGeneration) {
        setState(() => _filterStatus = 'Filter error — tap chip to retry');
      }
    } finally {
      _filterBusy = false;
    }
  }

  Future<void> _selectFilter(FilterId id) async {
    if (_liveFilter == id) {
      await _stopStreamProcessing();
      _filteredFrame?.dispose();
      setState(() {
        _liveFilter = null;
        _filteredFrame = null;
        _captureImage = null;
        _fps = 0;
        _filterStatus = null;
      });
      _processingGeneration++;
      return;
    }

    setState(() {
      _liveFilter = id;
      _liveParams = const FilterParams();
      _filteredFrame = null;
      _captureImage = null;
      _fps = 0;
      _filterStatus = 'Applying ${id.label}…';
    });
    _processingGeneration++;
    await _startStreamProcessing();
  }

  void _openFilterSheet() {
    if (_liveFilter == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select a filter chip first (e.g. Invert, Bright)'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A1A24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.of(sheetContext).padding.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _liveFilter!.label,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  _liveFilter!.concept.label,
                  style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                        color: Theme.of(sheetContext).colorScheme.primary,
                      ),
                ),
                const SizedBox(height: 12),
                ParameterSliders(
                  filterId: _liveFilter,
                  params: _liveParams,
                  onChanged: (p) {
                    setState(() => _liveParams = p);
                    setSheetState(() {});
                    _processingGeneration++;
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _capture() async {
    if (_captureImage != null && _liveFilter != null) {
      try {
        await _export.savePng(_captureImage!, prefix: 'capture');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to gallery')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_saveErrorMessage(e))),
        );
      }
      return;
    }

    if (_controller == null || !_controller!.value.isInitialized) return;

    final wasStreaming = _streaming;
    if (wasStreaming) await _stopStreamProcessing();

    try {
      final file = await _controller!.takePicture();
      final bytes = await file.readAsBytes();
      var decoded = img.decodeImage(bytes);
      if (decoded != null) {
        decoded = CameraImageUtils.orientJpegCapture(decoded, _camera);
        await _export.savePng(decoded, prefix: 'capture');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved to gallery')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_saveErrorMessage(e))),
        );
      }
    } finally {
      if (wasStreaming && _liveFilter != null) {
        await _startStreamProcessing();
      }
    }
  }

  String _saveErrorMessage(Object error) {
    if (error is StateError && error.message == 'Gallery permission denied') {
      return 'Could not save — allow Photos access in Settings';
    }
    return 'Save failed: $error';
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    _processTimer?.cancel();
    _controller?.stopImageStream();
    _controller?.dispose();
    _filteredFrame?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showStatus = _liveFilter != null &&
        _filterStatus != null &&
        _filteredFrame == null;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Live Camera',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (_cameras.length > 1)
            IconButton(
              icon: const Icon(Icons.cameraswitch, color: Colors.white),
              onPressed: _flipCamera,
            ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_error != null)
            Center(
              child: Text(_error!, style: const TextStyle(color: Colors.white)),
            )
          else if (!_initialized || _controller == null)
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          else
            CameraPreviewLayer(
              controller: _controller!,
              filteredFrame: _filteredFrame,
              filterActive: _liveFilter != null,
            ),

          if (showStatus)
            Positioned(
              top: MediaQuery.of(context).padding.top + 56,
              left: 16,
              right: 16,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _filterStatus!,
                    style: const TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 90,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.4),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomBar(
              liveFilter: _liveFilter,
              fps: _fps,
              onSelectFilter: (id) => _selectFilter(id),
              onOpenSettings: _openFilterSheet,
              onCapture: _capture,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.liveFilter,
    required this.fps,
    required this.onSelectFilter,
    required this.onOpenSettings,
    required this.onCapture,
  });

  final FilterId? liveFilter;
  final double fps;
  final ValueChanged<FilterId> onSelectFilter;
  final VoidCallback onOpenSettings;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black.withValues(alpha: 0.85), Colors.transparent],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (liveFilter != null && !isLiveFastFilter(liveFilter!))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${liveFilter!.label} may take a moment on this device',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _Chip(
                    label: 'Adjust',
                    icon: Icons.tune,
                    selected: false,
                    onTap: onOpenSettings,
                  ),
                  const SizedBox(width: 8),
                  ...FilterId.liveCamera.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _Chip(
                        label: _short(f),
                        icon: f.icon,
                        selected: liveFilter == f,
                        onTap: () => onSelectFilter(f),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 52,
                  child: liveFilter != null && fps > 0
                      ? Text(
                          '${fps.toStringAsFixed(0)} fps',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        )
                      : null,
                ),
                GestureDetector(
                  onTap: onCapture,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Center(
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 52),
              ],
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  String _short(FilterId id) => switch (id) {
        FilterId.negative => 'Invert',
        FilterId.brightness => 'Bright',
        FilterId.sketch => 'Sketch',
        FilterId.blurBackground => 'Blur',
        FilterId.noiseReduction => 'Denoise',
        FilterId.masking => 'Mask',
        _ => id.label,
      };
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? Theme.of(context).colorScheme.primary
          : Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: Colors.white),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
