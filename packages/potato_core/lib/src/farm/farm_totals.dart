import 'package:json_annotation/json_annotation.dart';

part 'farm_totals.g.dart';

/// Running counts since the farm was made, saved with it.
///
/// Things that happen every few seconds (a bite, an upkeep payment) would
/// flood the event list over a long catch-up, so they are counted here
/// instead. A summary compares the totals before and after.
@JsonSerializable()
final class FarmTotals {
  FarmTotals({
    this.upkeepPaid = 0,
    this.foodEatenByBugs = 0,
    this.lifeLostToBlightMillis = 0,
    this.pestsAppeared = 0,
    this.pestsClearedByGuards = 0,
    this.pestsClearedByTap = 0,
    this.foodHarvestedByGuards = 0,
    this.potatoesDied = 0,
    this.potatoesTrained = 0,
    this.seedsBred = 0,
    this.potatoesRevived = 0,
    Map<String, int>? escapes,
    Map<String, int>? bossKills,
    Map<String, int>? actions,
  }) : escapes = escapes ?? {},
       bossKills = bossKills ?? {},
       actions = actions ?? {};

  factory FarmTotals.fromJson(Map<String, dynamic> json) =>
      _$FarmTotalsFromJson(json);

  /// Baby potatoes paid as upkeep.
  int upkeepPaid;
  int foodEatenByBugs;

  /// Extra life used by potatoes in blighted fields, added up.
  int lifeLostToBlightMillis;
  int pestsAppeared;
  int pestsClearedByGuards;
  int pestsClearedByTap;

  /// Baby potatoes guards with a harvesting ability brought in.
  int foodHarvestedByGuards;

  /// Potatoes that died (old age, blight) or were lost on a failed run.
  int potatoesDied;

  /// Combat seeds trained into potatoes.
  int potatoesTrained;

  /// Seeds breeding potatoes made (2026-11-21, 사용자: chapter 5 ends on
  /// the first).
  int seedsBred;

  /// Revivals that brought a seed back (2026-11-22, 사용자: chapter 7
  /// starts on the first).
  int potatoesRevived;

  /// Successful runs, by zone id.
  final Map<String, int> escapes;

  /// Runs in which the zone's boss fell, by zone id.
  final Map<String, int> bossKills;

  /// Story actions done (`StoryGoalKind.action`), by name (2026-11-16).
  final Map<String, int> actions;

  FarmTotals copy() => FarmTotals.fromJson(toJson());

  /// What changed since [before], as totals.
  FarmTotals since(FarmTotals before) => FarmTotals(
    upkeepPaid: upkeepPaid - before.upkeepPaid,
    foodEatenByBugs: foodEatenByBugs - before.foodEatenByBugs,
    lifeLostToBlightMillis:
        lifeLostToBlightMillis - before.lifeLostToBlightMillis,
    pestsAppeared: pestsAppeared - before.pestsAppeared,
    pestsClearedByGuards: pestsClearedByGuards - before.pestsClearedByGuards,
    pestsClearedByTap: pestsClearedByTap - before.pestsClearedByTap,
    foodHarvestedByGuards: foodHarvestedByGuards - before.foodHarvestedByGuards,
    potatoesDied: potatoesDied - before.potatoesDied,
    potatoesTrained: potatoesTrained - before.potatoesTrained,
    seedsBred: seedsBred - before.seedsBred,
    potatoesRevived: potatoesRevived - before.potatoesRevived,
    escapes: {
      for (final MapEntry(:key, :value) in escapes.entries)
        if (value - (before.escapes[key] ?? 0) != 0)
          key: value - (before.escapes[key] ?? 0),
    },
    bossKills: {
      for (final MapEntry(:key, :value) in bossKills.entries)
        if (value - (before.bossKills[key] ?? 0) != 0)
          key: value - (before.bossKills[key] ?? 0),
    },
    actions: {
      for (final MapEntry(:key, :value) in actions.entries)
        if (value - (before.actions[key] ?? 0) != 0)
          key: value - (before.actions[key] ?? 0),
    },
  );

  Map<String, dynamic> toJson() => _$FarmTotalsToJson(this);
}
