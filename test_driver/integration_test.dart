import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final Directory output = Directory('screenshots');
  if (!output.existsSync()) {
    output.createSync(recursive: true);
  }
  await integrationDriver(
    onScreenshot:
        (
          String name,
          List<int> bytes, [
          Map<String, Object?>? args,
        ]) async {
          final File file = File('screenshots/$name.png');
          file.writeAsBytesSync(bytes);
          return true;
        },
  );
}
