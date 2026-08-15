import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../views/weather/weather_screen.dart' show kDefaultGradient;

// ── State ─────────────────────────────────────────────────────────────────────

/// Holds all ephemeral UI state for WeatherScreen — previously tracked via
/// multiple setState fields.
class WeatherScreenState {
  const WeatherScreenState({
    this.validationMessage = '',
    this.currentGradient = kDefaultGradient,
    this.currentQuery = '',
    this.currentAddress = '',
  });

  final String validationMessage;
  final LinearGradient currentGradient;

  /// The search query that was last sent to the weather API.
  final String currentQuery;

  /// The human-readable resolved address returned by the API.
  final String currentAddress;

  WeatherScreenState copyWith({
    String? validationMessage,
    LinearGradient? currentGradient,
    String? currentQuery,
    String? currentAddress,
  }) {
    return WeatherScreenState(
      validationMessage: validationMessage ?? this.validationMessage,
      currentGradient: currentGradient ?? this.currentGradient,
      currentQuery: currentQuery ?? this.currentQuery,
      currentAddress: currentAddress ?? this.currentAddress,
    );
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class WeatherScreenNotifier extends Notifier<WeatherScreenState> {
  @override
  WeatherScreenState build() => const WeatherScreenState();

  void setValidationMessage(String msg) =>
      state = state.copyWith(validationMessage: msg);

  void setGradient(LinearGradient g) =>
      state = state.copyWith(currentGradient: g);

  void setQuery(String q) => state = state.copyWith(currentQuery: q);

  void setAddress(String a) => state = state.copyWith(currentAddress: a);

  /// Convenience: clear validation error and set new query in one shot.
  void clearValidationAndSetQuery(String q) =>
      state = state.copyWith(validationMessage: '', currentQuery: q);

  /// Convenience: update both resolved address and, when no query has been
  /// typed yet, auto-populate the query from the resolved location.
  void applyResolvedAddress({
    required String resolvedAddress,
    required String address,
  }) {
    state = state.copyWith(
      currentAddress: resolvedAddress,
      currentQuery: state.currentQuery.isEmpty
          ? (address.isNotEmpty ? address : resolvedAddress)
          : state.currentQuery,
    );
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final weatherScreenProvider =
    NotifierProvider<WeatherScreenNotifier, WeatherScreenState>(
      WeatherScreenNotifier.new,
    );
