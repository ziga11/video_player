import 'package:flutter/material.dart';

class GlobalObserver extends StatefulWidget {
  const GlobalObserver({super.key, required this.child});

  final Widget child;

  @override
  State<GlobalObserver> createState() => _GlobalObserverState();
}

class _GlobalObserverState extends State<GlobalObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
        // The app is minimized or the screen is locked
        print("App is in Background/Paused");
        // Trigger your just_audio logic here: player.play();
        break;
      case AppLifecycleState.resumed:
        // The app is back in view
        print("App is Resumed");
        break;
      case AppLifecycleState.inactive:
        // Transitions (like pulling down the notification shade)
        break;
      case AppLifecycleState.detached:
        // App is still hosted but detached from any host view
        break;
      case AppLifecycleState.hidden:
        // App is fully hidden (available in newer Flutter versions)
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
