import 'package:flutter/material.dart';

import '../controller/app_controller.dart';
import '../model/app_text.dart';
import '../model/companion_identity.dart';
import '../model/learner_profile.dart';
import '../model/messages.dart';

import 'adventure_art.dart';
import 'adventure_scene.dart';
import 'companion_editor.dart';
import 'companion_portrait.dart';
import 'companion_text.dart';
import 'dino_path.dart';
import 'learning_world_page.dart';
import 'read_aloud.dart';
import 'round_strings.dart';
import 'rounds.dart';
import 'storybook.dart';
import 'workshops.dart';
import 'world_text.dart';

enum _DisplayAction {
  system(ThemeMode.system),
  light(ThemeMode.light),
  dark(ThemeMode.dark),
  text(null);

  const _DisplayAction(this.mode);

  final ThemeMode? mode;
}

class HomePage extends StatelessWidget {
  const HomePage({
    required this.controller,
    required this.openWorkshop,
    this.openInstructions,

    required this.openRound,
    this.themeMode = ThemeMode.system,
    this.onTheme,
    this.openTextDisplay,
    required this.openGuardian,
    super.key,
  });

  final AppController controller;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onTheme;
  final VoidCallback? openTextDisplay;
  final void Function(WorkshopKind kind, LearnerProfile profile) openWorkshop;
  final VoidCallback openGuardian;
  final ValueChanged<LearnerProfile>? openInstructions;

  final void Function(RoundKind, LearnerProfile) openRound;

  Future<void> _addProfile(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _ProfileDialog(controller),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final profile = controller.selected;
      final theme = Theme.of(context);
      final forest =
          !MediaQuery.highContrastOf(context) &&
          !(profile != null && controller.worldFor(profile.id).quiet);
      final landscape =
          forest && profile != null && controller.canPersonalizeCompanion;
      final surface = theme.colorScheme.surface;
      return Stack(
        fit: StackFit.expand,
        children: [
          if (forest && !landscape)
            Image.asset(
              'assets/story/clearing.png',
              fit: BoxFit.cover,
              alignment: const Alignment(.55, 0),
              excludeFromSemantics: true,
            ),
          if (forest && !landscape && theme.brightness == Brightness.dark)
            const ColoredBox(color: Color(0x88000000)),
          Scaffold(
            backgroundColor: forest && !landscape
                ? Colors.transparent
                : surface,
            appBar: AppBar(
              backgroundColor: surface.withValues(alpha: forest ? .88 : 1),
              title: Text(AppText.name),
              actions: [
                if (openTextDisplay != null)
                  IconButton(
                    tooltip: AppText.textDisplayMenu,
                    onPressed: openTextDisplay,
                    icon: const Icon(Icons.accessibility_new_rounded),
                  ),
                if (onTheme != null)
                  PopupMenuButton<_DisplayAction>(
                    tooltip: AppText.display,
                    icon: const Icon(Icons.brightness_6_outlined),
                    initialValue: _DisplayAction.values.firstWhere(
                      (action) => action.mode == themeMode,
                    ),
                    onSelected: (action) {
                      if (action.mode case final mode?) {
                        onTheme?.call(mode);
                      } else {
                        openTextDisplay?.call();
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _DisplayAction.system,
                        child: Text(AppText.deviceTheme),
                      ),
                      PopupMenuItem(
                        value: _DisplayAction.light,
                        child: Text(AppText.lightTheme),
                      ),
                      PopupMenuItem(
                        value: _DisplayAction.dark,
                        child: Text(AppText.darkTheme),
                      ),
                      if (openTextDisplay != null) ...[
                        const PopupMenuDivider(),
                        PopupMenuItem(
                          value: _DisplayAction.text,
                          child: Text(AppText.textDisplayMenu),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
            body: landscape
                ? SafeArea(
                    child: ListView(
                      children: [
                        _sceneHeader(context, profile),
                        _trail(context, profile, map: true),
                        _footer(),
                      ],
                    ),
                  )
                : SafeArea(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: ListView(
                          padding: EdgeInsets.symmetric(
                            horizontal: MediaQuery.sizeOf(context).width < 500
                                ? 12
                                : 26,
                            vertical: 24,
                          ),
                          children: [
                            Material(
                              borderRadius: BorderRadius.circular(30),
                              color: surface.withValues(
                                alpha: forest ? .91 : 1,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _welcome(context, profile),
                                    if (profile == null) ...[
                                      const SizedBox(height: 18),
                                      OutlinedButton.icon(
                                        onPressed: () => _addProfile(context),
                                        icon: const Icon(Icons.person_add_alt),
                                        label: Text(AppText.addProfile),
                                      ),
                                    ] else ...[
                                      _trail(context, profile),
                                    ],
                                    _footer(),
                                  ],
                                ),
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
  );

  Widget _footer() => Column(
    children: [
      if (controller.draftFailed) Text(AppText.draftError),
      TextButton.icon(
        onPressed: openGuardian,
        icon: const Icon(Icons.lock_outline),
        label: Text(AppText.guardian),
      ),
      if (!controller.enrolled) Text(AppText.noReport),
      ExpansionTile(
        title: Text(AppText.privacyTitle),
        children: [Text(AppText.privacy)],
      ),
    ],
  );

  Future<void> _switchWorld(
    BuildContext context,
    LearnerProfile profile,
  ) async {
    final id = profile.id;
    final selected = await chooseScene(
      context,
      controller.worldFor(id).interest,
    );
    if (!context.mounted || selected == null || controller.selected?.id != id) {
      return;
    }
    final world = controller.worldFor(id);
    try {
      await controller.designWorld(
        id,
        interest: selected.isEmpty ? null : selected,
        decoration: world.decoration,
        quiet: world.quiet,
      );
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(WorldText.saveError)));
      }
    }
  }

  Widget _listen(BuildContext context) {
    if (SpeechScope.of(context) case final scope?
        when scope.grade == 1 ||
            scope.preferences.narration.startsFor(scope.grade)) {
      return ReadAloud(
        ['Listen_homeRound', 'Listen_homeWorkshop']
            .map(
              (key) => Messages.text(key, channel: MessageChannel.instruction),
            )
            .join(' '),
        compact: true,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _sceneHeader(BuildContext context, LearnerProfile profile) {
    final companion = controller.companionFor(profile.id);
    final show = controller.preferencesFor(profile.id).showCompanion;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          if (show)
            Tooltip(
              message: CompanionText.personalize,
              child: TextButton.icon(
                key: const ValueKey('companion-design'),
                onPressed: () =>
                    showCompanionEditor(context, controller, profile.id),
                icon: CompanionPortrait(
                  companion?.animal ?? CompanionAnimal.fox,
                  size: 54,
                  animate: true,
                ),
                label: companion != null
                    ? Text(CompanionText.identity(companion))
                    : const Icon(Icons.edit_outlined, size: 16),
              ),
            ),
          Text(
            Messages.text('Story_hello', values: {'name': profile.name}),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          IconButton(
            tooltip: Messages.text('Story_switch'),
            onPressed: () => _profiles(context),
            icon: const Icon(Icons.group_outlined),
          ),
          FilledButton.tonalIcon(
            onPressed: () => _switchWorld(context, profile),
            icon: const Icon(Icons.public),
            label: Text(
              RoundStrings.themes[controller.worldFor(profile.id).interest] ??
                  WorldText.interest,
            ),
          ),
          TextButton.icon(
            icon: const Icon(Icons.cottage_outlined),
            label: Text(WorldText.open),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LearningWorldPage(controller, profile.id),
              ),
            ),
          ),
          _listen(context),
        ],
      ),
    );
  }

  Widget _trail(
    BuildContext context,
    LearnerProfile profile, {
    bool map = false,
  }) {
    final interest = controller.worldFor(profile.id).interest;
    final show =
        controller.canPersonalizeCompanion &&
        !controller.worldFor(profile.id).quiet;
    final d = controller.dinoFor(profile.id);
    final next = d.nextTask;
    final stations = <(int, String, VoidCallback)>[
      (0, AppText.mathRound, () => openRound(RoundKind.math, profile)),
      (2, AppText.number, () => openWorkshop(WorkshopKind.number, profile)),
      (3, AppText.language, () => openWorkshop(WorkshopKind.language, profile)),
      (1, AppText.readingRound, () => openRound(RoundKind.reading, profile)),
      if (openInstructions != null)
        (6, AppText.instructions, () => openInstructions!(profile)),
    ];
    if (map) {
      return AdventureScene(
        interest: interest,
        stations: stations,
        stage: d.stage == 0 && interest == 'dinosaurs'
            ? null
            : pathStage(interest, d.stage),
        steps: d.steps,
        next: next,
        story: () => startDino(context, controller, profile, null),
        task: () => startDino(context, controller, profile, next),
      );
    }
    final colors = Theme.of(context).colorScheme;
    final focus = d.station.clamp(0, stations.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(AppText.home, style: Theme.of(context).textTheme.titleLarge),
            _listen(context),
          ],
        ),
        if (show) DinoProgress(controller, profile),
        const SizedBox(height: 10),
        for (final (index, (art, label, go)) in stations.indexed)
          Stack(
            children: [
              if (index != stations.length - 1)
                Positioned(
                  left: 23,
                  top: 25,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    color: colors.primary.withValues(alpha: .42),
                  ),
                ),
              if (index > 0)
                Positioned(
                  left: 23,
                  top: 0,
                  height: 26,
                  child: Container(
                    width: 4,
                    color: colors.primary.withValues(alpha: .42),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 50,
                      height: 76,
                      child: Center(
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: show && index == focus
                              ? colors.primary
                              : colors.secondaryContainer,
                          foregroundColor: show && index == focus
                              ? colors.onPrimary
                              : colors.onSecondaryContainer,
                          child: Text('${index + 1}'),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          StoryTile(art, label, go),
                          if (show && index == focus)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: FilledButton.icon(
                                onPressed: () => startDino(
                                  context,
                                  controller,
                                  profile,
                                  next,
                                ),
                                icon: const Icon(Icons.pets),
                                label: Text(missionName(interest, next)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _profiles(BuildContext context) async {
    final profiles = controller.profiles;
    final item = await showDialog<LearnerProfile>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(AppText.profiles),
        children: [
          for (final p in profiles)
            ListTile(
              leading: controller.preferencesFor(p.id).showCompanion
                  ? CompanionPortrait(
                      controller.companionFor(p.id)?.animal ??
                          CompanionAnimal.fox,
                      size: 46,
                    )
                  : const Icon(Icons.person),
              title: Text(_profileLabel(p, profiles)),
              selected: p.id == controller.selected?.id,
              onTap: () => Navigator.pop(ctx, p),
            ),
          TextButton.icon(
            icon: const Icon(Icons.person_add_alt),
            label: Text(AppText.addProfile),
            onPressed: () {
              Navigator.pop(ctx);
              _addProfile(context);
            },
          ),
        ],
      ),
    );
    if (item != null && context.mounted) controller.select(item);
  }

  Widget _welcome(BuildContext context, LearnerProfile? profile) {
    final theme = Theme.of(context);
    final enabled = profile != null && controller.canPersonalizeCompanion;
    final show = enabled && controller.preferencesFor(profile.id).showCompanion;
    final quiet = enabled && controller.worldFor(profile.id).quiet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (profile == null)
          Text(AppText.home, style: theme.textTheme.headlineSmall)
        else ...[
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              if (show)
                CompanionPortrait(
                  controller.companionFor(profile.id)?.animal ??
                      CompanionAnimal.fox,
                  size: 90,
                  animate: !quiet,
                ),
              Text(
                Messages.text('Story_hello', values: {'name': profile.name}),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.group_outlined),

                label: Text(Messages.text('Story_switch')),
                onPressed: () => _profiles(context),
              ),
            ],
          ),
          if (show && controller.companionFor(profile.id) != null)
            Text(CompanionText.identity(controller.companionFor(profile.id)!)),
        ],
        if (enabled)
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.cottage_outlined),
                label: Text(WorldText.open),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LearningWorldPage(controller, profile.id),
                  ),
                ),
              ),
              if (show)
                TextButton.icon(
                  icon: const Icon(Icons.pets),
                  label: Text(CompanionText.personalize),
                  onPressed: () =>
                      showCompanionEditor(context, controller, profile.id),
                ),
            ],
          ),
      ],
    );
  }

  String _profileLabel(LearnerProfile profile, List<LearnerProfile> profiles) {
    final matches = profiles
        .where(
          (other) => other.name == profile.name && other.grade == profile.grade,
        )
        .toList();
    return AppText.profileLabel(
      profile.name,
      profile.grade,
      matches.length > 1 ? matches.indexOf(profile) + 1 : null,
    );
  }
}

class _ProfileDialog extends StatefulWidget {
  const _ProfileDialog(this.controller);
  final AppController controller;

  @override
  State<_ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<_ProfileDialog> {
  final _name = TextEditingController();
  int _grade = 1;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _name.text.trim().isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.controller.createProfile(_name.text, _grade);
      if (mounted) Navigator.of(context).pop();
    } on Exception {
      if (mounted) {
        setState(() {
          _error = AppText.saveError;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(AppText.addProfile),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            enabled: !_saving,
            maxLength: 32,
            decoration: InputDecoration(
              labelText: AppText.profileName,
              errorText: _error,
            ),
            onChanged: (_) => setState(() {}),
          ),
          DropdownMenu<int>(
            initialSelection: _grade,
            label: Text(AppText.grade),
            enabled: !_saving,
            dropdownMenuEntries: [
              for (final grade in const [1, 2, 3, 4])
                DropdownMenuEntry(
                  value: grade,
                  label: AppText.gradeNumber(grade),
                ),
            ],
            onSelected: (value) => _grade = value ?? _grade,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: Text(AppText.cancel),
      ),
      FilledButton(
        onPressed: _saving || _name.text.trim().isEmpty ? null : _save,
        child: Text(AppText.save),
      ),
    ],
  );
}
