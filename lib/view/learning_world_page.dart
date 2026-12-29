import 'focus_steps.dart';
import '../model/messages.dart';
import 'read_aloud.dart';

import 'package:flutter/material.dart';

import '../controller/app_controller.dart';
import '../model/companion_identity.dart';
import '../model/learning_world.dart';
import '../model/reward_text.dart';
import '../model/world_rewards.dart';

import 'adventure_scene.dart';
import 'learning_world_scene.dart';
import 'round_strings.dart';
import 'storybook.dart';
import 'world_reward_shop.dart';
import 'world_text.dart';

class LearningWorldPage extends StatefulWidget {
  const LearningWorldPage(this.controller, this.profileId, {super.key});

  final AppController controller;
  final String profileId;

  @override
  State<LearningWorldPage> createState() => _LearningWorldPageState();
}

class _LearningWorldPageState extends State<LearningWorldPage> {
  late final _initial = widget.controller.worldFor(widget.profileId);
  late var _theme = RoundStrings.themes.containsKey(_initial.interest)
      ? _initial.interest!
      : '';
  late var _decoration = _initial.decoration;
  late var _quiet = _initial.quiet;
  var _saving = false;
  var _selectingReward = false;

  Future<void> _selectReward(WorldReward item) async {
    setState(() => _selectingReward = true);
    try {
      await widget.controller.selectWorldReward(widget.profileId, item);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(RewardText.saveFailed)));
      }
    } finally {
      if (mounted) setState(() => _selectingReward = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.controller.designWorld(
        widget.profileId,
        interest: _theme.isEmpty ? null : _theme,
        decoration: _decoration,
        quiet: _quiet,
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(WorldText.saved)));
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(WorldText.saveError)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      flexibleSpace: const ForestCanopy(),
      title: Text(WorldText.open),
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) =>
                _body(context, widget.controller.worldFor(widget.profileId)),
          ),
        ),
      ),
    ),
  );

  Widget _body(BuildContext context, LearningWorld world) {
    final theme = Theme.of(context);
    final profile = widget.controller.profiles
        .where((profile) => profile.id == widget.profileId)
        .firstOrNull;
    final early = (profile?.grade ?? 1) <= 2;
    final rewards = widget.controller.rewardsFor(widget.profileId);
    final showCompanion = widget.controller
        .preferencesFor(widget.profileId)
        .showCompanion;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        LearningWorldScene(
          _decoration,
          showCompanion
              ? widget.controller.companionFor(widget.profileId)?.animal ??
                    CompanionAnimal.fox
              : null,
          compact: !early || stepByStep(context),
          equipped: _quiet ? const {} : rewards.equipped,
        ),
        const SizedBox(height: 24),
        Text(WorldText.design, style: theme.textTheme.titleLarge),
        Row(
          children: [
            Expanded(child: Text(Messages.text('WorldText_placeHelp'))),
            ReadAloud(
              Messages.text(
                'WorldText_placeHelp',
                channel: MessageChannel.instruction,
              ),
              compact: true,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final item in WorldDecoration.values)
              ChoiceChip(
                padding: EdgeInsets.all(early ? 8 : 4),
                avatar: PlaceSymbol(item, size: early ? 22 : 18),
                label: Text(WorldText.decoration(item)),
                selected: item == _decoration,
                onSelected: _saving
                    ? null
                    : (_) => setState(() => _decoration = item),
              ),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          icon: const Icon(Icons.public),
          label: Text(
            '${WorldText.interest} · ${RoundStrings.themes[_theme] ?? WorldText.neutral}',
          ),
          onPressed: _saving
              ? null
              : () async {
                  final profile = widget.controller.profiles.firstWhere(
                    (p) => p.id == widget.profileId,
                  );
                  final id = await chooseScene(
                    context,
                    _theme,
                    completed: widget.controller.completedWorlds(
                      widget.profileId,
                    ),
                    subjects: widget.controller.completedSubjectWorlds(profile),
                  );
                  if (mounted && id != null) setState(() => _theme = id);
                },
        ),
        const SizedBox(height: 16),
        Text(WorldText.storage),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(WorldText.hide),
          value: _quiet,
          onChanged: _saving ? null : (value) => setState(() => _quiet = value),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(WorldText.save),
          ),
        ),
        if (!_quiet) ...[
          const SizedBox(height: 24),
          if (stepByStep(context))
            ExpansionTile(
              title: Text(RewardText.collection),
              children: [
                WorldRewardShop(
                  rewards: rewards,
                  onSelect: _selectReward,
                  busy: _selectingReward || _saving || world.quiet,
                ),
              ],
            )
          else
            WorldRewardShop(
              rewards: rewards,
              onSelect: _selectReward,
              busy: _selectingReward || _saving || world.quiet,
            ),
          const SizedBox(height: 24),
          Text(WorldText.discoveries, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (world.discoveries.isEmpty) Text(WorldText.empty),
          for (final item in world.discoveries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                discoveryIcon(item),
                color: theme.colorScheme.primary,
              ),
              title: Text(WorldText.discovery(item)),
            ),
        ],
      ],
    );
  }
}

IconData discoveryIcon(Discovery discovery) => switch (discovery) {
  Discovery.maths => Icons.calculate_outlined,
  Discovery.reading => Icons.auto_stories_outlined,
  Discovery.workshop => Icons.handyman_outlined,
  Discovery.strategy => Icons.lightbulb_outline,
  Discovery.pause => Icons.self_improvement_outlined,
  Discovery.persistence => Icons.replay_rounded,
  Discovery.independent => Icons.emoji_objects_outlined,
  Discovery.representation => Icons.view_carousel_outlined,
  Discovery.connection => Icons.hub_outlined,
  Discovery.transfer => Icons.compare_arrows_rounded,
};
