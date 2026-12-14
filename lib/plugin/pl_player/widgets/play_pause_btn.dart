import 'dart:async';

import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

class PlayOrPauseButton extends StatefulWidget {
  final PlPlayerController plPlayerController;

  const PlayOrPauseButton({
    super.key,
    required this.plPlayerController,
  });

  @override
  PlayOrPauseButtonState createState() => PlayOrPauseButtonState();
}

class PlayOrPauseButtonState extends State<PlayOrPauseButton> {
  late final StreamSubscription<bool> subscription;
  late Player player;
  late bool _isPlaying;

  @override
  void initState() {
    super.initState();
    player = widget.plPlayerController.videoPlayerController!;
    _isPlaying = player.state.playing;
    subscription = player.stream.playing.listen((playing) {
      if (mounted && _isPlaying != playing) {
        setState(() => _isPlaying = playing);
      }
    });
  }

  @override
  void dispose() {
    subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 30,
      child: Tooltip(
        message: _isPlaying ? '暂停' : '播放',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.plPlayerController.onDoubleTapCenter,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: Tween<double>(begin: 0.82, end: 1.0).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                _isPlaying ? LucideIcons.pause : LucideIcons.play,
                key: ValueKey(_isPlaying),
                semanticLabel: _isPlaying ? '暂停' : '播放',
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
