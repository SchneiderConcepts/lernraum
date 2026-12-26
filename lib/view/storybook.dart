import 'package:flutter/material.dart';

import '../model/messages.dart';

String get discoverMore => Messages.text('Story_more');

class StoryArt extends StatelessWidget {
  const StoryArt(this.index, {super.key});
  final int index;
  @override
  Widget build(BuildContext context) {
    final banner = index < 0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(banner ? 24 : 16),
      child: FittedBox(
        fit: BoxFit.cover,
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: banner ? 1254 : 307,
          height: banner ? 545 : 310,
          child: Stack(
            children: [
              Positioned(
                left: banner ? 0 : -(index % 4 * 313 + 3).toDouble(),
                top: banner
                    ? 0
                    : index < 4
                    ? -571
                    : -909,
                width: 1254,
                height: 1254,
                child: Image.asset(
                  'assets/story/forest.png',
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StoryChoice<T> extends StatelessWidget {
  const StoryChoice({
    required this.label,
    required this.current,
    required this.values,
    required this.title,
    required this.onChanged,
    this.icon = Icons.swap_horiz_rounded,
    this.showLabel = false,
    super.key,
  });
  final String label;
  final T current;
  final Iterable<T> values;
  final String Function(T) title;
  final ValueChanged<T>? onChanged;
  final IconData icon;
  final bool showLabel;
  @override
  Widget build(BuildContext context) {
    final items = values.toList();
    return OutlinedButton.icon(
      icon: Icon(icon),
      label: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLabel)
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          Text(title(current), textAlign: TextAlign.center),
        ],
      ),
      onPressed: onChanged == null || items.length < 2
          ? null
          : () async {
              final selected = await showDialog<T>(
                context: context,
                builder: (ctx) => SimpleDialog(
                  title: Text(label),
                  children: [
                    for (final item in items)
                      ListTile(
                        selected: item == current,
                        leading: Icon(
                          item == current
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                        ),
                        title: Text(title(item)),
                        onTap: () => Navigator.pop(ctx, item),
                      ),
                  ],
                ),
              );
              if (context.mounted && selected != null && selected != current) {
                onChanged?.call(selected);
              }
            },
    );
  }
}

class StoryTile extends StatelessWidget {
  const StoryTile(this.image, this.title, this.onTap, {super.key});
  final int image;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color:
          theme.brightness == Brightness.light &&
              !MediaQuery.highContrastOf(context)
          ? const [
              Color(0xffe6f3eb),
              Color(0xffffebd7),
              Color(0xffe8f1fb),
              Color(0xfff6eafa),
            ][image % 4]
          : null,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              SizedBox.square(dimension: 64, child: StoryArt(image)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}

// Keep the title and navigation area clear of the forest illustration.
class ForestCanopy extends StatelessWidget {
  const ForestCanopy({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (MediaQuery.highContrastOf(context) ||
        MediaQuery.sizeOf(context).width < 540) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: 250,
          height: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const StoryArt(-1),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.surface,
                      theme.colorScheme.surface.withValues(
                        alpha: theme.brightness == Brightness.dark ? .67 : .15,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
