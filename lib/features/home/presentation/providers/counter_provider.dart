import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'counter_provider.g.dart';

/// Counter provider using modern Riverpod 2.x pattern
/// This is an example of synchronous state management with Notifier
@riverpod
class Counter extends _$Counter {
  @override
  int build() => 0;

  /// Increment the counter
  void increment() => state++;

  /// Decrement the counter
  void decrement() {
    if (state > 0) state--;
  }

  /// Reset the counter to initial value
  void reset() => state = 0;

  /// Set counter to specific value
  void setValue(int value) => state = value;
}
