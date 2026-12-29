import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/messages.dart';

// Row-major order of the four-by-three illustration sheet.
const _motifs = [
  'nature',
  'pets',
  'horses',
  'unicorns',
  'fantasy',
  'music',
  'baking',
  'fashion',
  'art',
  'space',
  'dinosaurs',
  'vehicles',
];

String sceneId(String? interest) =>
    _motifs.contains(interest) ? interest! : 'nature';
String sceneAsset(String? interest) =>
    'assets/story/world_${sceneId(interest)}.webp';

String missionName(String? interest, int next) {
  final id = sceneId(interest);
  if (id == 'dinosaurs') return Messages.text('Dino_${next ~/ 5 + 1}');
  return Messages.text(switch (next) {
    < 5 => 'SceneCount_$id',
    < 10 => 'SceneWords',
    _ => 'SceneRead',
  });
}

String stageText(String? interest, int stage) {
  final id = sceneId(interest);
  if (id == 'dinosaurs') return Messages.text('Dino_${7 + stage}');
  return Messages.text(
    'SceneStory_$id',
    channel: MessageChannel.instruction,
  ).split('|')[stage];
}

// Mix the scene toward warm paper, without muting text or controls.
const paperTone = ColorFilter.matrix([
  .585,
  .235,
  .025,
  0,
  42,
  .080,
  .725,
  .025,
  0,
  40,
  .080,
  .235,
  .485,
  0,
  36,
  0,
  0,
  0,
  1,
  0,
]);

class ScenePicture extends StatelessWidget {
  const ScenePicture(this.interest, {this.preview = false, super.key});
  final String? interest;
  final bool preview;
  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: paperTone,
    child: Image.asset(
      sceneAsset(interest),
      fit: preview ? BoxFit.cover : BoxFit.fill,
      alignment: Alignment.topCenter,
      cacheWidth: preview ? 460 : null,
      excludeFromSemantics: true,
    ),
  );
}

class StoryPicture extends StatelessWidget {
  const StoryPicture(this.id, this.stage, {super.key});
  final String id;
  final int stage;
  @override
  Widget build(BuildContext context) {
    final i = _motifs.indexOf(sceneId(id));
    return AspectRatio(
      aspectRatio: 1,
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: FractionallySizedBox(
                widthFactor: 4.15,
                heightFactor: 3.1125,
                alignment: Alignment(
                  (i % 4 * 2 - 3) * 1.0375 / 3.15,
                  (i ~/ 4 - 1) * 2.075 / 2.1125,
                ),
                child: ColorFiltered(
                  colorFilter: paperTone,
                  child: Image.asset(
                    'assets/story/world_rewards.webp',
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
            CustomPaint(painter: _Reveal(stage)),
          ],
        ),
      ),
    );
  }
}

class _Reveal extends CustomPainter {
  const _Reveal(this.stage);
  final int stage;
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final step = math.pi / 3;
    final veil = Paint()..color = const Color(0x9ffff6dc);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .009
      ..color = const Color(0xfffff1cc);
    for (int i = stage + 1; i < 6; i++) {
      final start = -math.pi / 2 + i * step;
      canvas.drawArc(bounds, start, step, true, veil);
      canvas.drawArc(bounds, start, step, true, rim);
    }
    rim.strokeWidth = size.width * .05;
    canvas.drawOval(bounds, rim);
  }

  @override
  bool shouldRepaint(_Reveal old) => old.stage != stage;
}

class CountingGroup extends StatelessWidget {
  const CountingGroup(this.id, {this.subtract = false, super.key});
  final bool subtract;
  final String id;
  @override
  Widget build(BuildContext context) {
    final icon = switch (id) {
      'dinosaurs' => Icons.pets,
      'nature' => Icons.eco,
      'pets' => Icons.pets,
      'horses' => Icons.favorite,
      'baking' => Icons.cake,
      'fashion' => Icons.radio_button_checked,
      'art' => Icons.brush,
      'music' => Icons.music_note,
      'vehicles' => Icons.settings,
      _ => Icons.star_rounded,
    };
    final colors = Theme.of(context).colorScheme;
    Widget group(int count, bool removed) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                size: 62,
                color: removed ? colors.outline : colors.primary,
              ),
              if (removed) Icon(Icons.close, size: 72, color: colors.error),
            ],
          ),
      ],
    );
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            group(2, subtract),
            const SizedBox(width: 48),
            group(3, false),
          ],
        ),
      ),
    );
  }
}
