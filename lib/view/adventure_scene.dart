import 'package:flutter/material.dart';

import '../model/messages.dart';

import 'adventure_art.dart';
import 'round_strings.dart';
import 'world_text.dart';

Future<String?> chooseScene(
  BuildContext context,
  String? current, {
  Set<String> completed = const {},
  Set<String> subjects = const {},
}) => showDialog<String>(
  context: context,
  builder: (ctx) => Dialog(
    insetPadding: const EdgeInsets.all(12),
    child: SizedBox(
      width: 820,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    WorldText.interest,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                ),
                const CloseButton(),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: LayoutBuilder(
                builder: (context, box) {
                  final cols =
                      (box.maxWidth /
                              MediaQuery.textScalerOf(context).scale(165))
                          .floor()
                          .clamp(1, 3);
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (completed.isNotEmpty || subjects.isNotEmpty)
                        SizedBox(
                          width: box.maxWidth,
                          child: Text(Messages.text('Trail_newWorld')),
                        ),
                      for (final entry in RoundStrings.themes.entries)
                        SizedBox(
                          width: (box.maxWidth - 8 * (cols - 1)) / cols,
                          child: Material(
                            color: Theme.of(ctx)
                                .colorScheme
                                .surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(18),
                            clipBehavior: Clip.antiAlias,
                            child: Semantics(
                              button: true,
                              selected: entry.key == current,
                              child: InkWell(
                                onTap: () => Navigator.pop(ctx, entry.key),
                                child: Column(
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 2,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          ScenePicture(
                                            entry.key,
                                            preview: true,
                                          ),
                                          Center(
                                            child: StoryPicture(entry.key, 5),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (entry.key == current)
                                            const Icon(
                                              Icons.check_circle,
                                              size: 20,
                                            ),
                                          Flexible(
                                            child: Text(
                                              entry.value,
                                              textAlign: TextAlign.center,
                                              style: Theme.of(ctx)
                                                  .textTheme
                                                  .titleSmall,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (completed.contains(entry.key) ||
                                        subjects.contains(entry.key))
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: Text(
                                          [
                                            if (completed.contains(entry.key))
                                              "✓ ${Messages.text('Trail_path')}",
                                            if (subjects.contains(entry.key))
                                              "✓ ${Messages.text('Explore_path')}",
                                          ].join(' · '),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: Text(WorldText.neutral),
          ),
        ],
      ),
    ),
  ),
);

abstract final class StationInk {
  static const green = Color(0xff395d4b);
  static const blue = Color(0xff3d5768);
  static const red = Color(0xff794833);
}

Widget stationSign(
  BuildContext context,
  String label,
  IconData icon,
  Color ink,
  VoidCallback go, {
  bool filled = false,
  Key? key,
}) => ElevatedButton.icon(
  key: key,
  style: ElevatedButton.styleFrom(
    elevation: 4,
    shadowColor: const Color(0xff3e281b),
    foregroundColor: filled ? Colors.white : ink,
    backgroundColor: filled ? ink : const Color(0xfffff7df),
    side: const BorderSide(color: Color(0xffffdea1), width: 2),
    textStyle: Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w800, fontSize: 16),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    minimumSize: const Size(48, 50),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  onPressed: go,
  icon: Icon(icon, size: 22),
  label: Text(label, textAlign: TextAlign.center),
);

typedef Destination = (int, String, VoidCallback);

class AdventureScene extends StatelessWidget {
  const AdventureScene({
    required this.interest,
    required this.stations,
    this.resume,
    required this.story,
    required this.task,
    required this.stage,
    required this.steps,
    required this.next,
    super.key,
  });
  final String? interest;
  final List<Destination> stations;
  final String? resume;
  final VoidCallback story, task;
  final int steps, next;
  final Widget? stage;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      final wide = width >= MediaQuery.textScalerOf(context).scale(760);
      final height = wide && box.hasBoundedHeight
          ? box.maxHeight
          : wide
          ? (MediaQuery.sizeOf(context).height - 142).clamp(
              width * .57,
              width * .66,
            )
          : width * .625;
      Widget action(int i, IconData icon, Color ink, {bool filled = false}) =>
          stationSign(
            context,
            stations[i].$2,
            stations[i].$2 == resume ? Icons.play_arrow : icon,
            ink,
            stations[i].$3,
            key: stations[i].$2 == resume
                ? const ValueKey('resume-lesson')
                : null,
            filled: filled,
          );
      Widget group(bool math) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          math
              ? action(
                  0,
                  Icons.calculate_rounded,
                  StationInk.green,
                  filled: true,
                )
              : action(
                  3,
                  Icons.menu_book_rounded,
                  StationInk.blue,
                  filled: true,
                ),
          const SizedBox(height: 6),
          math
              ? action(1, Icons.grid_view_rounded, StationInk.green)
              : action(2, Icons.abc_rounded, StationInk.blue),
        ],
      );
      final mission = stationSign(
        context,
        missionName(interest, next),
        Icons.touch_app_rounded,
        StationInk.red,
        task,
        filled: true,
      );
      final history = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          stationSign(
            context,
            Messages.text('Dino_13'),
            Icons.auto_stories,
            StationInk.red,
            story,
          ),
          SizedBox(
            width: 144,
            child: LinearProgressIndicator(
              value: steps / 15,
              minHeight: 7,
              color: StationInk.green,
              backgroundColor: const Color(0xffffe8bb),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      );
      Widget spot(double x, double y, double w, double h, VoidCallback go) =>
          Positioned(
            left: x * width,
            top: y * height,
            width: w * width,
            height: h * height,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                excludeFromSemantics: true,
                behavior: HitTestBehavior.opaque,
                onTap: go,
              ),
            ),
          );
      final panel = (width * .31).clamp(
        214.0,
        MediaQuery.textScalerOf(context).scale(300),
      );
      return Column(
        children: [
          SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ScenePicture(interest),
                if (Theme.of(context).brightness == Brightness.dark)
                  const ColoredBox(color: Color(0x44000000)),
                if (stage != null)
                  Positioned(
                    left: width * .326,
                    top: height * .507,
                    width: width * .348,
                    height: height * .384,
                    child: Center(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black38,
                              offset: Offset(1, 4),
                              blurRadius: 9,
                            ),
                          ],
                        ),
                        child: ClipOval(child: stage),
                      ),
                    ),
                  ),
                spot(.03, .095, .31, .43, stations[0].$3),
                spot(.66, .09, .31, .44, stations[3].$3),
                if (stations.length > 4)
                  spot(.39, .10, .22, .24, stations[4].$3),
                spot(.35, .54, .30, .34, story),
                if (wide) ...[
                  Positioned(
                    left: width * .19 - panel / 2,
                    top: height * .46,
                    width: panel,
                    child: group(true),
                  ),
                  Positioned(
                    right: width * .19 - panel / 2,
                    top: height * .46,
                    width: panel,
                    child: group(false),
                  ),
                  if (stations.length > 4)
                    Positioned(
                      top: height * .31,
                      left: width * .34,
                      right: width * .34,
                      child: Center(
                        child: action(4, Icons.explore, StationInk.red),
                      ),
                    ),
                  Positioned(
                    bottom: 6,
                    left: width * .32,
                    right: width * .32,
                    child: history,
                  ),
                  Positioned(
                    bottom: 6,
                    left: width * (next < 5 ? .19 : .81) - panel / 2,
                    width: panel,
                    child: Center(child: mission),
                  ),
                ],
              ],
            ),
          ),
          if (!wide)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (width >= MediaQuery.textScalerOf(context).scale(440))
                    Row(
                      children: [
                        Expanded(child: group(true)),
                        const SizedBox(width: 10),
                        Expanded(child: group(false)),
                      ],
                    )
                  else ...[
                    group(true),
                    const SizedBox(height: 10),
                    group(false),
                  ],
                  const SizedBox(height: 10),
                  if (stations.length > 4)
                    action(4, Icons.explore, StationInk.red),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [mission, history],
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
