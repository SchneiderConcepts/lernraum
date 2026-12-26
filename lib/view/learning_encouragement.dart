import 'package:flutter/material.dart';

class LearningEncouragement extends StatelessWidget {
  const LearningEncouragement(
    this.message, {
    this.quiet = false,
    this.schoolGrade = 1,
    super.key,
  });

  final String message;
  final bool quiet;
  final int schoolGrade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final early = schoolGrade <= 2;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: quiet
            ? Text(message)
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.all(early ? 14 : 12),
                  child: Row(
                    children: [
                      Icon(
                        early
                            ? Icons.auto_awesome_outlined
                            : Icons.check_circle_outline,
                        color: colors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          message,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
