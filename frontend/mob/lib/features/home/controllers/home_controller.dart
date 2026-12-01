import 'package:flutter/foundation.dart';

import 'package:flutter_application_1/core/services/logger_service.dart';
import 'package:flutter_application_1/features/home/models/home_state.dart';

/// State controller for the Home feature using [ChangeNotifier].
class HomeController extends ChangeNotifier {
  /// Creates a [HomeController] with an optional initial [HomeState].
  HomeController({HomeState initialState = const HomeState()})
    : _state = initialState;

  HomeState _state;

  /// Current immutable state of the home feature.
  HomeState get state => _state;

  /// Convenience getter for the current counter value.
  int get counter => _state.counter;

  /// Increments the counter by one and notifies listeners.
  void increment() {
    _state = _state.copyWith(counter: _state.counter + 1);
    LoggerService.info('Counter incremented to ${_state.counter}', tag: 'HOME');
    notifyListeners();
  }

  /// Resets the counter back to zero and notifies listeners.
  void reset() {
    if (_state.counter == 0) return;
    _state = _state.copyWith(counter: 0);
    LoggerService.info('Counter reset', tag: 'HOME');
    notifyListeners();
  }
}
