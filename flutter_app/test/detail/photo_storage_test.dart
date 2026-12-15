import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:temu_kos/utils/photo_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'foto disalin persisten dan pembersihan hanya milik folder aplikasi',
    () async {
      final root = await Directory.systemTemp.createTemp('koswata-photo-');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'getApplicationDocumentsDirectory') return root.path;
        throw MissingPluginException();
      });
      try {
        final docs = await getApplicationDocumentsDirectory();
        expect(
          docs.absolute.path,
          root.absolute.path,
          reason: 'Tes tidak boleh menulis ke dokumen pengguna asli.',
        );
        final source = File(p.join(root.path, 'source.jpg'));
        await source.writeAsBytes([1, 2, 3, 4]);
        final saved = await PhotoStorage.save(source.path);
        expect(p.isWithin(p.join(root.path, 'kos_photos'), saved), true);
        expect(await File(saved).readAsBytes(), [1, 2, 3, 4]);
        expect(await source.exists(), true);
        await PhotoStorage.deleteIfOwned(source.path);
        expect(await source.exists(), true);
        await PhotoStorage.deleteIfOwned('asset:teduh');
        await PhotoStorage.deleteIfOwned(saved);
        expect(await File(saved).exists(), false);
      } finally {
        messenger.setMockMethodCallHandler(channel, null);
        final target = await root.resolveSymbolicLinks();
        final temp = await Directory.systemTemp.resolveSymbolicLinks();
        if (!p.isWithin(temp, target) ||
            !p.basename(target).startsWith('koswata-photo-')) {
          throw StateError('Folder fixture di luar temp.');
        }
        await root.delete(recursive: true);
      }
    },
  );
}
