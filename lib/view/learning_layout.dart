import 'package:flutter/material.dart';

bool wideLesson(BuildContext context, [double? width]) =>
    (width ?? MediaQuery.sizeOf(context).width) >= 790 &&
    MediaQuery.textScalerOf(context).scale(16) <= 22;

CrossAxisAlignment lessonAxis(BuildContext context) =>
    wideLesson(context) ? CrossAxisAlignment.center : CrossAxisAlignment.start;

EdgeInsets learningPagePadding(BuildContext context) => EdgeInsets.fromLTRB(
  MediaQuery.sizeOf(context).width < 400 ? 14 : 22,
  16,
  MediaQuery.sizeOf(context).width < 400 ? 14 : 22,
  32,
);

class LearningSurface extends StatelessWidget {
  const LearningSurface({
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: color ?? colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class LearningFields extends StatelessWidget {
  const LearningFields({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final useColumns =
          constraints.maxWidth >= 500 &&
          MediaQuery.textScalerOf(context).scale(16) <= 21;
      final column = (constraints.maxWidth - 12) / 2;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final (index, child) in children.indexed)
            SizedBox(
              width:
                  useColumns &&
                      (index < children.length - 1 || children.length.isEven)
                  ? column
                  : constraints.maxWidth,
              child: child,
            ),
        ],
      );
    },
  );
}
