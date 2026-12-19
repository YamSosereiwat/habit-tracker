import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../themes/app_colors.dart';

class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final String habitTitle;
  final int? progress;
  final int? requiredProgress;
  final bool showHabitTitle;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.habitTitle,
    this.progress,
    this.requiredProgress,
    this.showHabitTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final unlockedAt = achievement.unlockedAt;
    final unlocked = unlockedAt != null;
    final colors = Theme.of(context).colorScheme;

    final accent = AppColors.seed;
    const accentForeground = Colors.white;
    final progressValue = progress != null && requiredProgress != null
        ? (progress! / requiredProgress!).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      color: unlocked
          ? accent.withValues(alpha: 0.10)
          : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: unlocked ? accent.withValues(alpha: 0.55) : colors.outlineVariant,
          width: unlocked ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: unlocked ? accent : colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                unlocked ? Icons.emoji_events_rounded : Icons.lock_outline,
                color: unlocked ? accentForeground : colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    achievement.description,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 7),
                  if (showHabitTitle)
                    Text(
                      unlocked
                          ? '$habitTitle · Unlocked ${_formatDate(unlockedAt)}'
                          : habitTitle,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: unlocked
                            ? accent
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (progress != null && requiredProgress != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progress',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Text(
                          '$progress / $requiredProgress days',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progressValue,
                        minHeight: 8,
                        color: accent,
                        backgroundColor: accent.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: unlocked ? accent : colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                unlocked ? 'Unlocked' : 'Locked',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: unlocked ? accentForeground : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
