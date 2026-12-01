import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/features/home/controllers/home_controller.dart';
import 'package:flutter_application_1/features/home/widgets/counter_display.dart';

/// Main Home screen following the Feature-Based Architecture pattern.
class HomeScreen extends StatefulWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({
    super.key,
    this.title = AppConstants.appName,
    this.controller,
  });

  /// Title rendered in the app bar.
  final String title;

  /// Optional externally managed [HomeController] (useful for testing).
  final HomeController? controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? HomeController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [
              if (_controller.counter > 0)
                IconButton(
                  onPressed: _controller.reset,
                  tooltip: 'Reset',
                  icon: const Icon(Icons.refresh),
                ),
            ],
          ),
          body: Center(
            child: CounterDisplay(counter: _controller.counter),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _controller.increment,
            tooltip: 'Increment',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
