import 'lesson_scene.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../controller/app_controller.dart';
import '../model/app_text.dart';
import '../model/companion_identity.dart';
import '../model/dino.dart';
import '../model/learner_profile.dart';
import '../model/messages.dart';

import 'adventure_art.dart';
import 'companion_panel.dart';
import 'companion_portrait.dart';
import 'learning_session_routes.dart';
import 'read_aloud.dart';
import 'round_strings.dart';

String _label(int i) => Messages.text('Dino_$i');

// Frame the original artwork independently from its sample UI and names.
Widget _art(String sheet, int x, int y, int w, int h, {Key? key}) {
  final atlas = sheet == 'dino';
  return AspectRatio(
    key: key,
    aspectRatio: w / h,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: w.toDouble(),
          height: h.toDouble(),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: -x.toDouble(),
                top: -y.toDouble(),
                width: atlas ? 1536 : 1448,
                height: atlas ? 1024 : 1086,
                child: Image.asset(
                  'assets/story/$sheet.png',
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget pathStage(String? interest, int i) => sceneId(interest) == 'dinosaurs'
    ? _dinoStage(i)
    : StoryPicture(sceneId(interest), i, key: ValueKey((interest, i)));
Widget _dinoStage(int i) => _art(
  'dino',
  512 * (i % 3) + 5,
  512 * (i ~/ 3) + 5,
  502,
  502,
  key: ValueKey(i),
);

void startDino(
  BuildContext context,
  AppController app,
  LearnerProfile profile,
  int? task,
) {
  Navigator.of(context).push(
    LearningPageRoute<void>(
      profile: profile,
      builder: (_) => DinoPath(app, profile.id, task),
    ),
  );
}

class DinoProgress extends StatelessWidget {
  const DinoProgress(this.app, this.profile, {super.key});
  final AppController app;
  final LearnerProfile profile;
  @override
  Widget build(BuildContext context) {
    final d = app.dinoFor(profile.id);
    final interest = app.worldFor(profile.id).interest;
    return Row(
      children: [
        SizedBox.square(
          dimension: 86,
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 500),
            child: pathStage(interest, d.stage),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stageText(interest, d.stage),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              LinearProgressIndicator(
                value: d.steps / 15,
                minHeight: 7,
                borderRadius: BorderRadius.circular(6),
              ),
              TextButton.icon(
                icon: const Icon(Icons.auto_stories),
                onPressed: () => startDino(context, app, profile, null),
                label: Text(_label(13)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DinoPath extends StatefulWidget {
  const DinoPath(this.app, this.id, this.initial, {super.key});
  final int? initial;
  final AppController app;
  final String id;
  @override
  State<DinoPath> createState() => _DinoPathState();
}

class _DinoPathState extends State<DinoPath> {
  late int? task = widget.initial;
  int? frame;
  @override
  void initState() {
    super.initState();
    if (widget.initial == null) {
      frame = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            d.stage > 0 &&
            !MediaQuery.disableAnimationsOf(context) &&
            !widget.app.preferencesFor(widget.id).reduceMotion) {
          replay();
        }
      });
    }
  }

  bool tip = false,
      busy = false,
      success = false,
      failed = false,
      paused = false;
  Timer? timer;
  final scroll = ScrollController();
  @override
  void dispose() {
    timer?.cancel();
    scroll.dispose();
    super.dispose();
  }

  Dino get d => widget.app.dinoFor(widget.id);
  void replay() {
    timer?.cancel();
    setState(() => frame = 0);
    timer = Timer.periodic(const Duration(seconds: 4), (t) {
      if (t.tick >= d.stage) t.cancel();
      if (mounted) setState(() => frame = t.tick);
    });
  }

  Future<void> answer(int choice) async {
    final i = task!;
    if (choice != Dino.answers[i]) {
      setState(() => tip = true);
      return;
    }
    setState(() => busy = true);
    final before = d.stage;
    try {
      await widget.app.finishDino(widget.id, i);
      if (!mounted) return;
      setState(() {
        success = true;
        frame = before;
        busy = false;
      });
      if (scroll.hasClients) scroll.jumpTo(0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && success) setState(() => frame = d.stage);
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = widget.app.preferencesFor(widget.id);
    final still = prefs.reduceMotion || MediaQuery.disableAnimationsOf(context);
    final animal =
        widget.app.companionFor(widget.id)?.animal ?? CompanionAnimal.fox;

    final title = Theme.of(context).textTheme.headlineSmall;
    Widget picture(Widget image, double width) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: image,
      ),
    );
    Widget action(String label, VoidCallback? click) => FilledButton(
      onPressed: click,
      child: Text(label, textAlign: TextAlign.center),
    );
    final current = frame ?? d.stage;
    final id = sceneId(widget.app.worldFor(widget.id).interest);
    final dinos = id == 'dinosaurs';
    final q = task == null
        ? const <String>[]
        : Messages.text(
            dinos ? 'DinoTask_$task' : 'SceneTask_${id}_$task',
            channel: MessageChannel.instruction,
          ).split('|');
    void pause() {
      LearningPageRoute.setPaused(context, !paused);
      setState(() => paused = !paused);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(dinos ? _label(0) : RoundStrings.themes[id]!),
        actions: [
          IconButton(
            tooltip: _label(paused ? 16 : 15),
            onPressed: pause,
            icon: Icon(paused ? Icons.play_arrow : Icons.pause),
          ),
        ],
      ),
      body: LessonScene(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1300),
            child: LessonFrame(
              width: 680,
              guide: task == null || success || paused
                  ? null
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextButton.icon(
                          onPressed: () => setState(() => tip = !tip),
                          icon: prefs.showCompanion
                              ? CompanionPortrait(
                                  animal,
                                  size: MediaQuery.sizeOf(context).width >= 790
                                      ? 100
                                      : 54,
                                  animate:
                                      !still &&
                                      !widget.app.worldFor(widget.id).quiet,
                                  reaction: (task, tip),
                                )
                              : const Icon(Icons.lightbulb_outline),
                          label: Text(_label(4)),
                        ),
                        if (tip) ...[
                          Text(
                            q.last,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          ReadAloud(q.last, compact: true, autoStart: true),
                        ],
                      ],
                    ),
              lesson: ListView(
                shrinkWrap: true,
                controller: scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  if (paused)
                    action(_label(16), pause)
                  else if (success || task == null && frame != null) ...[
                    Text(
                      success ? _label(14) : _label(13),
                      style: title,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    picture(
                      AnimatedSwitcher(
                        duration: still
                            ? Duration.zero
                            : const Duration(milliseconds: 550),
                        child: pathStage(id, current),
                      ),
                      340,
                    ),
                    Text(
                      stageText(id, current),
                      style: title,
                      textAlign: TextAlign.center,
                    ),
                    LinearProgressIndicator(value: d.steps / 15),
                    if (!success && still && current < d.stage)
                      action(
                        _label(5),
                        () => setState(() => frame = current + 1),
                      ),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(_label(6)),
                    ),
                  ] else ...[
                    Text(q.first, style: title, textAlign: TextAlign.center),
                    Center(child: ReadAloud(q.first, compact: true)),
                    if (task! < 5)
                      dinos
                          ? picture(_art('4', 126, 230, 1188, 372), 600)
                          : CountingGroup(id),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        for (int j = 0; j < 3; j++)
                          FilledButton.tonal(
                            onPressed: busy ? null : () => answer(j),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                q[j + 1],
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (failed) Text(AppText.draftError),
                    OutlinedButton(
                      onPressed: busy ? null : () => Navigator.pop(context),
                      child: Text(_label(6)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
