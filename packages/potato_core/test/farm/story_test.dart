import 'package:potato_core/potato_core.dart';
import 'package:test/test.dart';

import '../fixtures/sample_catalog.dart';
import '../fixtures/seeds.dart';

final _normal = plainSeed(PotatoType.food, Grade.normal);
const _tile = TilePos(12, 9);

/// A short story: two fields open the safe zone, a safe escape opens the
/// graveyard and pests, then a wait opens the danger zone and expansion.
Map<String, dynamic> _story() => {
  'version': 1,
  'locked': [
    'zone:sample_zone',
    'zone:sample_danger',
    'building:graveyard',
    'pests',
    'farm_expansion',
  ],
  'events': [
    {
      'id': 'two_fields',
      'goals': [
        {'kind': 'fields', 'count': 2},
      ],
      'unlocks': ['zone:sample_zone'],
      'food': 30,
      'seeds': [
        {'type': 'food', 'grade': 'rare', 'count': 2, 'level': 1},
      ],
    },
    {
      'id': 'first_escape',
      'goals': [
        {'kind': 'escapes', 'danger': false},
      ],
      'unlocks': ['building:graveyard', 'pests'],
    },
    {
      'id': 'rest',
      'goals': [
        {'kind': 'wait', 'count': 60},
      ],
      'unlocks': ['zone:sample_danger', 'farm_expansion'],
    },
  ],
};

void main() {
  late Catalog catalog;
  late FarmSimulation farm;

  setUp(() {
    catalog = sampleCatalogWith((files) => files['story'] = _story());
    farm = FarmSimulation.newFarm(catalog, seed: 1);
  });

  /// A free spot for a 1×1 field next to the starting one.
  TileRect secondField() {
    for (var y = 0; y < catalog.rules.farm.size; y++) {
      for (var x = 0; x < catalog.rules.farm.size; x++) {
        final rect = TileRect(origin: TilePos(x, y), width: 1, height: 1);
        if (farm.canPlace(rect)) return rect;
      }
    }
    throw StateError('no room');
  }

  TilePos? openableBlock() {
    final blocks = catalog.rules.farm.size ~/ catalog.rules.farm.blockSize;
    for (var y = 0; y < blocks; y++) {
      for (var x = 0; x < blocks; x++) {
        if (farm.canOpen(TilePos(x, y))) return TilePos(x, y);
      }
    }
    return null;
  }

  void escape(String zone) => farm.apply(
    FarmCommand.returnHome(
      food: 0,
      score: catalog.zones[zone]!.score,
      zone: zone,
    ),
  );

  test('a locked feature is refused until its event is done', () {
    expect(farm.zoneOpen('sample_zone'), isFalse);
    expect(farm.canBuildKind('graveyard'), isFalse);
    expect(farm.canBuildKind('training_ground'), isTrue, reason: 'not listed');
    expect(
      farm.apply(FarmCommand.depart(food: 0, zone: 'sample_zone')),
      FarmRejection.locked,
    );
    expect(
      farm.apply(
        FarmCommand.build(kind: 'graveyard', origin: const TilePos(2, 2)),
      ),
      FarmRejection.locked,
    );
    final block = openableBlock();
    if (block != null) {
      expect(
        farm.apply(FarmCommand.openBlock(block: block)),
        FarmRejection.locked,
      );
    }
  });

  test('the totem limit waits until a totem is open', () {
    expect(farm.totemsOpen, isTrue, reason: 'no totem is listed');
    final locked = sampleCatalogWith((files) {
      final story = _story();
      final totems = ['building:totem_growth', 'building:totem_harvest'];
      (story['locked'] as List).addAll(totems);
      (story['events'] as List).last['unlocks'].addAll(totems);
      files['story'] = story;
    });
    final closed = FarmSimulation.newFarm(locked, seed: 1)..food = 10000;
    expect(closed.totemsOpen, isFalse);
    closed.apply(const FarmCommand.unlockAll());
    expect(closed.totemsOpen, isTrue);
  });

  test('meeting the goals finishes the event, opens it and sends a letter', () {
    expect(farm.storyEventsOpen.map((e) => e.id), ['two_fields']);
    farm.takeEvents();
    final before = farm.seeds.counts.keys.toSet();

    expect(farm.apply(FarmCommand.makeField(rect: secondField())), isNull);
    expect(farm.storyDone.keys, ['two_fields']);
    expect(farm.zoneOpen('sample_zone'), isTrue);
    final events = farm.takeEvents();
    expect(
      events,
      contains(
        const FarmEvent.storyDone(
          event: 'two_fields',
          unlocks: ['zone:sample_zone'],
        ),
      ),
    );

    final letter = farm.mail.last;
    expect(letter.kind, MailKind.story);
    expect(letter.story, 'two_fields');
    expect(letter.food, 30);
    // Seeds go straight to the pouch, at the story level (2026-11-19,
    // 사용자: letters went unseen, and level 1 seeds are no use later).
    expect(letter.seeds, isEmpty);
    final rare = farm.seeds.counts.entries
        .where((e) => !before.contains(e.key))
        .toList();
    expect(rare.every((e) => e.key.grade == Grade.rare), isTrue);
    expect(rare.fold(0, (n, e) => n + e.value), 2);
    expect(rare.every((e) => e.key.level == farm.storyLevel), isTrue);
    final food = farm.food;
    expect(farm.apply(FarmCommand.claimMail(mailId: letter.id)), isNull);
    expect(farm.food, food + 30);

    expect(farm.storyEventsOpen.map((e) => e.id), ['first_escape']);
    expect(
      farm.apply(FarmCommand.depart(food: 0, zone: 'sample_zone')),
      isNull,
    );
  });

  test('a story letter with its gift untaken outlasts the mail limit', () {
    farm.apply(FarmCommand.makeField(rect: secondField()));
    final story = farm.mail.last;
    expect(story.kind, MailKind.story);
    expect(story.hasGift, isTrue);

    // Each statue built sends a letter; the oldest others make way.
    farm.food = 100000;
    final keep = catalog.rules.mail.keep;
    for (var i = 0; i < keep + 2; i++) {
      final rect = secondField();
      expect(
        farm.apply(FarmCommand.build(kind: 'statue', origin: rect.origin)),
        isNull,
      );
    }
    expect(farm.mail, hasLength(keep));
    expect(farm.mail.first.id, story.id, reason: 'kept, though oldest');

    farm.apply(FarmCommand.claimMail(mailId: story.id));
    farm.apply(FarmCommand.build(kind: 'statue', origin: secondField().origin));
    expect(farm.mail.any((m) => m.id == story.id), isFalse);
  });

  test('later events wait for earlier ones; a wait counts from then', () {
    farm.apply(FarmCommand.makeField(rect: secondField()));
    escape('sample_zone');
    expect(farm.storyDone.keys, ['two_fields', 'first_escape']);
    expect(farm.canBuildKind('graveyard'), isTrue);

    farm.runSteps(59);
    expect(farm.storyDone.containsKey('rest'), isFalse);
    farm.step();
    expect(farm.storyDone.keys.last, 'rest');
    expect(farm.zoneOpen('sample_danger'), isTrue);
    expect(farm.isUnlocked(StoryUnlock.farmExpansion), isTrue);
    expect(farm.storyEventsOpen, isEmpty);
  });

  test('a failed run and a run to a danger zone do not count as safe', () {
    farm.apply(FarmCommand.makeField(rect: secondField()));
    farm.apply(const FarmCommand.returnHome(food: 0, zone: 'sample_zone'));
    expect(farm.storyDone.containsKey('first_escape'), isFalse);
    escape('sample_danger');
    expect(farm.storyDone.containsKey('first_escape'), isFalse);
    expect(farm.totals.escapes, {'sample_danger': 1});
    escape('sample_zone');
    expect(farm.storyDone.containsKey('first_escape'), isTrue);
  });

  test('no pests appear before the story opens them', () {
    final sure = sampleCatalogWith((files) {
      files['story'] = _story();
      ((rulesOf(files)['pests'] as Map)['blight'] as Map)['chance'] = 1.0;
    });
    final farm = FarmSimulation.newFarm(sure, seed: 1)..seeds.add(_normal, 1);
    farm.apply(FarmCommand.plant(fieldId: 1, tile: _tile, seed: _normal));
    final check = sure.rules.pests.checkEverySeconds;
    farm.runSteps(check * 3);
    expect(farm.totals.pestsAppeared, 0);

    farm.apply(const FarmCommand.unlockAll());
    farm.runSteps(check);
    expect(farm.totals.pestsAppeared, 1, reason: 'certain once open');
  });

  test('done events and their unlocks survive a save', () {
    farm.apply(FarmCommand.makeField(rect: secondField()));
    final json = FarmDocument.of(farm).toJson();
    final loaded = FarmDocument.decode(json).toSimulation(catalog);
    expect(loaded.storyDone, farm.storyDone);
    expect(loaded.zoneOpen('sample_zone'), isTrue);
    expect(loaded.canBuildKind('graveyard'), isFalse);
    expect(loaded.mail.last.story, 'two_fields');
  });

  test('a save from before the chapters picks them up where its runs got '
      'to (2026-11-22)', () {
    final chapters = sampleCatalogWith((files) {
      final story = files['story']! as Map<String, dynamic>;
      story['retired'] = ['old_chapter'];
      story['locked'] = ['zone:sample_danger', 'pests'];
      story['events'] = [
        {
          'id': 'one',
          'goals': [
            {'kind': 'fields', 'count': 9},
          ],
          'unlocks': ['pests'],
        },
        {
          'id': 'boss',
          'goals': [
            {'kind': 'boss_kills', 'zone': 'sample_zone', 'count': 1},
          ],
          'unlocks': ['zone:sample_danger'],
        },
        {
          'id': 'after_boss',
          'goals': [
            {'kind': 'fields', 'count': 9},
          ],
        },
      ];
    });
    final farm = FarmSimulation.newFarm(chapters, seed: 1);
    farm.totals.bossKills['sample_zone'] = 1;
    final json = FarmDocument.of(farm).toJson()
      ..['story_done'] = {'old_chapter': 3};
    final loaded = FarmDocument.decode(json).toSimulation(chapters);
    expect(loaded.storyDone.keys, unorderedEquals(['one', 'boss']));
    expect(loaded.isUnlocked('pests'), isTrue, reason: 'the one before');
    expect(loaded.isUnlocked('zone:sample_danger'), isTrue);
    expect(loaded.takeEvents().whereType<StoryDone>(), isEmpty);
    // A save on the chapters already stays as it is, and so do events
    // this build does not know (a newer build's).
    final fresh = FarmSimulation.newFarm(chapters, seed: 1);
    fresh.totals.bossKills['sample_zone'] = 1;
    final again = FarmDocument.decode(
      FarmDocument.of(fresh).toJson()..['story_done'] = {'newer': 2},
    ).toSimulation(chapters);
    expect(again.storyDone, {'newer': 2});
  });

  test('a farm saved before the story keeps everything open', () {
    final json = FarmDocument.of(farm).toJson()
      ..['format_version'] = 5
      ..remove('story_skipped');
    final loaded = FarmDocument.decode(json).toSimulation(catalog);
    expect(loaded.storySkipped, isTrue);
    expect(loaded.zoneOpen('sample_danger'), isTrue);
    expect(loaded.canBuildKind('graveyard'), isTrue);
    loaded.apply(FarmCommand.makeField(rect: secondField()));
    expect(loaded.storyDone, isEmpty, reason: 'no story events');
  });

  test('unlock all opens everything and stops the story', () {
    expect(farm.apply(const FarmCommand.unlockAll()), isNull);
    expect(farm.zoneOpen('sample_danger'), isTrue);
    expect(farm.storyEventsOpen, isEmpty);
    expect(
      farm.apply(const FarmCommand.unlockAll()),
      FarmRejection.nothingToClaim,
    );
  });

  test('a developer can finish an event at once, out of order', () {
    expect(
      farm.apply(const FarmCommand.finishStory(event: 'first_escape')),
      isNull,
    );
    expect(farm.storyDone.keys, ['first_escape']);
    expect(farm.isUnlocked(StoryUnlock.pests), isTrue);
    expect(farm.takeEvents().whereType<StoryDone>().single.unlocks, [
      'building:graveyard',
      'pests',
    ]);
    expect(
      farm.apply(const FarmCommand.finishStory(event: 'first_escape')),
      FarmRejection.nothingToClaim,
    );
    expect(
      farm.apply(const FarmCommand.finishStory(event: 'ghost')),
      FarmRejection.nothingToClaim,
    );
  });

  test('finishing a boss goal at once counts the boss (2026-11-22)', () {
    final boss = sampleCatalogWith((files) {
      final story = files['story']! as Map<String, dynamic>;
      story['locked'] = ['zone:sample_danger'];
      story['events'] = [
        {
          'id': 'boss',
          'goals': [
            {'kind': 'boss_kills', 'zone': 'sample_zone', 'count': 1},
          ],
        },
      ];
    });
    final farm = FarmSimulation.newFarm(boss, seed: 1);
    expect(farm.zoneOpen('sample_danger'), isFalse);
    expect(farm.apply(const FarmCommand.finishStory(event: 'boss')), isNull);
    expect(farm.totals.bossKills, {'sample_zone': 1});
    expect(farm.zoneOpen('sample_danger'), isTrue);
  });

  test('goals already met finish a chain of events at once', () {
    final quick = sampleCatalogWith((files) {
      files['story'] = {
        'version': 1,
        'locked': ['pests'],
        'events': [
          {'id': 'a'},
          {
            'id': 'b',
            'goals': [
              {'kind': 'buildings', 'building': 'potato_cellar'},
            ],
            'unlocks': ['pests'],
          },
        ],
      };
    });
    final fresh = FarmSimulation.newFarm(quick, seed: 1)..step();
    expect(fresh.storyDone.keys, ['a', 'b']);
    expect(fresh.isUnlocked(StoryUnlock.pests), isTrue);
  });

  test('seeds in the pouch count by type (2026-11-19: chapter 4)', () {
    final buff = sampleCatalogWith((files) {
      files['story'] = {
        'version': 1,
        'locked': ['pests'],
        'events': [
          {
            'id': 'buff_seed',
            'goals': [
              {'kind': 'seeds', 'type': 'buff'},
            ],
            'unlocks': ['pests'],
          },
        ],
      };
    });
    final fresh = FarmSimulation.newFarm(buff, seed: 1);
    final goal = buff.story.events.single.goals.single;
    fresh
      ..seeds.add(plainSeed(PotatoType.food), 3)
      ..step();
    expect(fresh.storyGoalCount(goal), 0);
    expect(fresh.storyDone, isEmpty);
    fresh
      ..seeds.add(plainSeed(PotatoType.buff))
      ..step();
    expect(fresh.storyDone.keys, ['buff_seed']);
  });

  test('a story bug stays with little stored, and blocks opened count '
      '(2026-11-19: chapter 2)', () {
    final story = sampleCatalogWith((files) {
      files['story'] = {
        'version': 1,
        'locked': ['pests'],
        'events': [
          {
            'id': 'bugs',
            'goals': [
              {'kind': 'fields', 'count': 1},
            ],
            'unlocks': ['pests'],
            'pest': true,
          },
          {
            'id': 'wider',
            'goals': [
              {'kind': 'blocks', 'count': 1},
            ],
          },
        ],
      };
    });
    final fresh = FarmSimulation.newFarm(story, seed: 1)..food = 100000;
    final field = fresh.fields.first;
    fresh.seeds.add(_normal);
    expect(
      fresh.apply(
        FarmCommand.plant(
          fieldId: field.id,
          tile: field.rect.origin,
          seed: _normal,
        ),
      ),
      isNull,
    );
    fresh.step();
    expect(fresh.storyDone.keys, contains('bugs'));
    expect(field.pest?.kind, PestKind.bug);
    expect(field.stored, lessThan(story.rules.pests.bug.storedPerBug));
    for (var i = 0; i < 20; i++) {
      fresh.step();
    }
    expect(field.pest?.stays, isTrue, reason: 'stays until cleared');
    expect(fresh.storyDone.keys, isNot(contains('wider')));

    final blocks = story.rules.farm.size ~/ story.rules.farm.blockSize;
    final block = [
      for (var y = 0; y < blocks; y++)
        for (var x = 0; x < blocks; x++) TilePos(x, y),
    ].firstWhere(fresh.canOpen);
    expect(fresh.apply(FarmCommand.openBlock(block: block)), isNull);
    fresh.step();
    expect(fresh.storyDone.keys, contains('wider'));
  });

  test('the story level is the lowest level of the strongest open region', () {
    expect(farm.storyLevel, 1, reason: 'nothing open yet');
    farm.apply(FarmCommand.makeField(rect: secondField()));
    final zone = catalog.zones['sample_zone']!;
    expect(farm.storyLevel, zone.levelMin ?? zone.score);
  });

  test('Claire and Kevin work the farm once the story opens them, at the '
      'story level, unsaved and never counted (2026-11-19)', () {
    final story = sampleCatalogWith((files) {
      files['story'] = {
        'version': 1,
        'locked': ['helpers', 'pests'],
        'events': [
          {
            'id': 'chapter_2',
            'goals': [
              {'kind': 'fields', 'count': 2},
            ],
            'unlocks': ['helpers', 'pests'],
          },
        ],
      };
    });
    final fresh = FarmSimulation.newFarm(story, seed: 1)..food = 100000;
    expect(fresh.helpers, isEmpty);

    TileRect free() {
      for (var y = 0; y < story.rules.farm.size; y++) {
        for (var x = 0; x < story.rules.farm.size; x++) {
          final rect = TileRect(origin: TilePos(x, y), width: 1, height: 1);
          if (fresh.canPlace(rect)) return rect;
        }
      }
      throw StateError('no room');
    }

    expect(fresh.apply(FarmCommand.makeField(rect: free())), isNull);
    expect(fresh.helpers.keys, StoryHelper.values);
    final claire = fresh.helpers[StoryHelper.claire]!;
    expect(claire.potato.level, fresh.storyLevel);
    expect(claire.potato.abilities, isEmpty);
    expect(fresh.helpers[StoryHelper.kevin]!.potato.abilities, isEmpty);
    expect(fresh.guards, isEmpty);
    expect(fresh.countOf(PotatoType.combat), 0);
    expect(fresh.upkeepPerHour, 0);

    // They do no work for now (2026-11-20, 사용자): a pest stays.
    final field = fresh.fields.first;
    fresh.seeds.add(_normal);
    fresh.apply(
      FarmCommand.plant(
        fieldId: field.id,
        tile: field.rect.origin,
        seed: _normal,
      ),
    );
    field.pest = Pest(kind: PestKind.blight, stays: true);
    for (var i = 0; i < 3000; i++) {
      fresh.step();
    }
    expect(fresh.totals.pestsClearedByGuards, 0);
    expect(fresh.autoHarvestPerHour, 0);
    expect(fresh.pestBalance().clearing, 0);

    // Not saved; made again from the story on load.
    final saved = FarmDocument.of(fresh);
    expect(saved.guards, isEmpty);
    expect(saved.toSimulation(story).helpers.keys, StoryHelper.values);
  });

  group('story data checks', () {
    List<String> issuesWith(Map<String, dynamic> story) {
      final files = sampleCatalogFiles()..['story'] = story;
      return [
        for (final issue in Catalog.load(files).issues)
          '${issue.path}: ${issue.message}',
      ];
    }

    test('a locked key no event opens', () {
      expect(
        issuesWith({
          'version': 1,
          'locked': ['pests'],
        }),
        ['locked[0]: no event unlocks "pests"'],
      );
    });

    test('unknown keys, buildings and zones', () {
      expect(
        issuesWith({
          'version': 1,
          'events': [
            {
              'id': 'a',
              'unlocks': ['flying', 'building:castle', 'zone:moon'],
            },
          ],
        }),
        [
          'events[0].unlocks[0]: unknown unlock "flying"',
          'events[0].unlocks[1]: no building "castle"',
          'events[0].unlocks[2]: no zone "moon"',
        ],
      );
    });

    test('notes are read and ignored; a misspelt key is an error', () {
      expect(
        issuesWith({
          'version': 1,
          'note': 'for people',
          'events': [
            {'id': 'a', 'note': 'why this event is here'},
          ],
        }),
        isEmpty,
      );
      final typo = issuesWith({
        'version': 1,
        'events': [
          {
            'id': 'a',
            'unlock': ['pests'],
          },
        ],
      });
      expect(typo.single, contains('unlock'));
      final goalTypo = issuesWith({
        'version': 1,
        'events': [
          {
            'id': 'a',
            'goals': [
              {'kind': 'fields', 'cout': 3},
            ],
          },
        ],
      });
      expect(goalTypo.single, contains('cout'));
    });

    test('an event may only follow earlier ones', () {
      expect(
        issuesWith({
          'version': 1,
          'events': [
            {
              'id': 'a',
              'after': ['b'],
            },
            {'id': 'b'},
            {'id': 'b'},
          ],
        }),
        [
          'events[0].after[0]: no earlier event "b"',
          'events[2].id: duplicate "b"',
        ],
      );
    });
  });
}
