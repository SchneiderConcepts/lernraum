part of 'home_page.dart';

class _ProfileDialog extends StatefulWidget {
  const _ProfileDialog(this.controller);
  final AppController controller;

  @override
  State<_ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<_ProfileDialog> {
  final _name = TextEditingController();
  int _grade = 1;
  bool _focus = true;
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
      await widget.controller.createProfile(_name.text, _grade, null, _focus);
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
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _focus,
            title: Text(Messages.text('FocusSteps_title')),
            subtitle: Text(Messages.text('Day_recommended')),
            onChanged: _saving
                ? null
                : (value) => setState(() => _focus = value ?? true),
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
