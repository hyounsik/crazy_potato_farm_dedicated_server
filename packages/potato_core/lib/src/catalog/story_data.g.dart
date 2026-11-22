// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StoryData _$StoryDataFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_StoryData',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      allowedKeys: const ['version', 'note', 'locked', 'events', 'retired'],
    );
    final val = _StoryData(
      version: $checkedConvert('version', (v) => (v as num?)?.toInt() ?? 1),
      note: $checkedConvert('note', (v) => v as String? ?? ''),
      locked: $checkedConvert(
        'locked',
        (v) =>
            (v as List<dynamic>?)?.map((e) => e as String).toList() ??
            const <String>[],
      ),
      events: $checkedConvert(
        'events',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => StoryEventData.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <StoryEventData>[],
      ),
      retired: $checkedConvert(
        'retired',
        (v) =>
            (v as List<dynamic>?)?.map((e) => e as String).toList() ??
            const <String>[],
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$StoryDataToJson(_StoryData instance) =>
    <String, dynamic>{
      'version': instance.version,
      'note': instance.note,
      'locked': instance.locked,
      'events': instance.events.map((e) => e.toJson()).toList(),
      'retired': instance.retired,
    };

_StoryEventData _$StoryEventDataFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_StoryEventData', json, ($checkedConvert) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'title',
      'note',
      'after',
      'goals',
      'unlocks',
      'food',
      'seeds',
      'pest',
    ],
  );
  final val = _StoryEventData(
    id: $checkedConvert('id', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String? ?? ''),
    note: $checkedConvert('note', (v) => v as String? ?? ''),
    after: $checkedConvert(
      'after',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
    ),
    goals: $checkedConvert(
      'goals',
      (v) =>
          (v as List<dynamic>?)
              ?.map((e) => StoryGoalData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <StoryGoalData>[],
    ),
    unlocks: $checkedConvert(
      'unlocks',
      (v) =>
          (v as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
    ),
    food: $checkedConvert('food', (v) => (v as num?)?.toInt() ?? 0),
    seeds: $checkedConvert(
      'seeds',
      (v) =>
          (v as List<dynamic>?)
              ?.map((e) => SeedStackData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <SeedStackData>[],
    ),
    pest: $checkedConvert('pest', (v) => v as bool? ?? false),
  );
  return val;
});

Map<String, dynamic> _$StoryEventDataToJson(_StoryEventData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'note': instance.note,
      'after': instance.after,
      'goals': instance.goals.map((e) => e.toJson()).toList(),
      'unlocks': instance.unlocks,
      'food': instance.food,
      'seeds': instance.seeds.map((e) => e.toJson()).toList(),
      'pest': instance.pest,
    };

_StoryGoalData _$StoryGoalDataFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_StoryGoalData', json, ($checkedConvert) {
      $checkKeys(
        json,
        allowedKeys: const [
          'kind',
          'count',
          'building',
          'type',
          'zone',
          'danger',
          'action',
        ],
      );
      final val = _StoryGoalData(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$StoryGoalKindEnumMap, v),
        ),
        count: $checkedConvert('count', (v) => (v as num?)?.toInt() ?? 1),
        building: $checkedConvert('building', (v) => v as String?),
        type: $checkedConvert(
          'type',
          (v) => $enumDecodeNullable(_$PotatoTypeEnumMap, v),
        ),
        zone: $checkedConvert('zone', (v) => v as String?),
        danger: $checkedConvert('danger', (v) => v as bool?),
        action: $checkedConvert('action', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$StoryGoalDataToJson(_StoryGoalData instance) =>
    <String, dynamic>{
      'kind': _$StoryGoalKindEnumMap[instance.kind]!,
      'count': instance.count,
      'building': instance.building,
      'type': _$PotatoTypeEnumMap[instance.type],
      'zone': instance.zone,
      'danger': instance.danger,
      'action': instance.action,
    };

const _$StoryGoalKindEnumMap = {
  StoryGoalKind.fields: 'fields',
  StoryGoalKind.buildings: 'buildings',
  StoryGoalKind.potatoes: 'potatoes',
  StoryGoalKind.food: 'food',
  StoryGoalKind.seeds: 'seeds',
  StoryGoalKind.escapes: 'escapes',
  StoryGoalKind.bossKills: 'boss_kills',
  StoryGoalKind.progress: 'progress',
  StoryGoalKind.power: 'power',
  StoryGoalKind.pestsAppeared: 'pests_appeared',
  StoryGoalKind.pestsCleared: 'pests_cleared',
  StoryGoalKind.potatoesDied: 'potatoes_died',
  StoryGoalKind.blocks: 'blocks',
  StoryGoalKind.potatoesTrained: 'potatoes_trained',
  StoryGoalKind.seedsBred: 'seeds_bred',
  StoryGoalKind.potatoesRevived: 'potatoes_revived',
  StoryGoalKind.action: 'action',
  StoryGoalKind.wait: 'wait',
};

const _$PotatoTypeEnumMap = {
  PotatoType.food: 'food',
  PotatoType.combat: 'combat',
  PotatoType.breeding: 'breeding',
  PotatoType.buff: 'buff',
};
