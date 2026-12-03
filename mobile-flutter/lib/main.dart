import 'package:beninconnect/app/app.dart';
import 'package:beninconnect/app/bootstrap.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  final container = await bootstrap();
  runApp(UncontrolledProviderScope(container: container, child: const BeninConnectApp()));
}
