/*
 * Nova Launcher ambient screensaver.
 * Licensed under the GNU General Public License, version 3 or later.
 */

import 'dart:async';

import 'package:flauncher/providers/screensaver_service.dart';
import 'package:flauncher/widgets/time_widget.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class NovaScreensaverView extends StatefulWidget {
  final VoidCallback onWake;

  const NovaScreensaverView({super.key, required this.onWake});

  @override
  State<NovaScreensaverView> createState() => _NovaScreensaverViewState();
}

class _NovaScreensaverViewState extends State<NovaScreensaverView> {
  Timer? _rotationTimer;
  int _photoIndex = 0;

  @override
  void initState() {
    super.initState();
    _rotationTimer = Timer.periodic(const Duration(seconds: 22), (_) {
      if (mounted) setState(() => _photoIndex++);
    });
  }

  @override
  void dispose() {
    _rotationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    autofocus: true,
    onKeyEvent: (_, event) {
      if (event is KeyDownEvent) {
        widget.onWake();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onWake,
      child: Consumer<NovaScreensaverService>(
        builder: (context, service, _) {
          final photos = service.photos;
          final child = photos.isEmpty
              ? Container(
                  key: const ValueKey('nova-screensaver-fallback'),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0A2B50), Color(0xFF020912)],
                    ),
                  ),
                )
              : Image.memory(
                  photos[_photoIndex % photos.length],
                  key: ValueKey('nova-screensaver-${_photoIndex % photos.length}'),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  width: double.infinity,
                  height: double.infinity,
                );

          return Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 1100),
                switchInCurve: Curves.easeInOut,
                switchOutCurve: Curves.easeInOut,
                child: child,
              ),
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Color(0x11000000),
                        Color(0xB8000000),
                      ],
                      stops: [0.45, 0.72, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 34,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0x88305070),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
                    ),
                    child: const TimeWidget(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
