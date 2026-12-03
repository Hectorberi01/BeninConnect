import 'package:beninconnect/features/splash/presentation/pages/splash/logic/splash_controller.dart';
import 'package:beninconnect/features/splash/presentation/pages/splash/widgets/splash_brand.dart';
import 'package:beninconnect/features/splash/presentation/pages/splash/widgets/splash_version_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Écran de démarrage.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(splashControllerProvider.notifier).start(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Garde le controller en vie jusqu'à la fin du démarrage.
    ref.watch(splashControllerProvider);
    return const Scaffold(
      backgroundColor: Color(0xFF087F5B),
      body: Stack(
        children: [
          Center(
            child: Padding(padding: EdgeInsets.all(24), child: SplashBrand()),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 48,
            child: Center(child: SplashVersionLabel()),
          ),
        ],
      ),
    );
  }
}
