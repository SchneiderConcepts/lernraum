import '../model/discovery_tasks.dart';
import 'discovery_page.dart';
import '../controller/practice_cursor.dart';
import 'trail_progress.dart';
import 'focus_steps.dart';
import 'day_plan.dart';
import 'learning_session_routes.dart';
import '../controller/learning_session_controller.dart';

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
import 'learning_world_scene.dart';
import '../model/reward_text.dart';
import 'world_reward_shop.dart';
import 'read_aloud.dart';
import 'rounds.dart';

import 'workshops.dart';
import 'workshop_strings.dart';
import 'world_text.dart';

part 'profile_dialog.dart';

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
    this.recommend,

    required this.openRound,
    this.themeMode = ThemeMode.system,
    this.onTheme,
    this.openTextDisplay,
    required this.openGuardian,
    super.key,
  });

  final (String, VoidCallback)? Function(LearnerProfile, bool)? recommend;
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
    listenable: Listenable.merge([
      controller,
      LearningSessionScope.maybeOf(context),
    ]),
    builder: (context, _) {
      final profile = controller.selected;
      final theme = Theme.of(context);
      final sessions = LearningSessionScope.maybeOf(context);
      final plan = profile == null ? null : sessions?.choice(profile.id);
      final focus = profile != null && stepByStep(context);
      final forest =
          !focus &&
          !MediaQuery.highContrastOf(context) &&
          !(profile != null && controller.worldFor(profile.id).quiet);
      final landscape =
          forest && profile != null && controller.canPersonalizeCompanion;
      final surface = theme.colorScheme.surface;
      return Stack(
        fit: StackFit.expand,
        children: [
          if (landscape)
            ScenePicture(
              controller.worldFor(profile.id).interest,
              preview: true,
            ),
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
            backgroundColor: forest ? Colors.transparent : surface,
            appBar: AppBar(
              backgroundColor: surface.withValues(alpha: forest ? .78 : 1),
              title: Text(AppText.name),
              actions: [
                if (controller.exitSession != null)
                  IconButton(
                    tooltip: Messages.text('Session_exit'),
                    onPressed: controller.exitSession,
                    icon: const Icon(Icons.logout),
                  ),
                if (profile != null && sessions != null)
                  if (MediaQuery.textScalerOf(context).scale(16) > 26)
                    IconButton(
                      key: const ValueKey('day-plan'),
                      tooltip: Messages.text('Day_today'),
                      icon: const Icon(Icons.today_outlined),
                      onPressed: () =>
                          showDayPlan(context, sessions, profile.id),
                    )
                  else
                    TextButton(
                      key: const ValueKey('day-plan'),
                      onPressed: () =>
                          showDayPlan(context, sessions, profile.id),
                      child: Text(Messages.text('Day_today')),
                    ),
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
            body: _dashboard(
              context,
              profile,
              plan,
              landscape: landscape,
              focus: focus,
            ),
          ),
        ],
      );
    },
  );

  Map<String, (String, VoidCallback)> _destinations(LearnerProfile p) => {
    'math': (AppText.mathRound, () => openRound(RoundKind.math, p)),
    'number': (AppText.number, () => openWorkshop(WorkshopKind.number, p)),
    'reading': (AppText.readingRound, () => openRound(RoundKind.reading, p)),
    'language': (
      AppText.language,
      () => openWorkshop(WorkshopKind.language, p),
    ),
    if (openInstructions != null)
      'instructions': (AppText.instructions, () => openInstructions!(p)),
  };

  Widget _dashboard(
    BuildContext context,
    LearnerProfile? profile,
    DailyChoice? plan, {
    required bool landscape,
    required bool focus,
  }) => SafeArea(
    child: LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final spacious = box.maxWidth >= 740 * scale;
        final width = box.maxWidth / scale;
        final height = (box.maxHeight - 110) / scale;
        final showAll =
            (width >= 960 && height >= 490) || (width >= 580 && height >= 720);
        final map =
            landscape &&
            box.maxWidth >= 780 * scale &&
            box.maxHeight >= 380 * scale + 130;
        return Material(
          color: Theme.of(context).colorScheme.surface
              .withValues(alpha: landscape ? .76 : 1),
          child: Column(
            children: [
              if (profile != null) _toolbar(context, profile, spacious),
              Expanded(
                child: controller.rosterOnly
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Text(Messages.text('Session_choose')),
                          for (final p in controller.profiles)
                            ListTile(
                              title: Text(
                                _profileLabel(p, controller.profiles),
                              ),
                              subtitle: Text(
                                Messages.text(
                                  'Session_id',
                                  values: {'id': p.id},
                                ),
                              ),
                              onTap: () async {
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    scrollable: true,
                                    title: Text(
                                      _profileLabel(p, controller.profiles),
                                    ),
                                    content: Text(
                                      Messages.text(
                                        'Session_id',
                                        values: {'id': p.id},
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: Text(AppText.cancel),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: Text(
                                          Messages.text('Session_start'),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                                if (context.mounted &&
                                    confirmed == true &&
                                    controller.rosterOnly) {
                                  controller.select(p);
                                }
                              },
                            ),
                          OutlinedButton.icon(
                            onPressed: () => _addProfile(context),
                            icon: const Icon(Icons.person_add_alt),
                            label: Text(AppText.addProfile),
                          ),
                        ],
                      )
                    : profile == null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (box.maxHeight > 360 * scale)
                              Text(
                                AppText.home,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                            OutlinedButton.icon(
                              onPressed: () => _addProfile(context),
                              icon: const Icon(Icons.person_add_alt),
                              label: Text(AppText.addProfile),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Expanded(
                            child: map
                                ? Center(
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxHeight: box.maxWidth * .68,
                                      ),
                                      child: _trail(context, profile),
                                    ),
                                  )
                                : _choices(
                                    context,
                                    profile,
                                    plan,
                                    focus,
                                    showAll,
                                    landscape,
                                  ),
                          ),
                          if (showAll) _subjects(context, profile, map),
                        ],
                      ),
              ),
              _bottom(context, profile, plan, map, showAll),
            ],
          ),
        );
      },
    ),
  );

  Widget _toolbar(BuildContext context, LearnerProfile p, bool wide) {
    final companion = controller.companionFor(p.id);
    final world = controller.worldFor(p.id);
    final enabled = controller.canPersonalizeCompanion;
    final rewards = controller.rewardsFor(p.id);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          if (enabled && controller.preferencesFor(p.id).showCompanion)
            IconButton(
              key: const ValueKey('companion-design'),
              tooltip: CompanionText.personalize,
              onPressed: () => showCompanionEditor(context, controller, p.id),
              icon: CompanionPortrait(
                companion?.animal ?? CompanionAnimal.fox,
                size: 38,
                animate: !world.quiet,
              ),
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Messages.text('Story_hello', values: {'name': p.name}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (companion != null &&
                    controller.preferencesFor(p.id).showCompanion)
                  Text(
                    CompanionText.identity(companion),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
              ],
            ),
          ),
          if (enabled && wide && !world.quiet) ...[
            PlaceSymbol(world.decoration, size: 26),
            for (final item in rewards.equipped.values)
              Tooltip(
                message: RewardText.label(item),
                child: Icon(worldRewardIcon(item), size: 24),
              ),
            const SizedBox(width: 10),
          ],
          _listen(context),
          IconButton(
            tooltip: Messages.text('Story_switch'),
            onPressed: controller.exitSession ?? () => _profiles(context),
            icon: const Icon(Icons.group_outlined),
          ),
          if (enabled && !world.quiet)
            if (wide)
              TextButton.icon(
                onPressed: () => _switchWorld(context, p),
                icon: const Icon(Icons.public),
                label: Text(Messages.text('Story_switchWorld')),
              )
            else
              IconButton(
                tooltip: Messages.text('Story_switchWorld'),
                onPressed: () => _switchWorld(context, p),
                icon: const Icon(Icons.public),
              ),
          if (enabled)
            if (wide)
              TextButton.icon(
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(WorldText.open),
                onPressed: () => _world(context, p),
              )
            else
              IconButton(
                tooltip: WorldText.open,
                icon: world.quiet
                    ? const Icon(Icons.inventory_2_outlined)
                    : PlaceSymbol(world.decoration, size: 24),
                onPressed: () => _world(context, p),
              ),
        ],
      ),
    );
  }

  void _world(BuildContext context, LearnerProfile p) => Navigator.of(context)
      .push(
        MaterialPageRoute<void>(
          builder: (_) => LearningWorldPage(controller, p.id),
        ),
      );

  Widget _bottom(
    BuildContext context,
    LearnerProfile? p,
    DailyChoice? plan,
    bool map,
    bool showAll,
  ) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (map && p != null) ...[
        if (plan != null) Flexible(child: _planTile(p, plan)),

        if (!showAll) Flexible(child: _english(context, p)),
        if (!showAll) Flexible(child: _discovery(context, p)),
      ],
      if (controller.draftFailed)
        Tooltip(
          message: AppText.draftError,
          child: Icon(
            Icons.warning_amber,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      if (MediaQuery.textScalerOf(context).scale(16) > 21 ||
          MediaQuery.sizeOf(context).height < 460)
        IconButton(
          tooltip: AppText.guardian,
          icon: const Icon(Icons.lock_outline),
          onPressed: openGuardian,
        )
      else
        Flexible(
          child: TextButton.icon(
            onPressed: openGuardian,
            icon: const Icon(Icons.lock_outline),
            label: Text(AppText.guardian),
          ),
        ),
      IconButton(
        tooltip: AppText.privacyTitle,
        icon: const Icon(Icons.info_outline),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            title: Text(AppText.privacyTitle),
            content: Text(
              [
                if (!controller.enrolled) AppText.noReport,
                AppText.privacy,
              ].join('\n\n'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: Text(MaterialLocalizations.of(context).closeButtonLabel),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _subjects(
    BuildContext context,
    LearnerProfile profile,
    bool illustrated,
  ) => SubjectShortcuts(
    illustrated: illustrated,
    open: (area) => _openDiscovery(context, profile, area),
  );

  Widget _english(BuildContext context, LearnerProfile profile) =>
      FilledButton.tonalIcon(
        key: const ValueKey(('subject', DiscoveryArea.english)),
        onPressed: () =>
            _openDiscovery(context, profile, DiscoveryArea.english),
        icon: const Icon(Icons.language),
        label: Text(Messages.text('Explore_english')),
      );

  Widget _discovery(BuildContext context, LearnerProfile profile) => Center(
    widthFactor: 1,
    child: OutlinedButton.icon(
      icon: const Icon(Icons.explore_outlined),
      label: Text(Messages.text('Explore_title')),
      onPressed: () => _openDiscovery(context, profile),
    ),
  );

  void _openDiscovery(
    BuildContext context,
    LearnerProfile profile, [
    DiscoveryArea? area,
  ]) {
    Navigator.of(context).push(
      LearningPageRoute<void>(
        profile: profile,
        ownPath: true,
        builder: (_) => DiscoveryPage(
          initialArea: area,
          quiet: controller.worldFor(profile.id).quiet,
          grade: profile.grade,
          cursor: PracticeCursor(controller, profile),
          onSolved: () => controller.exploreForDino(profile.id),
        ),
      ),
    );
  }

  Widget _resume(LearnerProfile p) {
    final entry = _destinations(p)[controller.lastLesson(p)];
    if (entry == null) return const SizedBox.shrink();
    return Center(
      widthFactor: 1,
      child: FilledButton.icon(
        key: const ValueKey('resume-lesson'),
        icon: const Icon(Icons.play_arrow),
        onPressed: entry.$2,
        label: Text(
          Messages.text('FocusSteps_resume', values: {'name': entry.$1}),
        ),
      ),
    );
  }

  Widget _planTile(LearnerProfile profile, DailyChoice? plan) {
    final easy = plan != null && plan.pace != StartPace.ready;
    final (label, open) =
        recommend?.call(profile, easy) ?? _destinations(profile)['math']!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (plan != null && plan.goal > 0 && !plan.acknowledged)
          Text(
            Messages.text(
              'Day_goal',
              values: {'n': plan.count, 'total': plan.goal},
            ),
          ),
        FilledButton.icon(
          key: const ValueKey('start-suggestion'),
          onPressed: open,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(label),
        ),
      ],
    );
  }

  Widget _choices(
    BuildContext context,
    LearnerProfile profile,
    DailyChoice? plan,
    bool focus,
    bool showAll,
    bool landscape,
  ) {
    final destinations = _destinations(profile);
    Future<void> alternatives() async {
      final open = await showModalBottomSheet<VoidCallback>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (sheet) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final entry in destinations.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        alignment: AlignmentDirectional.centerStart,
                        minimumSize: const Size(0, 52),
                      ),
                      icon: Icon(switch (entry.key) {
                        'math' => Icons.calculate_rounded,
                        'reading' => Icons.menu_book_rounded,
                        'language' => Icons.abc_rounded,
                        'number' => Icons.grid_view_rounded,
                        _ => Icons.explore,
                      }),
                      onPressed: () => Navigator.pop(sheet, entry.value.$2),
                      label: Text(entry.value.$1),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      if (context.mounted && controller.selected?.id == profile.id) {
        open?.call();
      }
    }

    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final height = box.maxHeight;
        final width = box.maxWidth;
        final roomy = height >= 410 * scale && width >= 520 * scale;
        final resume = destinations.containsKey(controller.lastLesson(profile));
        final tiny = height < 220 * scale || scale > 1.8;
        final world = controller.worldFor(profile.id);
        final d = controller.dinoFor(profile.id);

        final other = resume
            ? WorkshopStrings.skip
            : Messages.text('Day_other');
        if (tiny) {
          final next =
              destinations[controller.lastLesson(profile)] ??
              (focus || plan != null
                  ? recommend?.call(
                      profile,
                      plan != null && plan.pace != StartPace.ready,
                    )
                  : null) ??
              destinations['math']!;
          return Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              children: [
                if (height > 300)
                  SizedBox(
                    width: width,
                    child: Text(
                      AppText.home,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                IconButton.filled(
                  tooltip: next.$1,
                  icon: const Icon(Icons.play_arrow),
                  onPressed: next.$2,
                ),
                IconButton(
                  tooltip: other,
                  icon: const Icon(Icons.apps),
                  onPressed: alternatives,
                ),
                IconButton(
                  tooltip: Messages.text('Explore_english'),
                  onPressed: () =>
                      _openDiscovery(context, profile, DiscoveryArea.english),
                  icon: const Icon(Icons.language),
                ),
                IconButton(
                  tooltip: Messages.text('Explore_title'),
                  icon: const Icon(Icons.explore),
                  onPressed: () => _openDiscovery(context, profile),
                ),
              ],
            ),
          );
        }
        final direct = !focus && (roomy || height >= 600 * scale);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (landscape && height > 590 * scale && !roomy)
                    Flexible(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: ScenePicture(world.interest, preview: true),
                      ),
                    ),
                  if (height >= 320 && scale <= 1.6)
                    TrailProgress(home: true, compact: height < 410 * scale),
                  if (roomy)
                    Text(
                      AppText.home,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  if (direct)
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final item in destinations.values)
                          FilledButton.tonal(
                            onPressed: item.$2,
                            child: Text(item.$1),
                          ),
                        if (plan != null) _planTile(profile, plan),
                        if (resume) _resume(profile),
                      ],
                    )
                  else ...[
                    if (resume)
                      _resume(profile)
                    else if (focus || plan != null)
                      _planTile(profile, plan)
                    else
                      FilledButton.icon(
                        onPressed: destinations['math']!.$2,
                        icon: const Icon(Icons.calculate),
                        label: Text(AppText.mathRound),
                      ),
                    TextButton.icon(
                      onPressed: alternatives,
                      icon: const Icon(Icons.apps),
                      label: Text(other),
                    ),
                  ],
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      if (!showAll) _english(context, profile),
                      _discovery(context, profile),
                    ],
                  ),
                  if (roomy &&
                      controller.canPersonalizeCompanion &&
                      !world.quiet)
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => startDino(
                            context,
                            controller,
                            profile,
                            d.nextTask,
                          ),
                          child: Text(missionName(world.interest, d.nextTask)),
                        ),
                        TextButton(
                          onPressed: () =>
                              startDino(context, controller, profile, null),
                          child: Text(Messages.text('Dino_13')),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _switchWorld(
    BuildContext context,
    LearnerProfile profile,
  ) async {
    final id = profile.id;
    final selected = await chooseScene(
      context,
      controller.worldFor(id).interest,
      completed: controller.completedWorlds(id),
      subjects: controller.completedSubjectWorlds(profile),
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

  Widget _trail(BuildContext context, LearnerProfile profile) {
    final interest = controller.worldFor(profile.id).interest;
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
    return AdventureScene(
      interest: interest,
      stations: stations,
      resume: _destinations(profile)[controller.lastLesson(profile)]?.$1,
      stage: d.stage == 0 && interest == 'dinosaurs'
          ? null
          : pathStage(interest, d.stage),
      steps: d.steps,
      next: next,
      story: () => startDino(context, controller, profile, null),
      task: () => startDino(context, controller, profile, next),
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
