import 'daily_reward_table.dart';

/// Pure daily reward rules on real local calendar dates.
abstract final class DailyRewardRules {
  /// `yyyy-MM-dd` of the local date of [now].
  static String localDate(DateTime now) {
    final local = now.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? _parse(String? date) {
    if (date == null || date.length != 10) return null;
    final parts = date.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime.utc(y, m, d);
  }

  /// Claimable when the local date is after the last claim (or never claimed).
  /// An earlier local date (clock moved back / time zone change) is never
  /// claimable.
  static bool claimable(String? lastClaimLocalDate, DateTime now) {
    if (lastClaimLocalDate == null) return true;
    final today = localDate(now);
    return today.compareTo(lastClaimLocalDate) > 0;
  }

  /// The streak day a claim at [now] gives, or null when not claimable.
  static int? nextStreakDay({
    required String? lastClaimLocalDate,
    required int streakDay,
    required DateTime now,
  }) {
    if (!claimable(lastClaimLocalDate, now)) return null;
    if (lastClaimLocalDate == null) return 1;
    final last = _parse(lastClaimLocalDate);
    final today = _parse(localDate(now));
    if (last == null || today == null) return 1;
    final diff = today.difference(last).inDays;
    if (diff == 1) {
      final current = streakDay.clamp(1, 7);
      return current >= 7 ? 1 : current + 1;
    }
    return 1;
  }

  /// The calendar for [now]: claimed days, today if claimable, locked days.
  static List<DailyRewardDay> calendar({
    required String? lastClaimLocalDate,
    required int streakDay,
    required DateTime now,
  }) {
    final canClaim = claimable(lastClaimLocalDate, now);
    final next = canClaim
        ? nextStreakDay(
            lastClaimLocalDate: lastClaimLocalDate,
            streakDay: streakDay,
            now: now,
          )
        : null;
    final today = localDate(now);
    // How many days of the current calendar are already claimed. When the
    // clock moved back the streak stays visible, with no claimable day.
    final rolledBack =
        lastClaimLocalDate != null && today.compareTo(lastClaimLocalDate) < 0;
    final claimedCount = canClaim
        ? (next == null ? 0 : next - 1)
        : (lastClaimLocalDate == today || rolledBack
              ? streakDay.clamp(1, 7)
              : 0);

    return [
      for (var i = 0; i < DailyRewardTable.days.length; i++)
        DailyRewardDay(
          day: i + 1,
          reward: DailyRewardTable.days[i],
          state: i < claimedCount
              ? RewardDayState.claimed
              : (canClaim && next != null && i == next - 1)
              ? RewardDayState.today
              : RewardDayState.locked,
        ),
    ];
  }

  /// Grant id for a claim: `daily-yyyy-MM-dd`.
  static String grantId(String localDate) => 'daily-$localDate';
}
