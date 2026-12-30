/*
 * Nova Launcher screensaver photo cache.
 * Photos are fetched once on first launch, stored in app-private storage and reused offline.
 * Licensed under the GNU General Public License, version 3 or later.
 */

import 'dart:io';
import 'dart:typed_data';

import 'package:flauncher/app_log.dart';
import 'package:flauncher/picsum_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class NovaScreensaverService extends ChangeNotifier {
  static const _photoCount = 4;
  final PicsumService _picsumService;
  final List<Uint8List> _photos = [];
  bool _disposed = false;

  NovaScreensaverService(this._picsumService) {
    _loadAndCachePhotos();
  }

  List<Uint8List> get photos => List.unmodifiable(_photos);

  Future<void> _loadAndCachePhotos() async {
    Directory? directory;
    try {
      final support = await getApplicationSupportDirectory();
      directory = Directory('${support.path}/nova_screensaver');
      await directory.create(recursive: true);

      final entities = await directory.list().toList();
      final files = entities
          .whereType<File>()
          .where((file) => file.path.toLowerCase().endsWith('.jpg'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

      for (final file in files) {
        try {
          final bytes = await file.readAsBytes();
          if (bytes.isNotEmpty) _photos.add(bytes);
        } catch (error) {
          AppLog.instance.log('Nova Screensaver', 'Could not read ${file.path}: $error');
        }
      }
      _notify();

      for (var index = _photos.length; index < _photoCount; index++) {
        try {
          final photo = await _picsumService.randomPhoto();
          final file = File(
            '${directory.path}/landscape_${(index + 1).toString().padLeft(2, '0')}.jpg',
          );
          await file.writeAsBytes(photo.bytes, flush: false);
          _photos.add(photo.bytes);
          _notify();
          await Future<void>.delayed(const Duration(milliseconds: 350));
        } catch (error, stackTrace) {
          AppLog.instance.log('Nova Screensaver', 'Photo download failed: $error\n$stackTrace');
          break;
        }
      }
    } catch (error, stackTrace) {
      AppLog.instance.log('Nova Screensaver', 'Photo cache could not be prepared: $error\n$stackTrace');
    }

    if (_photos.isEmpty) {
      try {
        final fallback = await rootBundle.load('assets/default_wallpaper.jpg');
        _photos.add(Uint8List.sublistView(fallback));
        _notify();
      } catch (error) {
        AppLog.instance.log('Nova Screensaver', 'Default landscape could not be loaded: $error');
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
