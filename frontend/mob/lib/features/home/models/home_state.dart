/// Immutable state model for the Home feature.
class HomeState {
  /// Creates a [HomeState].
  const HomeState({this.counter = 0});

  /// Creates a [HomeState] from a JSON map.
  factory HomeState.fromJson(Map<String, dynamic> json) {
    return HomeState(
      counter: (json['counter'] as num?)?.toInt() ?? 0,
    );
  }

  /// Current counter value displayed on the home screen.
  final int counter;

  /// Returns a copy of this state with updated fields.
  HomeState copyWith({int? counter}) {
    return HomeState(
      counter: counter ?? this.counter,
    );
  }

  /// Serializes this state to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'counter': counter,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeState && other.counter == counter;
  }

  @override
  int get hashCode => counter.hashCode;

  @override
  String toString() => 'HomeState(counter: $counter)';
}
