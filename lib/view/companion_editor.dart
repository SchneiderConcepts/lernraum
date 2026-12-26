import 'package:flutter/material.dart';

import '../controller/app_controller.dart';
import '../model/app_text.dart';
import '../model/companion_identity.dart';
import 'companion_portrait.dart';
import 'companion_text.dart';

Future<void> showCompanionEditor(
  BuildContext context,
  AppController controller,
  String profileId,
) => showDialog<void>(
  context: context,
  builder: (context) => _CompanionEditor(controller, profileId),
);

class _CompanionEditor extends StatefulWidget {
  const _CompanionEditor(this.controller, this.profileId);

  final AppController controller;
  final String profileId;

  @override
  State<_CompanionEditor> createState() => _CompanionEditorState();
}

class _CompanionEditorState extends State<_CompanionEditor> {
  late final _identity = widget.controller.companionFor(widget.profileId);
  late CompanionAnimal? _animal = _identity?.animal;
  late CompanionName? _name = _identity?.name;
  bool _saving = false;
  bool _failed = false;

  Future<void> _save(CompanionIdentity? identity) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.controller.saveCompanion(widget.profileId, identity);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      title: Text(CompanionText.personalize),
      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(CompanionText.introduction),
            const SizedBox(height: 16),
            Text(CompanionText.chooseAnimal),
            const SizedBox(height: 8),
            Table(
              defaultVerticalAlignment:
                  TableCellVerticalAlignment.intrinsicHeight,
              children: [
                for (
                  var index = 0;
                  index < CompanionAnimal.values.length;
                  index += 2
                )
                  TableRow(
                    children: [
                      for (final animal
                          in CompanionAnimal.values.skip(index).take(2))
                        Padding(
                          padding: const EdgeInsets.all(4),
                          child: _AnimalChoice(
                            animal: animal,
                            selected: _animal == animal,
                            onTap: _saving
                                ? null
                                : () => setState(() => _animal = animal),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(CompanionText.chooseName),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final name in CompanionName.values)
                  ChoiceChip(
                    label: Text(CompanionText.name(name)),
                    selected: _name == name,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() => _name = name),
                  ),
              ],
            ),
            if (_identity != null)
              TextButton(
                onPressed: _saving ? null : () => _save(null),
                child: Text(CompanionText.reset),
              ),
            if (_failed)
              Semantics(liveRegion: true, child: Text(CompanionText.saveError)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(AppText.cancel),
        ),
        FilledButton(
          onPressed: _saving || _animal == null || _name == null
              ? null
              : () => _save(CompanionIdentity(_animal!, _name!)),
          child: Text(AppText.save),
        ),
      ],
    ),
  );
}

class _AnimalChoice extends StatelessWidget {
  const _AnimalChoice({
    required this.animal,
    required this.selected,
    required this.onTap,
  });

  final CompanionAnimal animal;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(14);
    return Material(
      color: selected ? colors.secondaryContainer : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? colors.primary : colors.outline,
          width: selected ? 2 : 1,
        ),
      ),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 97),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      CompanionPortrait(animal, size: 60),
                      if (selected)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Icon(
                            Icons.check_circle,
                            color: colors.primary,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                  Text(
                    CompanionText.animal(animal),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
