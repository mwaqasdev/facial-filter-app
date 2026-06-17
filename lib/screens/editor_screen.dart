import 'dart:async';
import 'dart:typed_data';

import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/models/filter_stack_item.dart';
import 'package:facial_filter_app/models/filter_type.dart';
import 'package:facial_filter_app/services/export_service.dart';
import 'package:facial_filter_app/services/filter_pipeline.dart';
import 'package:facial_filter_app/widgets/before_after_view.dart';
import 'package:facial_filter_app/widgets/filter_controls.dart';
import 'package:facial_filter_app/widgets/histogram_overlay.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.sourceImage,
    required this.sourceBytes,
  });

  final img.Image sourceImage;
  final Uint8List sourceBytes;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _export = ExportService();

  late img.Image _source;
  Uint8List? _filteredBytes;
  img.Image? _filteredImage;

  List<FilterStackItem> _stack = [];
  int _selectedIndex = 0;
  FilterParams _devParams = const FilterParams();

  bool _showComparison = false;
  bool _showHistogram = true;
  bool _developerMode = false;
  double _splitRatio = 0.5;

  bool _processing = false;
  double _fps = 0;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _source = img.Image.from(widget.sourceImage);
    _filteredBytes = widget.sourceBytes;
    _filteredImage = img.Image.from(_source);
  }
  

  FilterParams get _activeParams {
    if (_stack.isEmpty) return _devParams;
    final item = _stack[_selectedIndex.clamp(0, _stack.length - 1)];
    return FilterParams(
      brightness: item.params.brightness,
      kernelSize: _devParams.kernelSize,
      blurRadius: item.params.blurRadius,
      noiseStrength: item.params.noiseStrength,
      grayR: _devParams.grayR,
      grayG: _devParams.grayG,
      grayB: _devParams.grayB,
      sketchBlur: item.params.sketchBlur,
      maskCenterX: item.params.maskCenterX,
      maskCenterY: _devParams.maskCenterY,
      maskRadiusX: item.params.maskRadiusX,
      maskRadiusY: item.params.maskRadiusY,
      invertMask: item.params.invertMask,
      ghostFrameCount: item.params.ghostFrameCount,
    );
  }

  void _scheduleProcess() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), _process);
  }

  Future<void> _process() async {
    if (_processing) return;
    _processing = true;
    final sw = Stopwatch()..start();

    final stack = List<FilterStackItem>.from(_stack);
    final source = img.Image.from(_source);
    final devParams = _devParams;

    final result = await FilterPipeline.applyAsync(
      source,
      stack,
      devParams,
    );

    if (!mounted) return;
    sw.stop();
    setState(() {
      _filteredImage = result;
      _filteredBytes = Uint8List.fromList(img.encodePng(result));
      _fps = 1000 / sw.elapsedMilliseconds.clamp(1, 9999);
      _processing = false;
    });
  }

  void _addFilter(FilterId id) {
    setState(() {
      _stack.add(FilterStackItem(id: id));
      _selectedIndex = _stack.length - 1;
    });
    _scheduleProcess();
  }

  void _updateSelectedParams(FilterParams params) {
    if (_stack.isEmpty) return;
    setState(() {
      _stack[_selectedIndex] =
          _stack[_selectedIndex].copyWith(params: params);
    });
    _scheduleProcess();
  }

  Future<void> _save() async {
    if (_filteredImage == null) return;
    try {
      await _export.savePng(_filteredImage!);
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

  Future<void> _share() async {
    if (_filteredImage == null) return;
    await _export.sharePng(_filteredImage!);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedId =
        _stack.isEmpty ? null : _stack[_selectedIndex.clamp(0, _stack.length - 1)].id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter Editor'),
        actions: [
          IconButton(
            tooltip: 'Histogram',
            icon: Icon(_showHistogram ? Icons.bar_chart : Icons.bar_chart_outlined),
            onPressed: () => setState(() => _showHistogram = !_showHistogram),
          ),
          IconButton(
            tooltip: 'Before / After',
            icon: Icon(_showComparison ? Icons.compare : Icons.compare_outlined),
            onPressed: () => setState(() => _showComparison = !_showComparison),
          ),
          IconButton(
            tooltip: 'Developer mode',
            icon: Icon(_developerMode ? Icons.code : Icons.code_off),
            onPressed: () => setState(() => _developerMode = !_developerMode),
          ),
          IconButton(
            tooltip: 'Save',
            icon: const Icon(Icons.save_alt),
            onPressed: _save,
          ),
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share),
            onPressed: _share,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                BeforeAfterView(
                  beforeBytes: widget.sourceBytes,
                  afterBytes: _filteredBytes,
                  showComparison: _showComparison,
                  splitRatio: _splitRatio,
                  onSplitChanged: (v) => setState(() => _splitRatio = v),
                ),
                if (_processing)
                  const ColoredBox(
                    color: Color(0x22000000),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                HistogramOverlay(
                  image: _filteredImage,
                  params: _activeParams,
                  visible: _showHistogram,
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: FpsCounter(fps: _fps),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  FilterSelector(
                    stack: _stack,
                    onAdd: _addFilter,
                    onRemove: (i) {
                      setState(() {
                        _stack.removeAt(i);
                        _selectedIndex = (_selectedIndex).clamp(0, _stack.length - 1);
                      });
                      _scheduleProcess();
                    },
                    onToggle: (i) {
                      setState(() {
                        _stack[i] = _stack[i].copyWith(enabled: !_stack[i].enabled);
                      });
                      _scheduleProcess();
                    },
                    selectedIndex: _selectedIndex,
                    onSelect: (i) => setState(() => _selectedIndex = i),
                  ),
                  const SizedBox(height: 16),
                  ParameterSliders(
                    filterId: selectedId,
                    params: _stack.isEmpty
                        ? const FilterParams()
                        : _stack[_selectedIndex].params,
                    onChanged: _updateSelectedParams,
                  ),
                  if (_developerMode) ...[
                    const SizedBox(height: 16),
                    DeveloperModePanel(
                      params: _devParams,
                      onChanged: (p) {
                        setState(() => _devParams = p);
                        _scheduleProcess();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
