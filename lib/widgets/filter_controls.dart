import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/models/filter_stack_item.dart';
import 'package:facial_filter_app/models/filter_type.dart';
import 'package:flutter/material.dart';

class FilterSelector extends StatelessWidget {
  const FilterSelector({
    super.key,
    required this.stack,
    required this.onAdd,
    required this.onRemove,
    required this.onToggle,
    required this.selectedIndex,
    required this.onSelect,
    this.availableFilters,
  });

  final List<FilterStackItem> stack;
  final ValueChanged<FilterId> onAdd;
  final ValueChanged<int> onRemove;
  final ValueChanged<int> onToggle;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<FilterId>? availableFilters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Filter Stack',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const Spacer(),
            PopupMenuButton<FilterId>(
              tooltip: 'Add filter',
              icon: const Icon(Icons.add_circle_outline),
              onSelected: onAdd,
              itemBuilder: (context) => (availableFilters ?? FilterId.values)
                  .map(
                    (f) => PopupMenuItem(
                      value: f,
                      child: Row(
                        children: [
                          Icon(f.icon, size: 18),
                          const SizedBox(width: 8),
                          Text(f.label),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 88,
          child: stack.isEmpty
              ? Center(
                  child: Text(
                    'Add filters to build a processing pipeline',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: stack.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = stack[index];
                    final selected = index == selectedIndex;
                    return GestureDetector(
                      onTap: () => onSelect(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 120,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: selected
                              ? Theme.of(context).colorScheme.primaryContainer
                              : const Color(0xFF1A1A24),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.white12,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(item.id.icon, size: 16),
                                const Spacer(),
                                InkWell(
                                  onTap: () => onToggle(index),
                                  child: Icon(
                                    item.enabled
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    size: 16,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => onRemove(index),
                                  child: const Icon(Icons.close, size: 16),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              item.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class ParameterSliders extends StatelessWidget {
  const ParameterSliders({
    super.key,
    required this.filterId,
    required this.params,
    required this.onChanged,
  });

  final FilterId? filterId;
  final FilterParams params;
  final ValueChanged<FilterParams> onChanged;

  @override
  Widget build(BuildContext context) {
    if (filterId == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${filterId!.label} Parameters',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(
          filterId!.concept.label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const SizedBox(height: 8),
        ..._buildSliders(context),
      ],
    );
  }

  List<Widget> _buildSliders(BuildContext context) {
    switch (filterId!) {
      case FilterId.brightness:
        return [
          _slider(
            context,
            label: 'Offset β',
            value: params.brightness.toDouble(),
            min: -100,
            max: 100,
            divisions: 200,
            onChanged: (v) => onChanged(params.copyWith(brightness: v.round())),
          ),
        ];
      case FilterId.blurBackground:
        return [
          _slider(
            context,
            label: 'Blur radius',
            value: params.blurRadius.toDouble(),
            min: 1,
            max: 30,
            divisions: 29,
            onChanged: (v) => onChanged(params.copyWith(blurRadius: v.round())),
          ),
          _slider(
            context,
            label: 'Mask radius X',
            value: params.maskRadiusX,
            min: 0.1,
            max: 0.6,
            onChanged: (v) => onChanged(params.copyWith(maskRadiusX: v)),
          ),
        ];
      case FilterId.noiseReduction:
        return [
          _slider(
            context,
            label: 'Kernel size',
            value: params.noiseStrength.toDouble(),
            min: 3,
            max: 15,
            divisions: 6,
            onChanged: (v) =>
                onChanged(params.copyWith(noiseStrength: v.round())),
          ),
        ];
      case FilterId.sketch:
        return [
          _slider(
            context,
            label: 'Blur radius',
            value: params.sketchBlur.toDouble(),
            min: 1,
            max: 20,
            divisions: 19,
            onChanged: (v) => onChanged(params.copyWith(sketchBlur: v.round())),
          ),
        ];
      case FilterId.ghosting:
        return [
          _slider(
            context,
            label: 'Frame count N',
            value: params.ghostFrameCount.toDouble(),
            min: 2,
            max: 12,
            divisions: 10,
            onChanged: (v) =>
                onChanged(params.copyWith(ghostFrameCount: v.round())),
          ),
        ];
      case FilterId.masking:
        return [
          _slider(
            context,
            label: 'Mask radius X',
            value: params.maskRadiusX,
            min: 0.1,
            max: 0.6,
            onChanged: (v) => onChanged(params.copyWith(maskRadiusX: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Invert mask region'),
            value: params.invertMask,
            onChanged: (v) => onChanged(params.copyWith(invertMask: v)),
          ),
        ];
      default:
        return [
          Text(
            'No adjustable parameters — pure point/spatial transform.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ];
    }
  }

  Widget _slider(
    BuildContext context, {
    required String label,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2)),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
