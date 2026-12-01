import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/live_feed.dart';
import '../../data/timetable.dart';
import '../../l10n/app_localizations.dart';

/// Centred spinner, for screens whose data is loading.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message!, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}

/// A message with an icon and an optional action: for errors and empty
/// lists.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.message,
    this.icon,
    this.lottie = false,
    this.details,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  });

  /// An error with a "Try again" button.
  factory MessageView.error({
    Key? key,
    required BuildContext context,
    required String message,
    VoidCallback? onRetry,
  }) => MessageView(
    key: key,
    message: message,
    icon: Icons.cloud_off_outlined,
    isError: true,
    actionLabel: onRetry == null
        ? null
        : AppLocalizations.of(context).actionRetry,
    onAction: onRetry,
  );

  final String message;
  final IconData? icon;

  /// Shows the animated train instead of [icon].
  final bool lottie;
  final String? details;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lottie)
              const TrainAnimation(size: 160)
            else if (icon != null)
              Icon(
                icon,
                size: 56,
                color: isError ? colors.error : colors.outline,
              ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (details != null) ...[
              const SizedBox(height: 8),
              Text(
                details!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton.tonalIcon(
                onPressed: onAction,
                icon: Icon(isError ? Icons.refresh : Icons.arrow_forward),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The looping train animation (Lottie), from `assets/lottie/train.json`.
class TrainAnimation extends StatelessWidget {
  const TrainAnimation({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      'assets/lottie/train.json',
      width: size,
      height: size * 0.6,
      fit: BoxFit.contain,
      // A missing or broken file shouldn't take the screen down.
      errorBuilder: (_, _, _) =>
          Icon(Icons.train, size: size * 0.4, color: Colors.grey),
    );
  }
}

/// A small rounded label in a line's colour.
class LineBadge extends StatelessWidget {
  const LineBadge({super.key, required this.line, this.short = false});

  final Line line;
  final bool short;

  static String shortName(Line line) => switch (line.id) {
    'bougatfa' => 'E',
    'gobaa' => 'D',
    'erriadh' => 'A',
    'sahel' => 'MS',
    _ => line.id,
  };

  @override
  Widget build(BuildContext context) {
    final color = Color(0xFF000000 | line.color);
    final languageCode = Localizations.localeOf(context).languageCode;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        short ? shortName(line) : lineName(line, languageCode),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

String lineName(Line line, String languageCode) =>
    languageCode == 'ar' ? line.nameAr : line.name;

/// "+5 min", "On time" or "Cancelled", from the live list. Fades in when the
/// report arrives.
class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key, required this.report});

  final LiveReport? report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final report = this.report;
    final (text, background, foreground) = switch (report) {
      null => ('', Colors.transparent, Colors.transparent),
      LiveReport(status: LiveStatus.cancelled) => (
        l10n.liveCancelled,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      LiveReport(delay: > 0) => (
        l10n.liveDelay(report.delay),
        const Color(0xFFFFE0B2),
        const Color(0xFF7A3E00),
      ),
      _ => (l10n.liveOnTime, const Color(0xFFC8E6C9), const Color(0xFF1B5E20)),
    };
    return AnimatedOpacity(
      opacity: report == null ? 0 : 1,
      duration: const Duration(milliseconds: 400),
      child: report == null
          ? const SizedBox.shrink()
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sensors, size: 14, color: foreground),
                  const SizedBox(width: 4),
                  Text(
                    text,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// "Now", "in 4 min", "in 1 h 05".
String countdown(AppLocalizations l10n, double minutesLeft) {
  final left = minutesLeft.ceil();
  if (left <= 0) return l10n.departingNow;
  if (left < 60) return l10n.inMinutes(left);
  return l10n.inHoursMinutes(left ~/ 60, left % 60);
}

/// The printed day code, in words.
String daysText(AppLocalizations l10n, String days) => switch (days) {
  'A' => l10n.daysExceptSundays,
  'B' => l10n.daysSundaysOnly,
  'C' => l10n.daysWeekdaysOnly,
  'D' => l10n.daysExceptSaturdays,
  _ => l10n.daysEveryDay,
};

/// "350 m" or "1,2 km".
String distanceText(double metres, String languageCode) {
  if (metres < 1000) return '${(metres / 10).round() * 10} m';
  final km = (metres / 1000).toStringAsFixed(1);
  return '${languageCode == 'en' ? km : km.replaceAll('.', ',')} km';
}

/// A holiday's name in the app's language (the calendar gives English).
String holidayName(String name, String languageCode) {
  const names = {
    'New Year': ('Nouvel An', 'رأس السنة الميلادية'),
    'Revolution and Youth Day': (
      'Fête de la Révolution et de la Jeunesse',
      'عيد الثورة والشباب',
    ),
    'Independence Day': ("Fête de l'Indépendance", 'عيد الاستقلال'),
    "Martyrs' Day": ('Journée des Martyrs', 'عيد الشهداء'),
    'Labour Day': ('Fête du Travail', 'عيد الشغل'),
    'Republic Day': ('Fête de la République', 'عيد الجمهورية'),
    'Women’s Day': ('Fête de la Femme', 'عيد المرأة'),
    "Women's Day": ('Fête de la Femme', 'عيد المرأة'),
    'Evacuation Day': ("Fête de l'Évacuation", 'عيد الجلاء'),
    'Eid al-Fitr': ('Aïd el-Fitr', 'عيد الفطر'),
    'Eid al-Fitr Holiday': ('Aïd el-Fitr (congé)', 'عطلة عيد الفطر'),
    'Eid al-Adha': ('Aïd el-Idha', 'عيد الأضحى'),
    'Eid al-Adha Holiday': ('Aïd el-Idha (congé)', 'عطلة عيد الأضحى'),
    'Muharram': ("Nouvel An de l'Hégire", 'رأس السنة الهجرية'),
    "The Prophet's Birthday": ('Mouled', 'المولد النبوي الشريف'),
  };
  final translated = names[name];
  if (translated == null || languageCode == 'en') return name;
  return languageCode == 'ar' ? translated.$2 : translated.$1;
}
