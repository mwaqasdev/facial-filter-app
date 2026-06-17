import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/models/filter_type.dart';

class FilterStackItem {
  const FilterStackItem({
    required this.id,
    this.params = const FilterParams(),
    this.enabled = true,
  });

  final FilterId id;
  final FilterParams params;
  final bool enabled;

  FilterStackItem copyWith({
    FilterId? id,
    FilterParams? params,
    bool? enabled,
  }) {
    return FilterStackItem(
      id: id ?? this.id,
      params: params ?? this.params,
      enabled: enabled ?? this.enabled,
    );
  }

  String get label => id.label;
}
