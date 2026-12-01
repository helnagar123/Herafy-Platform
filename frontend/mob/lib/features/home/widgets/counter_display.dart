import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';

/// Local widget presenting the current home counter value.
class CounterDisplay extends StatelessWidget {
  /// Creates a [CounterDisplay].
  const CounterDisplay({
    super.key,
    required this.counter,
  });

  /// Current counter value to render.
  final int counter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'You have pushed the button this many times:',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '$counter',
            style: context.textTheme.headlineMedium,
          ),
        ],
      ),
    );
  }
}
