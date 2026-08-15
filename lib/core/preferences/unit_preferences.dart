import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents the unit system used for weather data.
///
/// - [metric]  → temperature in °C, wind in km/h, precipitation in mm
/// - [us]      → temperature in °F, wind in mph, precipitation in inches
enum UnitGroup { metric, us }

extension UnitGroupX on UnitGroup {
  /// The query-string value sent to the Visual Crossing API.
  String get queryValue => name; // 'metric' or 'us'

  /// Human-readable degree symbol / unit label.
  String get degreeSymbol => this == UnitGroup.metric ? '°C' : '°F';

  /// Human-readable wind-speed unit.
  String get windUnit => this == UnitGroup.metric ? 'km/h' : 'mph';

  /// Human-readable precipitation unit.
  String get precipUnit => this == UnitGroup.metric ? 'mm' : 'in';

  /// Label shown on the toggle button (the unit you will switch TO).
  String get toggleLabel => this == UnitGroup.metric ? '°F' : '°C';
}

/// Global provider for the user-selected unit system.
/// Defaults to [UnitGroup.metric].
final unitGroupProvider = StateProvider<UnitGroup>((ref) => UnitGroup.metric);
