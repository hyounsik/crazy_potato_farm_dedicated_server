import 'dart:math' as math;
import 'dart:convert';

import 'package:potato_core/potato_core.dart';
import 'package:test/test.dart';

import '../fixtures/sample_catalog.dart';

void main() {
  late Catalog catalog;

  setUpAll(() {
    // The sample data plus an empty, unturned zone for exact situations.
    final files = sampleCatalogFiles();
    final zones =
        (files['zones']! as Map<String, dynamic>)['zones'] as List<Object?>;
    final open = jsonDecode(jsonEncode(zones.first)) as Map<String, dynamic>;
    open['id'] = 'open';
    open.remove('clear_opens');
    open['map'] = {
      'size': 20,
      'entry': {'x': 10, 'y': 10},
      'clear_radius': 1,
      'rotate': false,
      'scatter': {'count': 0},
    };
    (open['enemies'] as Map)['count'] = 0;
    (open['enemies'] as Map)['packs'] = 0;
    (open['gathering'] as Map)['count'] = 0;
    zones.add(open);
    // The open map with one ranged elite that charges (2026-11-22).
    ((files['enemies']! as Map<String, dynamic>)['enemies'] as List<Object?>)
        .add({
          'id': 'elite',
          'temper': 'aggressive',
          'attack': 'ranged',
          'max_hp': 50,
          'radius': 0.27,
          'damage': 1,
          'attack_interval': 100,
          'range': 3,
          'bullet_speed': 5,
          'charge': {
            'every_seconds': 6,
            'telegraph_seconds': 0.5,
            'speed': 6,
            'distance': 4,
            'damage': 9,
          },
        });
    final eliteZone = jsonDecode(jsonEncode(open)) as Map<String, dynamic>;
    eliteZone['id'] = 'elite_open';
    (eliteZone['enemies'] as Map)['elites'] = [
      {'enemy': 'elite', 'count': 1},
    ];
    zones.add(eliteZone);
    // The same open map as a danger zone with two exits, both open.
    final danger = jsonDecode(jsonEncode(open)) as Map<String, dynamic>;
    danger['id'] = 'danger_open';
    (danger['map'] as Map)['exits'] = [
      {'x': 16, 'y': 10},
      {'x': 3, 'y': 10},
    ];
    danger['danger'] = {
      'open_exits': 2,
      'reveal_seconds': 60,
      'exit_radius': 0.9,
      'countdown_seconds': 5,
      'wait_sight_multiplier': 2,
      'hungry_damage_per_second': 10,
    };
    zones.add(danger);
    // The same with one clone walking in (at the entry: there are no sites).
    final cloneZone = jsonDecode(jsonEncode(danger)) as Map<String, dynamic>;
    cloneZone['id'] = 'clone_open';
    (cloneZone['danger'] as Map)
      ..['clones_at_start'] = 1
      ..['clones_max'] = 1;
    zones.add(cloneZone);
    // The open map under mud, and under ice (2026-11-03).
    for (final floor in ['mud', 'ice']) {
      final zone = jsonDecode(jsonEncode(open)) as Map<String, dynamic>;
      zone['id'] = '${floor}_open';
      (zone['map'] as Map)['terrain'] = [
        {
          'type': 'floor',
          'center': {'x': 10, 'y': 10},
          'area': 400,
          'floor': floor,
        },
      ];
      zones.add(zone);
    }
    // Combat seeds, which a fallen combat potato leaves.
    ((files['items']! as Map<String, dynamic>)['items'] as List<Object?>).add({
      'id': 'seed_combat_normal',
      'kind': 'seed',
      'stack': 1,
      'seed': {'type': 'combat', 'grade': 'normal'},
    });
    // A gun that never reaches, so only companions fight.
    ((files['weapons']! as Map<String, dynamic>)['weapons'] as List<Object?>)
        .add({
          'id': 'blank',
          'range': 0.01,
          'interval': 1,
          'damage': 1,
          'bullet_speed': 1,
        });
    // A small map with one ring clearing (the boss area), no other enemies.
    final bossZone = jsonDecode(jsonEncode(open)) as Map<String, dynamic>;
    bossZone['id'] = 'boss_open';
    bossZone['map'] = {
      'size': 24,
      'entry': {'x': 2, 'y': 12},
      'clear_radius': 1,
      'rotate': false,
      'terrain': [
        {
          'type': 'ring',
          'center': {'x': 14, 'y': 12},
          'radius': 5,
          'thickness': 1,
          'facing': {'x': -1, 'y': 0},
          'gap': 3,
        },
      ],
      'scatter': {'count': 0},
    };
    zones.add(bossZone);
    // The same clearing guarded by a zone boss with every new pattern
    // (2026-10-23), each far off until a test brings it on.
    ((files['enemies']! as Map<String, dynamic>)['enemies'] as List<Object?>)
        .add({
          'id': 'zone_boss',
          'temper': 'aggressive',
          'attack': 'melee',
          'max_hp': 400,
          'radius': 0.45,
          'damage': 1,
          'attack_interval': 100,
          'reach': 0.2,
          'boss': {
            'charge_telegraph_seconds': 0.5,
            'charge_speed': 6,
            'charge_distance': 1,
            'charge_damage': 5,
            'charge_chain': {'every_seconds': 100, 'count': 3},
            'spin_charge': {'every_seconds': 100, 'count': 2, 'width': 3},
            'jump': {
              'every_seconds': 100,
              'air_seconds': 2,
              'lock_seconds': 0.7,
              'radius': 1,
              'damage': 20,
            },
            'spiral': {
              'every_seconds': 100,
              'seconds': 1,
              'arms': 3,
              'turns_per_second': 0.5,
              'out_speed': 2,
              'puff_every_seconds': 0.25,
              'puff_radius': 0.5,
              'puff_seconds': 2,
              'damage_per_second': 4,
            },
            'summon': {
              'every_seconds': 100,
              'enemy': 'biter',
              'count': 4,
              'max_alive': 6,
            },
            'burrow': {
              'every_seconds': 100,
              'follow_seconds': 1,
              'lock_seconds': 0.7,
              'follow_ups': 2,
              'follow_up_lock_seconds': 0.4,
              'radius': 0.6,
              'damage': 10,
            },
            'clouds': [
              {
                'every_seconds': 100,
                'radius': 2,
                'seconds': 3,
                'spread_seconds': 1,
                'damage_per_second': 4,
              },
              {
                'every_seconds': 100,
                'radius': 1,
                'seconds': 3,
                'spread_seconds': 1,
                'damage_per_second': 4,
                'fan_degrees': 60,
              },
              {
                'every_seconds': 100,
                'radius': 2,
                'seconds': 1,
                'spread_seconds': 0.2,
                'damage_per_second': 4,
                'fan_degrees': 90,
                'behind': true,
              },
            ],
            'shots': [
              {
                'every_seconds': 100,
                'bullets': 5,
                'spread_degrees': 60,
                'damage': 3,
                'speed': 5,
                'range': 4,
              },
            ],
          },
        });
    final zoneBoss = jsonDecode(jsonEncode(bossZone)) as Map<String, dynamic>;
    zoneBoss['id'] = 'zone_boss_open';
    zoneBoss['boss'] = <String, dynamic>{
      ...(zoneBoss['boss'] as Map<String, dynamic>),
      'enemy': 'zone_boss',
    };
    zones.add(zoneBoss);
    // An open map with one plateau to the east, reached by one ramp.
    final hillZone = jsonDecode(jsonEncode(open)) as Map<String, dynamic>;
    hillZone['id'] = 'hill_open';
    hillZone['map'] = {
      'size': 20,
      'entry': {'x': 3, 'y': 10},
      'clear_radius': 1,
      'rotate': false,
      'terrain': [
        {
          'type': 'plateau',
          'center': {'x': 14, 'y': 10},
          'area': 60,
          'ramps': 1,
        },
      ],
      'scatter': {'count': 0},
    };
    zones.add(hillZone);
    // Run-only abilities for the companion tests.
    final abilities =
        (files['potato_abilities']! as Map<String, dynamic>)['abilities']
            as List<Object?>;
    Map<String, Object?> effect(
      String target,
      String kind,
      Map<String, Object?> rest,
    ) => {'context': 'explore', 'target': target, 'kind': kind, ...rest};
    abilities.addAll([
      // Active skills (2026-11-10).
      {
        'id': 'combat.zap',
        'pool': 'combat',
        'rarity': 'very_low',
        'effects': [
          effect('self', 'active', {
            'interval_sec': 20,
            'action': 'lightning',
            'value': 3,
          }),
        ],
      },
      {
        'id': 'buff.raise',
        'pool': 'buff',
        'rarity': 'very_low',
        'effects': [
          effect('self', 'active', {
            'interval_sec': 60,
            'action': 'heal',
            'value': 0.5,
          }),
        ],
      },
      {
        'id': 'food.pop',
        'pool': 'food',
        'rarity': 'very_low',
        'effects': [
          effect('self', 'active', {
            'interval_sec': 60,
            'action': 'burst',
            'value': 5,
          }),
        ],
      },
      {
        'id': 'combat.fury',
        'pool': 'combat',
        'rarity': 'very_low',
        'effects': [
          effect('self', 'stat', {
            'stat': 'unit.attack',
            'op': 'mul',
            'value': 1.5,
            'condition': {'type': 'hp_below', 'ratio': 0.5},
          }),
        ],
      },
      {
        'id': 'buff.rally',
        'pool': 'buff',
        'rarity': 'very_low',
        'effects': [
          effect('party', 'stat', {
            'stat': 'unit.attack',
            'op': 'mul',
            'value': 1.2,
          }),
          effect('party', 'periodic', {
            'interval_sec': 5,
            'action': 'heal_percent',
            'value': 10,
          }),
        ],
      },
      {
        'id': 'food.loud',
        'pool': 'food',
        'rarity': 'very_low',
        'effects': [
          effect('self', 'periodic', {
            'interval_sec': 5,
            'action': 'say',
            'text': 'eek',
          }),
          effect('self', 'periodic', {
            'interval_sec': 5,
            'action': 'aggro_pulse',
          }),
        ],
      },
    ]);
    (((files['rules']! as Map<String, dynamic>)['raid'] as Map)['clones']
          as Map)
      ..['versus_player_damage'] = 0.25
      ..['versus_max_hit'] = 0.9;
    final result = Catalog.load(files);
    expect(result.issues, isEmpty);
    catalog = result.catalog!;
  });

  RaidSimulation openRun({
    int food = 100,
    List<CompanionStart> team = const [],
  }) => RaidSimulation.start(
    catalog: catalog,
    zone: 'open',
    seed: 1,
    food: food,
    companions: team,
  );

  void runFor(RaidSimulation run, double seconds) {
    final steps = (seconds / run.stepSeconds).round();
    for (var i = 0; i < steps && run.outcome == null; i++) {
      run.step();
    }
  }

  RaidEnemy addEnemy(RaidSimulation run, String kind, Vec2 at) {
    final data = catalog.enemies[kind]!;
    final enemy = RaidEnemy(
      id: 1000 + run.enemies.length,
      position: at,
      radius: data.radius,
      maxHp: data.maxHp,
      kind: kind,
      home: at,
    );
    run.enemies.add(enemy);
    return enemy;
  }

  test('an enemy\'s view keeps what the screen draws (2026-10-28)', () {
    final enemy = RaidEnemy(
      id: 7,
      position: const Vec2(3.123456, 4.987654),
      radius: 0.4,
      maxHp: 30,
      hp: 12.3456,
      kind: 'rat',
      home: const Vec2(1, 1),
      target: 99,
      attackCooldown: 0.4567,
      telegraphLeft: 0.3,
      chargeDirection: const Vec2(0, 1),
    );
    final view = enemy.toViewJson();
    expect(view.containsKey('home'), isFalse);
    expect(view.containsKey('wander_goal'), isFalse);
    expect(view.containsKey('target'), isFalse);
    final back = RaidEnemy.fromJson(
      jsonDecode(jsonEncode(view)) as Map<String, dynamic>,
    );
    expect(back.position.x, closeTo(3.123, 1e-9));
    expect(back.hp, closeTo(12.35, 1e-9));
    expect(back.attackCooldown, closeTo(0.46, 1e-9));
    expect(back.isTelegraphing, isTrue);
    expect(back.chargeDirection, const Vec2(0, 1));
    expect(back.home, back.position, reason: 'at rest where it stands');
    expect(
      jsonEncode(view).length,
      lessThan(jsonEncode(enemy.toJson()).length ~/ 2),
    );
  });

  group('a new run', () {
    test('fills the zone the same way for the same seed', () {
      RaidSimulation start() => RaidSimulation.start(
        catalog: catalog,
        zone: 'sample_zone',
        seed: 42,
        food: 50,
      );
      final run = start();
      expect(jsonEncode(run.toJson()), jsonEncode(start().toJson()));

      final zone = catalog.zones['sample_zone']!;
      expect(run.enemies.length, greaterThan(zone.enemies.count));
      expect(run.piles, isNotEmpty);
      expect(run.bag.countOf('food'), 50);
      final entry = Vec2(run.map.entry.x + 0.5, run.map.entry.y + 0.5);
      expect(run.player.position, entry);
      for (final enemy in run.enemies) {
        expect(
          enemy.position.distanceTo(entry),
          greaterThanOrEqualTo(zone.enemies.keepAway),
        );
        expect(run.map.overlapsCircle(enemy.position, 0.35), isFalse);
      }
    });

    test('rejects an unknown zone', () {
      expect(
        () => RaidSimulation.start(catalog: catalog, zone: 'nowhere', seed: 1),
        throwsArgumentError,
      );
    });
  });

  test('the stick moves the player at walking speed', () {
    final run = openRun()..setMove(const Vec2(1, 0));
    final start = run.player.position;
    runFor(run, 1);
    final speed = catalog.rules.raid.player.speed;
    expect(run.player.position.x - start.x, closeTo(speed, speed * 0.05));
    expect(run.player.position.y, start.y);
  });

  group('floors (2026-11-03)', () {
    RaidSimulation floorRun(String floor) => RaidSimulation.start(
      catalog: catalog,
      zone: '${floor}_open',
      seed: 1,
      food: 100,
    );
    final floors = FloorRulesData();

    test('mud slows the walk', () {
      final run = floorRun('mud')..setMove(const Vec2(1, 0));
      final start = run.player.position;
      runFor(run, 1);
      final speed = catalog.rules.raid.player.speed * floors.mudSpeed;
      expect(
        run.map.floorAt(start.x.floor() + 1, start.y.floor()),
        MapFloor.mud,
      );
      expect(run.player.position.x - start.x, closeTo(speed, speed * 0.05));
    });

    test('ice slides on a little after letting go, then stops', () {
      final run = floorRun('ice')..setMove(const Vec2(1, 0));
      runFor(run, 1);
      run.setMove(Vec2.zero);
      final letGo = run.player.position;
      runFor(run, 0.2);
      final slid = run.player.position.x - letGo.x;
      expect(slid, greaterThan(0.1));
      runFor(run, 2);
      final stopped = run.player.position;
      runFor(run, 0.5);
      expect(run.player.position.distanceTo(stopped), lessThan(0.01));
    });

    test('a dash goes as far on mud as anywhere', () {
      final plain = openRun()..setMove(const Vec2(1, 0));
      final mud = floorRun('mud')..setMove(const Vec2(1, 0));
      final starts = [plain.player.position, mud.player.position];
      for (final run in [plain, mud]) {
        run.apply(const Dash());
        runFor(run, catalog.rules.raid.player.dashSeconds);
      }
      expect(
        mud.player.position.x - starts[1].x,
        closeTo(plain.player.position.x - starts[0].x, 0.05),
      );
    });
  });

  test('food is eaten as time passes', () {
    final run = openRun();
    runFor(run, 10);
    final perSecond = catalog.rules.raid.food.perSecond;
    expect(run.bag.countOf('food'), closeTo(100 - perSecond * 10, 1));
  });

  test('out of food too long, the player walks home', () {
    final run = openRun(food: 0)..setMove(const Vec2(1, 0));
    final rules = catalog.rules.raid.food;
    runFor(run, rules.hungryReturnSeconds - 1);
    expect(run.outcome, isNull);
    runFor(run, 2);
    expect(run.outcome, RaidOutcome.starved);
    expect(run.takeEvents().last, isA<RaidEnded>());
  });

  test('going home ends the run with the bag', () {
    final run = openRun(food: 30);
    expect(run.apply(const GoHome()), isNull);
    expect(run.outcome, RaidOutcome.wentHome);
    expect(run.result!.items.single.count, 30);
    expect(run.apply(const Dash()), RaidRejection.over);
    final tick = run.tick;
    run.step();
    expect(run.tick, tick, reason: 'a finished run does not move on');
  });

  test('auto-aim fights off an enemy that charges in', () {
    final run = openRun();
    final biter = addEnemy(
      run,
      'biter',
      run.player.position + const Vec2(2, 0),
    );
    runFor(run, 10);
    expect(run.enemies, isNot(contains(biter)));
    final events = run.takeEvents();
    expect(events.whereType<EnemyDefeated>().single.enemy, biter.id);
  });

  test('a passive enemy stays calm until it is hit', () {
    final run = openRun();
    // Inside the enemy's sight but outside the weapon's reach.
    final brute = addEnemy(
      run,
      'brute',
      run.player.position + const Vec2(2.6, 0),
    );
    runFor(run, 3);
    expect(brute.target, isNull);
    expect(run.player.hp, run.player.maxHp);
  });

  test('an aggressive enemy hurts the player in reach', () {
    final run = openRun();
    // Swap in a weapon too weak to win, so the hit lands.
    addEnemy(run, 'brute', run.player.position + const Vec2(0.6, 0)).target =
        run.player.id;
    runFor(run, 2);
    expect(run.player.hp, lessThan(run.player.maxHp));
  });

  test('a dash moves fast, is unhurtable, then cools down', () {
    final run = openRun()..setMove(const Vec2(0, 1));
    final start = run.player.position;
    expect(run.apply(const Dash()), isNull);
    expect(run.apply(const Dash()), RaidRejection.dashNotReady);
    final spec = catalog.rules.raid.player;
    runFor(run, spec.dashSeconds);
    expect(run.player.position.y - start.y, closeTo(spec.dashDistance, 0.15));
    runFor(run, spec.dashCooldownSeconds);
    expect(run.apply(const Dash()), isNull);
  });

  test('a charging gun aims only once it is ready: interval, then aim', () {
    final run = RaidSimulation.start(
      catalog: catalog,
      zone: 'open',
      seed: 1,
      food: 100,
    );
    run.player.weapon = 'charge';
    final gun = catalog.weapons['charge']!;
    final target = addEnemy(
      run,
      'brute',
      run.player.position + const Vec2(2, 0),
    )..hp = 1e9;
    final shots = <double>[];
    final seen = <int>{};
    var time = 0.0;
    final dt = catalog.rules.raid.stepMillis / 1000;
    while (shots.length < 3 && time < 10) {
      run.step();
      time += dt;
      target.position = run.player.position + const Vec2(2, 0);
      for (final bullet in run.bullets) {
        if (bullet.owner == run.player.id && seen.add(bullet.id)) {
          shots.add(time);
        }
      }
    }
    expect(shots, hasLength(3));
    expect(shots.first, closeTo(gun.aimSeconds, 0.1));
    expect(shots[2] - shots[1], closeTo(gun.interval + gun.aimSeconds, 0.1));
  });

  group('loot', () {
    RaidPile addPile(RaidSimulation run, Vec2 at, List<ItemStack> items) {
      final pile = RaidPile(
        id: 2000 + run.piles.length,
        position: at,
        kind: PileKind.bundle,
        loot: LootPile(items),
      );
      run.piles.add(pile);
      return pile;
    }

    test('a pile next to the player can be taken', () {
      final run = openRun(food: 10);
      final pile = addPile(run, run.player.position + const Vec2(0.3, 0), [
        ItemStack('seed_food_rare', 1),
        ItemStack('material', 5),
      ]);
      expect(run.pileNear(), pile);
      expect(run.apply(TakeAllLoot(pile.id)), isNull);
      expect(run.bag.countOf('seed_food_rare'), 1);
      expect(run.piles, isNot(contains(pile)), reason: 'empty bundles go');
    });

    test('far piles are refused; a full bag swaps', () {
      final run = openRun(food: 10);
      final far = addPile(run, run.player.position + const Vec2(3, 0), [
        ItemStack('material', 1),
      ]);
      expect(run.pileNear(), isNull);
      expect(run.apply(TakeLoot(far.id, 0)), RaidRejection.tooFar);

      for (var i = 0; i < run.bag.capacity; i++) {
        run.bag.slots[i] = ItemStack('seed_food_normal', 1);
      }
      final near = addPile(run, run.player.position, [
        ItemStack('seed_food_rare', 1),
      ]);
      expect(run.apply(TakeLoot(near.id, 0)), RaidRejection.bagFull);
      expect(run.apply(SwapLoot(near.id, 0, 3)), isNull);
      expect(run.bag.slots[3]!.item, 'seed_food_rare');
      expect(near.loot.items.single.item, 'seed_food_normal');
    });

    test('items on the floor are picked up by walking over them', () {
      final run = openRun(food: 10)..setMove(const Vec2(1, 0));
      run.floorItems.add(
        RaidFloorItem(
          id: 3000,
          position: run.player.position + const Vec2(1, 0),
          stack: ItemStack('material', 4),
        ),
      );
      runFor(run, 1);
      expect(run.floorItems, isEmpty);
      expect(run.bag.countOf('material'), 4);
      expect(run.takeEvents().whereType<ItemPicked>(), hasLength(1));
    });
  });

  test('a food potato tags along and makes food', () {
    const potato = CompanionStart(
      potatoId: 7,
      type: PotatoType.food,
      grade: Grade.normal,
    );
    final alone = openRun();
    final together = openRun(team: [potato])..setMove(const Vec2(1, 0));
    alone.setMove(const Vec2(1, 0));
    runFor(alone, 10);
    runFor(together, 10);

    final made = catalog.rules.raid.companion.producePerSecond * 10;
    expect(
      together.bag.countOf('food') - alone.bag.countOf('food'),
      closeTo(made, 1),
    );
    final companion = together.companions.single;
    expect(
      companion.position.distanceTo(together.player.position),
      lessThan(2),
    );
    together.apply(const GoHome());
    expect(together.result!.companions.single, (
      potatoId: 7,
      down: false,
      gone: false,
    ));
  });

  test('saving mid-run and going on equals never stopping', () {
    RaidSimulation start() => RaidSimulation.start(
      catalog: catalog,
      zone: 'sample_zone',
      seed: 9,
      food: 80,
      companions: const [
        CompanionStart(potatoId: 3, type: PotatoType.food, grade: Grade.rare),
      ],
    );
    void drive(RaidSimulation run, int from, int to) {
      for (var i = from; i < to; i++) {
        run.setMove(Vec2(i % 120 < 60 ? 1 : -1, i % 90 < 45 ? 0.5 : -0.5));
        if (i % 100 == 0) run.apply(const Dash());
        run.step();
      }
    }

    final straight = start();
    drive(straight, 0, 900);

    final saved = start();
    drive(saved, 0, 400);
    final text = jsonEncode(saved.toJson());
    final restored = RaidSimulation.fromJson(
      jsonDecode(text) as Map<String, dynamic>,
      catalog,
    );
    drive(restored, 400, 900);

    expect(jsonEncode(restored.toJson()), jsonEncode(straight.toJson()));
  });

  test('a run from another format is refused', () {
    final json = openRun().toJson()..['format_version'] = 99;
    expect(() => RaidSimulation.fromJson(json, catalog), throwsFormatException);
  });

  group('a danger zone', () {
    RaidSimulation dangerRun({int food = 100}) => RaidSimulation.start(
      catalog: catalog,
      zone: 'danger_open',
      seed: 1,
      food: food,
    );

    /// Puts the player in the exit east of the entry.
    RaidExit standInEast(RaidSimulation run) {
      final exit = run.exits.firstWhere((e) => e.position.x > 10);
      run.player.position = exit.position;
      return exit;
    }

    test('opens some generated exit sites, the same for the same seed', () {
      RaidSimulation start() => RaidSimulation.start(
        catalog: catalog,
        zone: 'sample_danger',
        seed: 7,
      );
      final run = start();
      final zone = catalog.zones['sample_danger']!;
      expect(run.map.exits, hasLength(zone.map!.exitSites));
      expect(run.exits, hasLength(zone.danger!.openExits));
      expect(run.exits.every((e) => !e.found), isTrue);
      expect(jsonEncode(run.toJson()), jsonEncode(start().toJson()));
      final reached = run.map.reachableFrom(run.map.entry);
      expect(run.map.exits.every(reached.contains), isTrue);
    });

    test('makes enemies stronger', () {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'sample_danger',
        seed: 7,
      );
      final enemy = run.enemies.first;
      final multiplier = catalog.zones['sample_danger']!.enemies.hpMultiplier;
      expect(enemy.maxHp, catalog.enemies[enemy.kind]!.maxHp * multiplier);
    });

    test('exits show once seen, and all once time is up', () {
      final run = dangerRun();
      expect(run.exits.any((e) => e.found), isFalse);
      final east = run.exits.firstWhere((e) => e.position.x > 10);
      run.player.position = east.position - const Vec2(2, 0);
      run.step();
      expect(east.found, isTrue);
      expect(run.takeEvents().whereType<ExitFound>().single.exit, east.id);
      expect(run.exits.where((e) => !e.found), hasLength(1));

      runFor(run, 60);
      expect(run.exitsRevealed, isTrue);
      expect(run.exits.every((e) => e.found), isTrue);
      expect(run.takeEvents().whereType<ExitsRevealed>(), hasLength(1));
    });

    test('there is no going home; a signal needs an open exit', () {
      final run = dangerRun();
      expect(run.apply(const GoHome()), RaidRejection.wrongZone);
      expect(run.apply(const Signal()), RaidRejection.notAtExit);
      expect(openRun().apply(const Signal()), RaidRejection.wrongZone);
    });

    test('standing in the exit when the count ends leaves with the bag', () {
      final run = dangerRun(food: 30);
      final exit = standInEast(run);
      expect(run.apply(const Signal()), isNull);
      expect(run.apply(const Signal()), RaidRejection.signalling);
      expect(run.takeEvents().whereType<SignalSent>().single.exit, exit.id);
      runFor(run, 4.9);
      expect(run.outcome, isNull);
      runFor(run, 0.2);
      expect(run.outcome, RaidOutcome.extracted);
      final result = run.result!;
      expect(result.lost, isFalse);
      expect(result.score, catalog.zones['danger_open']!.score);
      expect(result.items.single.item, 'food');
    });

    test('the count runs out outside the exit: the signal is lost', () {
      final run = dangerRun();
      final exit = standInEast(run);
      run.apply(const Signal());
      runFor(run, 2);
      // Wandering off is allowed; the count keeps going.
      run.player.position = exit.position - const Vec2(3, 0);
      runFor(run, 3.5);
      expect(run.outcome, isNull);
      expect(run.signal, isNull);
      expect(run.takeEvents().whereType<SignalLost>().single.exit, exit.id);
    });

    test('aggressive enemies see farther as the count runs down', () {
      final run = dangerRun();
      standInEast(run);
      final sight = run.enemySight;
      expect(run.aggressiveSight, sight);
      run.apply(const Signal());
      run.step();
      // It starts 1.3 times as wide (2026-11-04).
      expect(run.aggressiveSight, closeTo(sight * 1.3, sight * 0.02));
      runFor(run, 2.5);
      // Halfway from 1.3 to 2 it is under half the way, so faster later
      // (2026-11-01), but well on its way (2026-11-02, 2026-11-04).
      expect(run.aggressiveSight, closeTo(sight * 1.6375, sight * 0.02));
    });

    test('hunger wears health down until everything is lost', () {
      final run = dangerRun(food: 0);
      runFor(run, 5);
      expect(run.player.hp, closeTo(run.player.maxHp - 50, 1));
      runFor(run, 6);
      expect(run.outcome, RaidOutcome.fainted);
      expect(run.result!.lost, isTrue);
    });

    test('saving mid-count and going on equals never stopping', () {
      final straight = dangerRun();
      standInEast(straight);
      straight.apply(const Signal());
      runFor(straight, 2);
      final restored = RaidSimulation.fromJson(
        jsonDecode(jsonEncode(straight.toJson())) as Map<String, dynamic>,
        catalog,
      );
      runFor(straight, 4);
      runFor(restored, 4);
      expect(restored.outcome, RaidOutcome.extracted);
      expect(jsonEncode(restored.toJson()), jsonEncode(straight.toJson()));
    });
  });

  group('companions', () {
    CompanionStart fighter(
      CombatStyle style, {
      CompanionMode mode = CompanionMode.attack,
      int level = 0,
      List<String> abilities = const ['combat.plain'],
    }) => CompanionStart(
      potatoId: 1,
      type: PotatoType.combat,
      grade: Grade.normal,
      level: level,
      abilities: abilities,
      style: style,
      mode: mode,
    );

    /// A run with the player's gun swapped for one that cannot reach, so only
    /// companions fight.
    RaidSimulation unarmed(List<CompanionStart> team, {String zone = 'open'}) {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: zone,
        seed: 1,
        food: 100,
        companions: team,
      );
      run.player.weapon = 'blank';
      return run;
    }

    test('it keeps behind its owner the way they last walked (2026-10-28)', () {
      final run = unarmed([fighter(CombatStyle.melee)]);
      final companion = run.companions.single;
      run.player.facing = const Vec2(0, -1);
      runFor(run, 2);
      expect(companion.position.y, greaterThan(run.player.position.y + 0.4));
      expect(
        (companion.position.x - run.player.position.x).abs(),
        lessThan(0.2),
      );
      run.player.facing = const Vec2(-1, 0);
      runFor(run, 2);
      expect(companion.position.x, greaterThan(run.player.position.x + 0.4));
    });

    test('too far from its owner, it appears beside them', () {
      final run = unarmed([fighter(CombatStyle.melee)]);
      final companion = run.companions.single;
      final rules = catalog.rules.raid.companion;
      companion.position =
          run.player.position + Vec2(rules.teleportDistance + 1, 0);
      runFor(run, 0.05);
      expect(
        companion.position.distanceTo(run.player.position),
        lessThan(rules.catchUpDistance),
      );
    });

    test('far behind a cliff, it walks round by the ramp', () {
      final run = unarmed([fighter(CombatStyle.melee)], zone: 'hill_open');
      final companion = run.companions.single;
      final top = run.map.findPath(run.player.position, const Vec2(14.5, 10.5));
      expect(top, isNotEmpty);
      run.player.position = const Vec2(14.5, 10.5);
      companion.position = const Vec2(8.5, 10.5);
      runFor(run, 12);
      expect(
        companion.position.distanceTo(run.player.position),
        lessThan(catalog.rules.raid.companion.catchUpDistance),
      );
    });

    test('a combat potato gets its style\'s health, raised by level', () {
      final style = catalog.rules.raid.companion.styles[CombatStyle.melee]!;
      final low = unarmed([fighter(CombatStyle.melee)]).companions.single;
      final high = unarmed([fighter(CombatStyle.melee, level: 10)])
          .companions
          .single;
      // combat.plain: +5% health.
      expect(low.maxHp, closeTo(style.maxHp * 1.05, 1e-9));
      final growth = levelGrowth(
        catalog.rules.raid.companion.levelHpPermille,
        10,
      );
      expect(high.maxHp, closeTo(style.maxHp * growth * 1.05, 1e-9));
    });

    test('a food potato\'s health is raised by level too (2026-11-10)', () {
      final rules = catalog.rules.raid.companion;
      final potato = unarmed([
        const CompanionStart(
          potatoId: 2,
          type: PotatoType.food,
          grade: Grade.normal,
          level: 10,
        ),
      ]).companions.single;
      expect(
        potato.maxHp,
        closeTo(rules.maxHp * levelGrowth(rules.levelHpPermille, 10), 1e-9),
      );
    });

    test('in attack mode a melee potato runs at a calm enemy and hits it', () {
      final run = unarmed([fighter(CombatStyle.melee)]);
      final brute = addEnemy(
        run,
        'brute',
        run.player.position + const Vec2(2, 0),
      );
      runFor(run, 3);
      expect(brute.hp, lessThan(brute.maxHp));
      expect(
        brute.target,
        run.companions.single.id,
        reason: 'it goes for whoever hit it',
      );
    });

    test('in defense mode it leaves calm enemies alone', () {
      final run = unarmed([
        fighter(CombatStyle.melee, mode: CompanionMode.defense),
      ]);
      final brute = addEnemy(
        run,
        'brute',
        run.player.position + const Vec2(1.5, 0),
      );
      runFor(run, 3);
      expect(brute.hp, brute.maxHp);
      expect(run.companions.single.target, isNull);
    });

    test('in defense mode it takes on what goes for the player', () {
      final run = unarmed([
        fighter(CombatStyle.melee, mode: CompanionMode.defense),
      ]);
      final brute = addEnemy(
        run,
        'brute',
        run.player.position + const Vec2(1.5, 0),
      )..target = run.player.id;
      runFor(run, 3);
      expect(brute.hp, lessThan(brute.maxHp));
    });

    test('a ranged potato shoots from a distance', () {
      final run = unarmed([fighter(CombatStyle.ranged)]);
      final brute = addEnemy(
        run,
        'brute',
        run.player.position + const Vec2(2.5, 0),
      );
      runFor(run, 2);
      expect(brute.hp, lessThan(brute.maxHp));
      final companion = run.companions.single;
      expect(companion.position.distanceTo(brute.position), greaterThan(1));
    });

    test('an escort stands between the player and the enemy', () {
      final run = unarmed([fighter(CombatStyle.escort)]);
      final brute = addEnemy(
        run,
        'brute',
        run.player.position + const Vec2(2, 0),
      )..target = run.player.id;
      runFor(run, 0.6);
      final companion = run.companions.single;
      expect(companion.position.x, greaterThan(run.player.position.x));
      expect(companion.position.x, lessThan(brute.position.x));
    });

    test(
      'the mode changes mid-run; only standing combat potatoes have one',
      () {
        final run = unarmed([
          fighter(CombatStyle.melee, mode: CompanionMode.defense),
          const CompanionStart(
            potatoId: 2,
            type: PotatoType.food,
            grade: Grade.normal,
          ),
        ]);
        final [combat, food] = run.companions;
        expect(
          run.apply(SetCompanionMode(combat.id, CompanionMode.attack)),
          isNull,
        );
        expect(combat.mode, CompanionMode.attack);
        expect(
          run.apply(SetCompanionMode(food.id, CompanionMode.attack)),
          RaidRejection.noSuchCompanion,
        );
      },
    );

    test('abilities with a condition count only while it holds', () {
      final run = unarmed([
        fighter(
          CombatStyle.melee,
          abilities: const ['combat.plain', 'combat.fury'],
        ),
      ]);
      final companion = run.companions.single;
      final full = run.companionDamage(companion);
      companion.hp = companion.maxHp * 0.4;
      expect(run.companionDamage(companion), closeTo(full * 1.5, 1e-9));
    });

    test('a buff potato strengthens and heals the whole party', () {
      const buff = CompanionStart(
        potatoId: 3,
        type: PotatoType.buff,
        grade: Grade.normal,
        abilities: ['buff.rally'],
      );
      final plain = unarmed([fighter(CombatStyle.melee)]);
      final run = unarmed([fighter(CombatStyle.melee), buff]);
      run.step();
      plain.step();
      expect(
        run.companionDamage(run.companions.first),
        closeTo(plain.companionDamage(plain.companions.first) * 1.2, 1e-9),
      );
      expect(run.playerShotDamage, closeTo(plain.playerShotDamage * 1.2, 1e-9));

      run.player
        ..hp = 50
        ..sinceHit = 0;
      runFor(run, 5);
      expect(
        run.player.hp,
        greaterThanOrEqualTo(50 + run.player.maxHp * 0.1 - 1e-9),
      );
    });

    test('a loud potato speaks and calls nearby enemies', () {
      final run = unarmed([
        const CompanionStart(
          potatoId: 4,
          type: PotatoType.food,
          grade: Grade.normal,
          abilities: ['food.loud'],
        ),
      ]);
      final potato = run.companions.single;
      final rat = addEnemy(run, 'brute', potato.position + const Vec2(0, 2.5));
      runFor(run, 5.05);
      final said = run.takeEvents().whereType<CompanionSaid>().single;
      expect((said.companion, said.text), (potato.id, 'eek'));
      expect(rat.target, potato.id);
    });

    test('fallen in a danger zone it faints and comes home (2026-11-05)', () {
      final run = unarmed([
        fighter(CombatStyle.melee, level: 4),
      ], zone: 'danger_open');
      final companion = run.companions.single;
      addEnemy(run, 'brute', companion.position + const Vec2(0.4, 0)).target =
          companion.id;
      companion.hp = 1;
      runFor(run, 2);
      expect(companion.isDown, isTrue);
      expect(run.piles.where((p) => p.kind == PileKind.bundle), isEmpty);

      final standIn = run.exits.first;
      run.player.position = standIn.position;
      run.apply(const Signal());
      runFor(run, 6);
      expect(run.outcome, RaidOutcome.extracted);
      expect(run.result!.companions.single.gone, isFalse);
      expect(run.result!.companions.single.down, isTrue);
    });

    test('a lost danger run loses each companion by the gear chance, twice '
        'for a fainted one (2026-11-05)', () {
      RaidResult fail(double chance, {required bool fainted}) {
        final run = RaidSimulation.start(
          catalog: sampleCatalogWith((files) {
            (rulesOf(files)['gear'] as Map)['loss_chance'] = chance;
          }),
          zone: 'sample_danger',
          seed: 1,
          food: 100,
          companions: [fighter(CombatStyle.melee)],
        );
        if (fainted) run.companions.single.hp = 0;
        run
          ..player.hp = 0
          ..player.sinceHit = 0;
        run.step();
        return run.result!;
      }

      expect(fail(0, fainted: true).companions.single.gone, isFalse);
      expect(fail(1, fainted: false).companions.single.gone, isTrue);
      // Half the gear chance is a sure loss for a fainted one.
      expect(fail(0.5, fainted: true).companions.single.gone, isTrue);
      final kept = fail(0, fainted: false);
      expect((kept.homecoming(catalog) as ReturnHome).potatoIds, [
        kept.companions.single.potatoId,
      ]);
    });

    test('fallen in a safe zone it only faints', () {
      final run = unarmed([fighter(CombatStyle.melee)]);
      final companion = run.companions.single;
      addEnemy(run, 'brute', companion.position + const Vec2(0.4, 0)).target =
          companion.id;
      companion.hp = 1;
      runFor(run, 2);
      expect(companion.isDown, isTrue);
      expect(run.piles, isEmpty);
      run.apply(const GoHome());
      expect(run.result!.companions.single.gone, isFalse);
    });

    test(
      'saving with fighting companions and going on equals never stopping',
      () {
        RaidSimulation start() => unarmed([
          fighter(CombatStyle.ranged),
          const CompanionStart(
            potatoId: 3,
            type: PotatoType.buff,
            grade: Grade.normal,
            abilities: ['buff.rally'],
          ),
        ], zone: 'sample_zone');
        final straight = start();
        runFor(straight, 20);
        final saved = start();
        runFor(saved, 8);
        final restored = RaidSimulation.fromJson(
          jsonDecode(jsonEncode(saved.toJson())) as Map<String, dynamic>,
          catalog,
        );
        runFor(restored, 12);
        expect(jsonEncode(restored.toJson()), jsonEncode(straight.toJson()));
      },
    );
  });

  group('clones', () {
    RaidSimulation cloneRun() {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'clone_open',
        seed: 1,
        food: 100,
      );
      run
        ..player.weapon = 'blank'
        ..step()
        ..takeEvents();
      return run;
    }

    /// Moves the clone away from the player, out of its sight.
    RaidClone farClone(RaidSimulation run, {Vec2 offset = const Vec2(-7, 6)}) {
      final clone = run.clones.single;
      clone.position = run.player.position + offset;
      for (final c in clone.companions) {
        c.position = clone.position;
      }
      return clone;
    }

    test('come in at entry sites out of sight, more as time passes', () {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'sample_danger',
        seed: 7,
      );
      final danger = catalog.zones['sample_danger']!.danger!;
      expect(run.clones, isEmpty, reason: 'they walk in on the first step');
      run.step();
      expect(run.clones, hasLength(danger.clonesAtStart));
      final sites = run.map.markers[cloneEntryMarker]!;
      for (final clone in run.clones) {
        expect(clone.cloneId, 'sample_clone', reason: 'fits score 3');
        expect(clone.name, 'Sample');
        expect(
          sites.any(
            (t) => Vec2(t.x + 0.5, t.y + 0.5).distanceTo(clone.position) < 0.01,
          ),
          isTrue,
        );
        expect(clone.companions.single.team, clone.id);
      }
      expect(run.takeEvents().whereType<CloneEntered>(), hasLength(2));
      final before = run.clones.length;
      runFor(run, danger.cloneEverySeconds + 0.1);
      // One take: a second would find the events already gone.
      final events = run.takeEvents();
      expect(
        run.clones.length +
            events.whereType<CloneEscaped>().length +
            events.whereType<CloneDown>().length,
        greaterThanOrEqualTo(before),
      );
    });

    test('gather from spots into their own bag', () {
      final run = cloneRun();
      final clone = farClone(run);
      final spot = RaidPile(
        id: 7000,
        position: clone.position + const Vec2(2, 0),
        kind: PileKind.spot,
        loot: LootPile([ItemStack('food', 10)]),
      );
      run.piles.add(spot);
      // Walking there, then going through it (2026-11-11).
      runFor(run, 3 + run.rules.clones.searchSeconds);
      expect(spot.loot.isEmpty, isTrue);
      expect(clone.bag.countOf('food'), 10);
      expect(run.bag.countOf('food'), lessThan(100), reason: 'not the player');
    });

    test('stand still going through a spot; a hit stops it (2026-11-11)', () {
      final run = cloneRun();
      final clone = farClone(run);
      final spot = RaidPile(
        id: 7001,
        position: clone.position,
        kind: PileKind.spot,
        loot: LootPile([ItemStack('food', 10)]),
      );
      run.piles.add(spot);
      runFor(run, 0.2);
      expect(clone.mode, CloneMode.searching);
      final at = clone.position;
      runFor(run, run.rules.clones.searchSeconds / 2);
      expect(clone.position, at, reason: 'it stands still');
      expect(spot.loot.isEmpty, isFalse, reason: 'not yet taken');

      final brute = addEnemy(run, 'brute', clone.position + const Vec2(0.8, 0))
        ..target = clone.id;
      runFor(run, 0.5);
      expect(clone.hp, lessThan(clone.maxHp));
      expect(clone.mode, isNot(CloneMode.searching));
      expect(clone.target, brute.id, reason: 'it turns to fight');
      expect(brute.hp, lessThan(brute.maxHp));
      expect(clone.bag.countOf('food'), 0, reason: 'the search was cut');
    });

    test('fight wild enemies in their sight', () {
      final run = cloneRun();
      final clone = farClone(run);
      final brute = addEnemy(run, 'brute', clone.position + const Vec2(1.5, 0));
      runFor(run, 2);
      expect(brute.hp, lessThan(brute.maxHp));
      expect(brute.target, clone.id, reason: 'it goes for whoever hit it');
    });

    test('shoot the player who comes into their sight', () {
      final run = cloneRun();
      final clone = farClone(run, offset: const Vec2(1.5, 0));
      runFor(run, 2);
      expect(clone.target, run.player.id);
      expect(run.player.hp, lessThan(run.player.maxHp));
    });

    test('see farther as the player\'s signal runs down', () {
      final run = cloneRun();
      final sight = run.cloneSight;
      final exit = run.exits.firstWhere((e) => e.position.x > 10);
      run.player.position = exit.position;
      farClone(run);
      run.apply(const Signal());
      runFor(run, 2.5);
      expect(run.cloneSight, closeTo(sight * 1.6375, sight * 0.02));
    });

    test('clones and players hurt each other less '
        '(2026-11-02)', () {
      final run = cloneRun();
      final clone = farClone(run);
      RaidBullet shot(RaidBody from, RaidSide side, Vec2 at) => RaidBullet(
        id: 9000 + run.bullets.length,
        position: at,
        velocity: Vec2.zero,
        damage: 40,
        owner: from.id,
        side: side,
        team: from.team,
        remaining: 5,
      );
      clone.weapon = 'blank';
      final playerHp = run.player.hp;
      final cloneHp = clone.hp;
      run.bullets.add(shot(clone, RaidSide.clone, run.player.position));
      run.bullets.add(shot(run.player, RaidSide.player, clone.position));
      run.step();
      expect(run.player.hp, closeTo(playerHp - 10, 0.5));
      expect(clone.hp, closeTo(cloneHp - 10, 0.5));
    });

    test('no hit between clones and players takes more than a share of '
        'the most health (2026-11-11)', () {
      final run = cloneRun();
      final clone = farClone(run);
      clone.weapon = 'blank';
      RaidBullet shot(RaidBody from, RaidSide side, Vec2 at) => RaidBullet(
        id: 9000 + run.bullets.length,
        position: at,
        velocity: Vec2.zero,
        damage: 4000,
        owner: from.id,
        side: side,
        team: from.team,
        remaining: 5,
      );
      run.bullets.add(shot(clone, RaidSide.clone, run.player.position));
      run.bullets.add(shot(run.player, RaidSide.player, clone.position));
      run.step();
      expect(run.player.hp, closeTo(run.player.maxHp * 0.1, 0.5));
      expect(clone.hp, closeTo(clone.maxHp * 0.1, 0.5));
    });

    test('leave through an exit when their stay runs out', () {
      final run = cloneRun();
      final clone = farClone(run)..stayLeft = 0;
      runFor(run, 20);
      final events = run.takeEvents();
      expect(events.whereType<CloneSignalled>().single.clone, clone.id);
      expect(events.whereType<CloneEscaped>().single.clone, clone.id);
      expect(run.clones, isEmpty);
    });

    test('fallen, they leave what they gathered in a purple bundle', () {
      final run = cloneRun();
      final clone = farClone(run);
      clone.bag.addFrom(ItemStack('food', 12));
      clone.hp = 0;
      run.step();
      expect(run.clones, isEmpty);
      final bundle = run.piles.singleWhere(
        (p) => p.kind == PileKind.cloneBundle,
      );
      expect(bundle.loot.items.single.count, 12);
      expect(run.takeEvents().whereType<CloneDown>().single.clone, clone.id);
    });

    test('saving with clones about and going on equals never stopping', () {
      RaidSimulation start() => RaidSimulation.start(
        catalog: catalog,
        zone: 'sample_danger',
        seed: 11,
        food: 100,
      );
      void steps(RaidSimulation run, int n) {
        for (var i = 0; i < n; i++) {
          run.step();
        }
      }

      final straight = start();
      steps(straight, 1200);
      final saved = start();
      steps(saved, 450);
      final restored = RaidSimulation.fromJson(
        jsonDecode(jsonEncode(saved.toJson())) as Map<String, dynamic>,
        catalog,
      );
      steps(restored, 750);
      expect(jsonEncode(restored.toJson()), jsonEncode(straight.toJson()));
    });
  });

  test('an elite stands apart, shows its charge, then runs into the player '
      '(2026-11-22)', () {
    final run = RaidSimulation.start(
      catalog: catalog,
      zone: 'elite_open',
      seed: 1,
      food: 100,
    );
    run.player.weapon = 'blank';
    final elite = run.enemies.singleWhere((e) => e.kind == 'elite');
    expect(elite.chargeCooldown, 3, reason: 'half its wait at first');
    elite.chargeCooldown = 0;
    run.player.position = elite.position + const Vec2(2, 0);
    run.step();
    expect(elite.isTelegraphing, isTrue);
    expect(elite.chargeDirection.x, greaterThan(0.9));
    final hp = run.player.hp;
    runFor(run, 1.5);
    expect(elite.isCharging || elite.isTelegraphing, isFalse);
    expect(run.player.hp, lessThan(hp));
    expect(elite.chargeCooldown, greaterThan(0));
  });

  group('the boss', () {
    RaidSimulation bossRun({List<CompanionStart> team = const []}) {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'boss_open',
        seed: 1,
        food: 100,
        companions: team,
      );
      run.player.weapon = 'blank';
      return run;
    }

    /// Inside the clearing, two tiles from the boss.
    const inside = Vec2(12.5, 12.5);

    test('stands in the clearing; other enemies keep out of it', () {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'sample_zone',
        seed: 3,
      );
      final boss = run.boss!;
      expect(run.inBossArea(boss.position), isTrue);
      for (final enemy in run.enemies) {
        if (enemy == boss) continue;
        expect(run.inBossArea(enemy.position), isFalse);
      }
    });

    test('takes on only those in its area, and goes back when they leave', () {
      final run = bossRun();
      final boss = run.boss!;
      final home = boss.position;
      runFor(run, 2);
      expect(boss.target, isNull, reason: 'the player is outside');

      run.player.position = inside;
      run.step();
      expect(boss.target, run.player.id);

      run.player.position = const Vec2(2.5, 12.5);
      runFor(run, 6);
      expect(boss.target, isNull);
      expect(boss.position.distanceTo(home), lessThan(0.2));
    });

    test('shows a charge, then runs into the player', () {
      final run = bossRun();
      final boss = run.boss!..chargeCooldown = 0;
      run.player.position = inside;
      run.step();
      expect(boss.isTelegraphing, isTrue);
      final toward = boss.chargeDirection;
      expect(toward.x, lessThan(-0.9), reason: 'aimed at the player');
      final hp = run.player.hp;
      runFor(run, 1.5);
      final charge = catalog.enemies['sample_boss']!.boss!.chargeDamage;
      expect(run.player.hp, lessThanOrEqualTo(hp - charge + 1e-9));
    });

    test('a dash through the charge takes no harm from it', () {
      final run = bossRun();
      final boss = run.boss!..chargeCooldown = 0;
      run.player.position = inside;
      run.step();
      while (boss.isTelegraphing) {
        run.step();
      }
      final hp = run.player.hp;
      run
        ..player.dashLeft = 10
        ..step()
        ..step()
        ..step();
      expect(run.player.hp, hp);
    });

    test('sprays shots all around', () {
      final run = bossRun();
      final boss = run.boss!
        ..sprayCooldown = 0
        ..chargeCooldown = 100;
      run.player.position = inside;
      run.step();
      final spray = catalog.enemies['sample_boss']!.boss!.sprayBullets;
      expect(run.bullets.where((b) => b.owner == boss.id), hasLength(spray));
    });

    test('does not heal, and leaves a boss bundle when it falls', () {
      final run = bossRun();
      final boss = run.boss!..hp = 5;
      runFor(run, 10);
      expect(boss.hp, 5);
      boss.hp = 0;
      run.step();
      expect(run.boss, isNull);
      expect(
        run.piles.where((p) => p.kind == PileKind.bossBundle),
        hasLength(1),
      );
    });

    test('attack-mode potatoes stay out unless the player is inside', () {
      final run = bossRun(
        team: [
          const CompanionStart(
            potatoId: 1,
            type: PotatoType.combat,
            grade: Grade.normal,
            abilities: ['combat.plain'],
            style: CombatStyle.ranged,
            mode: CompanionMode.attack,
          ),
        ],
      );
      final boss = run.boss!..chargeCooldown = 100;
      // Just outside the opening, in attack range of the boss.
      run.player.position = const Vec2(7.5, 12.5);
      run.companions.single.position = run.player.position;
      runFor(run, 1);
      expect(run.companions.single.target, isNull);
      run.player.position = inside;
      // It catches up first (it was over three tiles away), then joins in.
      runFor(run, 2);
      expect(run.companions.single.target, boss.id);
    });

    test('clones go in and fight it', () {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'sample_danger',
        seed: 7,
      )..step();
      final boss = run.boss!..chargeCooldown = 100;
      final clone = run.clones.first;
      clone.position = boss.position + const Vec2(1, 0);
      runFor(run, 1);
      // Its potatoes, left far behind, appear beside it and may be the one.
      expect([
        clone.id,
        for (final c in clone.companions) c.id,
      ], contains(boss.target));
      expect(boss.hp, lessThan(boss.maxHp));
    });
  });

  group('high ground', () {
    late RaidSimulation run;

    /// A low tile and a high tile two apart, side by side.
    late Vec2 low;
    late Vec2 high;

    setUp(() {
      run = RaidSimulation.start(
        catalog: catalog,
        zone: 'hill_open',
        seed: 1,
        food: 100,
      );
      final map = run.map;
      for (var y = 1; y < 19; y++) {
        for (var x = 1; x < 17; x++) {
          if (map.heightAt(x, y) == MapHeight.low &&
              map.heightAt(x + 1, y) == MapHeight.low &&
              map.heightAt(x + 2, y) == MapHeight.high &&
              map.heightAt(x + 3, y) == MapHeight.high) {
            low = Vec2(x + 0.5, y + 0.5);
            high = Vec2(x + 3.5, y + 0.5);
            return;
          }
        }
      }
      fail('no cliff found');
    });

    test('enemies below do not notice the player above', () {
      run.player.position = high;
      final rat = addEnemy(run, 'biter', low);
      run.step();
      expect(rat.target, isNull);
      // Down on the same level, it does.
      run.player.position = low + const Vec2(0, 1);
      run.step();
      expect(rat.target, run.player.id);
    });

    test('auto-aim from below finds nothing above; from above it does', () {
      // A gun that reaches across the two tiles between.
      run.player
        ..weapon = 'charge'
        ..position = low + const Vec2(1, 0);
      final enemy = addEnemy(run, 'brute', high);
      expect(run.autoAimTarget(), isNull);
      run.player.position = high;
      enemy.position = low + const Vec2(1, 0);
      expect(run.autoAimTarget(), enemy);
    });

    test('shots from below stop at the cliff', () {
      final enemy = addEnemy(run, 'brute', high);
      run.bullets.add(
        RaidBullet(
          id: 9999,
          position: low,
          velocity: const Vec2(8, 0),
          damage: 50,
          owner: run.player.id,
          side: RaidSide.player,
          team: playerTeam,
          remaining: 5,
        ),
      );
      runFor(run, 1);
      expect(enemy.hp, enemy.maxHp);
      expect(run.bullets.where((b) => b.id == 9999), isEmpty);
    });
  });

  group('party', () {
    RaidSimulation makeParty({
      String zone = 'danger_open',
      List<RaidMemberStart>? members,
    }) => RaidSimulation.party(
      catalog: catalog,
      zone: zone,
      seed: 7,
      members:
          members ??
          const [RaidMemberStart(food: 50), RaidMemberStart(food: 50)],
    );

    test('what a fallen clone leaves comes once per member; each opens only '
        'their own (2026-10-23)', () {
      final run = RaidSimulation.party(
        catalog: catalog,
        zone: 'clone_open',
        seed: 1,
        members: const [RaidMemberStart(food: 50), RaidMemberStart(food: 50)],
      );
      run.step();
      final clone = run.clones.single;
      clone.bag.addFrom(ItemStack('food', 12));
      clone.hp = 0;
      run.step();
      final shares = [
        for (final p in run.piles)
          if (p.kind == PileKind.cloneBundle) p,
      ];
      expect([for (final p in shares) p.owner], [0, 1]);
      expect([for (final p in shares) p.loot.items.single.count], [12, 12]);

      final host = run.members[0];
      final guest = run.members[1];
      host.player.position = shares[0].position;
      guest.player.position = shares[0].position;
      expect(run.pileNearOf(guest)?.id, shares[1].id, reason: 'only theirs');
      expect(
        run.applyOf(guest, TakeAllLoot(shares[0].id)),
        RaidRejection.noSuchPile,
      );
      expect(run.applyOf(guest, TakeAllLoot(shares[1].id)), isNull);
      expect(
        shares[0].loot.items.single.count,
        12,
        reason: 'host keeps theirs',
      );
    });

    test('members share a team, buff potatoes reach all, and both shoot the '
        'same enemy without hurting each other', () {
      final plain = makeParty();
      final run = makeParty(
        members: const [
          RaidMemberStart(
            food: 50,
            companions: [
              CompanionStart(
                potatoId: 1,
                type: PotatoType.buff,
                grade: Grade.normal,
                abilities: ['buff.rally'],
              ),
            ],
          ),
          RaidMemberStart(food: 50),
        ],
      );
      plain.step();
      run.step();
      expect(run.members, hasLength(2));
      final [host, guest] = run.members;
      expect(host.player.team, playerTeam);
      expect(guest.player.team, playerTeam);
      // Both got the buff potato's attack boost.
      expect(
        run.shotDamageOf(host),
        closeTo(plain.shotDamageOf(plain.members[0]) * 1.2, 1e-9),
      );
      expect(
        run.shotDamageOf(guest),
        closeTo(plain.shotDamageOf(plain.members[1]) * 1.2, 1e-9),
      );

      run.enemies.clear();
      run.clones.clear();
      // Standing side by side with no enemy: neither aims at the other.
      guest.player.position = host.player.position + const Vec2(1, 0);
      expect(run.aimOf(host), isNull);
      expect(run.aimOf(guest), isNull);

      final enemy = addEnemy(
        run,
        'brute',
        host.player.position + const Vec2(2, 0),
      )..attackCooldown = 10;
      expect(run.aimOf(host), enemy);
      expect(run.aimOf(guest), enemy);
      runFor(run, 1);
      expect(enemy.hp, lessThan(enemy.maxHp));
      expect(host.player.hp, host.player.maxHp);
      expect(guest.player.hp, guest.player.maxHp);
    });

    test('bags are separate and floor items go to whoever walks over them', () {
      final run = makeParty();
      run.enemies.clear();
      run.clones.clear();
      final [host, guest] = run.members;
      host.player.position = const Vec2(5.5, 5.5);
      guest.player.position = const Vec2(10.5, 10.5);
      run.floorItems.add(
        RaidFloorItem(
          id: 900,
          position: guest.player.position,
          stack: ItemStack('material', 3),
        ),
      );
      run.step();
      expect(host.bag.countOf('material'), 0);
      expect(guest.bag.countOf('material'), 3);
      final picked = run.takeEvents().whereType<ItemPicked>().single;
      expect(picked.player, guest.id);
    });

    test('when one member falls in a danger zone and nobody revives them the '
        'run goes on and their bag stays in a bundle for the survivor to '
        'extract with', () {
      final run = makeParty();
      run.enemies.clear();
      run.clones.clear();
      final [host, guest] = run.members;
      guest.bag.addFrom(ItemStack('seed_food_rare', 2));
      // Far from the host, so nobody revives them.
      guest.player.position = host.player.position + const Vec2(4, 0);

      // Knock the guest down; they wait, then fail.
      guest.player.hp = 0;
      run.step();
      expect(guest.isDowned, isTrue);
      expect(guest.outcome, isNull);
      runFor(run, run.rules.party.downSeconds + 0.1);
      expect(guest.outcome, RaidOutcome.fainted);
      expect(host.outcome, isNull);
      expect(run.isOver, isFalse);
      expect(run.resultOf(guest)!.lost, isTrue);
      expect(
        run.resultOf(guest)!.items.any((s) => s.item == 'seed_food_rare'),
        isTrue,
      );

      // A bundle with what the guest carried is on the floor; host takes it.
      host.player.position = guest.player.position;
      final bundle = run.pileNearOf(host);
      expect(bundle, isNotNull);
      expect(run.applyOf(host, TakeAllLoot(bundle!.id)), isNull);
      expect(host.bag.countOf('seed_food_rare'), 2);

      // Host signals at an open exit and extracts; now the run is over.
      final exit = run.exits.first;
      host.player.position = exit.position;
      expect(run.applyOf(host, const Signal()), isNull);
      runFor(run, run.zone.danger!.countdownSeconds + 0.2);
      expect(host.outcome, RaidOutcome.extracted);
      expect(run.isOver, isTrue);
      expect(run.resultOf(host)!.lost, isFalse);
      expect(
        run.resultOf(host)!.items.any((s) => s.item == 'seed_food_rare'),
        isTrue,
      );
    });

    test(
      'round-trips a party run, results, commands and events through JSON',
      () {
        final run = makeParty();
        final [host, guest] = run.members;
        run.setMoveOf(guest, const Vec2(1, 0));
        runFor(run, 0.5);
        guest
          ..downLeft = 12.5
          ..revive = 1.5;
        final restored = RaidSimulation.fromJson(run.toJson(), catalog);
        expect(restored.members, hasLength(2));
        expect(restored.members[1].downLeft, 12.5);
        expect(restored.members[1].revive, 1.5);
        guest
          ..downLeft = null
          ..revive = 0;
        expect(restored.members[1].player.position, guest.player.position);

        for (final cmd in const <RaidCommand>[
          Dash(),
          GoHome(),
          Signal(),
          SetCompanionMode(3, CompanionMode.attack),
          EquipFromBag(1),
          Unequip(GearKind.weapon),
          DropItem(0),
          PutInPile(4, 1),
          TakeLoot(4, 0),
          TakeAllLoot(4),
          SwapLoot(4, 0, 2),
        ]) {
          expect(RaidCommand.fromJson(cmd.toJson()).toJson(), cmd.toJson());
        }
        for (final ev in <RaidEvent>[
          const BodyHit(1, 12.5),
          const EnemyDefeated(2, 'biter'),
          const CompanionDown(3),
          const CompanionSaid(3, 'hi'),
          const CloneEntered(4),
          const CloneSignalled(4, 5),
          const CloneEscaped(4),
          const CloneDown(4),
          ItemPicked(ItemStack('material', 2), player: guest.id),
          const ExitFound(5),
          const ExitsRevealed(),
          SignalSent(5, player: host.id),
          SignalLost(5, player: host.id),
          RaidEnded(RaidOutcome.extracted, player: host.id),
          MemberDowned(player: guest.id),
          MemberRevived(player: guest.id),
        ]) {
          expect(RaidEvent.fromJson(ev.toJson()).toJson(), ev.toJson());
        }
      },
    );

    group('downed members (2026-10-21)', () {
      late RaidSimulation run;
      late RaidMember host;
      late RaidMember guest;
      PartyRulesData party() => run.rules.party;

      setUp(() {
        run = makeParty();
        run.enemies.clear();
        run.clones.clear();
        host = run.members[0];
        guest = run.members[1];
        guest.player.position = host.player.position + const Vec2(4, 0);
      });

      test('a teammate standing close revives them with some health', () {
        guest.player.hp = 0;
        run.step();
        expect(guest.isDowned, isTrue);
        expect(
          run.takeEvents().whereType<MemberDowned>().single.player,
          guest.id,
        );
        expect(run.applyOf(guest, const Dash()), RaidRejection.downed);

        host.player.position = guest.player.position + const Vec2(0.5, 0);
        runFor(run, party().reviveSeconds + 0.1);
        expect(guest.isDowned, isFalse);
        expect(guest.outcome, isNull);
        expect(
          guest.player.hp,
          closeTo(guest.player.maxHp * party().revivedHp, 1e-9),
        );
        expect(
          run.takeEvents().whereType<MemberRevived>().single.player,
          guest.id,
        );
      });

      test('revive drains slowly while nobody is close', () {
        guest.player.hp = 0;
        run.step();
        host.player.position = guest.player.position;
        runFor(run, party().reviveSeconds / 2);
        final built = guest.revive;
        expect(built, greaterThan(0));
        host.player.position = guest.player.position + const Vec2(5, 0);
        runFor(run, 1);
        expect(guest.revive, lessThan(built));
        expect(guest.revive, greaterThan(0));
      });

      test('works in a safe zone too', () {
        run = makeParty(zone: 'open');
        guest = run.members[1];
        guest.player.hp = 0;
        run.step();
        expect(guest.isDowned, isTrue);
      });

      test('alone, or with nobody left standing, they faint at once', () {
        final solo = RaidSimulation.party(
          catalog: catalog,
          zone: 'danger_open',
          seed: 7,
          members: const [RaidMemberStart(food: 50)],
        );
        solo.enemies.clear();
        solo.clones.clear();
        solo.player.hp = 0;
        solo.step();
        expect(solo.members.single.outcome, RaidOutcome.fainted);

        guest.player.hp = 0;
        run.step();
        expect(guest.isDowned, isTrue);
        host.player.hp = 0;
        run.step();
        expect(host.outcome, RaidOutcome.fainted);
        expect(guest.outcome, RaidOutcome.fainted);
        expect(run.isOver, isTrue);
      });

      test('the party has one signal at a time (2026-11-01)', () {
        final run = makeParty();
        run.enemies.clear();
        run.clones.clear();
        final [host, guest] = run.members;
        final first = run.exits.first;
        final second = run.exits.last;
        expect(first.id, isNot(second.id));
        host.player.position = first.position;
        guest.player.position = second.position;
        expect(run.applyOf(host, const Signal()), isNull);
        // Not from another exit, nor from the same one.
        expect(run.applyOf(guest, const Signal()), RaidRejection.signalling);
        guest.player.position = first.position;
        expect(run.applyOf(guest, const Signal()), RaidRejection.signalling);
        expect(guest.signal, isNull);
      });

      test('everyone standing in the exit leaves together, not the downed', () {
        final three = RaidSimulation.party(
          catalog: catalog,
          zone: 'danger_open',
          seed: 7,
          members: const [
            RaidMemberStart(food: 50),
            RaidMemberStart(food: 50),
            RaidMemberStart(food: 50),
          ],
        );
        three.enemies.clear();
        three.clones.clear();
        final [a, b, c] = three.members;
        final exit = three.exits.first;
        a.player.position = exit.position;
        b.player.position = exit.position + const Vec2(0.3, 0);
        // The downed one lies in the exit, out of everyone's revive reach.
        c.player.position = exit.position + const Vec2(0, 0.6);
        expect(three.applyOf(a, const Signal()), isNull);
        c.player.hp = 0;
        three.step();
        expect(c.isDowned, isTrue);
        c.downLeft = 1000;
        final reach = three.rules.party.reviveRadius;
        expect(
          c.player.position.distanceTo(a.player.position),
          lessThan(reach),
        );
        // Hold the revive back so the countdown ends first.
        final countdown = three.zone.danger!.countdownSeconds;
        for (var t = 0.0; t < countdown + 0.2; t += three.stepSeconds) {
          c.revive = 0;
          three.step();
        }
        expect(a.outcome, RaidOutcome.extracted);
        expect(b.outcome, RaidOutcome.extracted);
        expect(c.outcome, isNot(RaidOutcome.extracted));
      });
    });
  });

  group('zone bosses (2026-10-23)', () {
    /// The player in the clearing two tiles from the boss, every pattern
    /// far off but [pattern], which comes now.
    (RaidSimulation, RaidEnemy) facing(String pattern) {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'zone_boss_open',
        seed: 1,
        food: 100,
      );
      run.player
        ..weapon = 'blank'
        ..position = const Vec2(12.5, 12.5);
      final boss = run.boss!;
      for (final key in boss.cooldowns.keys) {
        boss.cooldowns[key] = key == pattern ? 0 : 100;
      }
      return (run, boss);
    }

    void runFor(RaidSimulation run, double seconds) {
      final steps = (seconds / run.stepSeconds).round();
      for (var i = 0; i < steps && run.outcome == null; i++) {
        run.step();
      }
    }

    test('a jump: the shadow follows, then locks, blinks and lands', () {
      final (run, boss) = facing('jump');
      run.step();
      expect(boss.isJumping, isTrue);
      expect(boss.isHidden, isTrue);
      final start = boss.jumpAt;

      // Still following: the shadow goes after the player.
      run.player.position = const Vec2(12.5, 14.5);
      runFor(run, 0.5);
      expect(boss.jumpAt.distanceTo(start), greaterThan(0.5));

      // Locked for the last 0.7 s: stepping out of the shadow is safe.
      runFor(run, 0.85);
      expect(boss.jumpLeft, lessThanOrEqualTo(0.7));
      final locked = boss.jumpAt;
      run.player.position = const Vec2(11.5, 9.5);
      final hp = run.player.hp;
      while (boss.isJumping) {
        run.step();
      }
      expect(boss.jumpAt, locked);
      expect(boss.position, locked);
      expect(run.player.hp, hp);
    });

    test('the shadow follows at 80% of the player\'s base speed', () {
      final (run, boss) = facing('jump');
      run.step();
      // Far enough that it keeps going for the whole half second.
      run.player.position = const Vec2(12.5, 16.5);
      final from = boss.jumpAt;
      runFor(run, 0.5);
      expect(
        boss.jumpAt.distanceTo(from),
        closeTo(run.rules.player.speed * 0.8 * 0.5, 0.05),
      );
    });

    test('landing on someone hurts them; in the air nothing hits it', () {
      final (run, boss) = facing('jump');
      run.step();
      expect(run.enemies.contains(boss), isTrue);
      final hp = run.player.hp;
      runFor(run, 2.1);
      expect(run.player.hp, lessThanOrEqualTo(hp - 20 + 1e-9));
    });

    test(
      'underground: three strikes, the follow-ups where the target went',
      () {
        final (run, boss) = facing('burrow');
        run.step();
        // It shudders a second before it goes under (2026-10-23).
        expect(boss.isWindingUp, isTrue);
        expect(boss.isBurrowed, isFalse);
        runFor(run, 1.05);
        expect(boss.isBurrowed, isTrue);
        expect(boss.burrowStrikes, 3);
        final hp = run.player.hp;
        // Standing still: the first claw and both follow-ups land.
        runFor(run, 1.0 + 0.7 + 0.4 + 0.4 + 0.1);
        expect(boss.isBurrowed, isFalse);
        // Three claws (and maybe a bite once it is up).
        expect(run.player.hp, lessThanOrEqualTo(hp - 30 + 1e-9));
        expect(run.player.hp, greaterThan(hp - 32));
        // It comes up where the last claw came.
        expect(boss.position.distanceTo(run.player.position), lessThan(0.6));
      },
    );

    test('a step aside after the blink dodges one claw, not the next', () {
      final (run, boss) = facing('burrow');
      run.step();
      runFor(run, 1.0);
      runFor(run, 1.2);
      // Locked under the player: step aside before it comes.
      run.player.position = const Vec2(12.5, 10.5);
      final hp = run.player.hp;
      runFor(run, 0.55);
      expect(run.player.hp, hp, reason: 'the first claw missed');
      // The next one goes where the player is now.
      expect(boss.burrowAt.distanceTo(run.player.position), lessThan(0.01));
      runFor(run, 0.45);
      expect(run.player.hp, closeTo(hp - 10, 1e-9));
    });

    test('gas: it stops, winds up a second, spews all around and stays put '
        'until the gas is gone', () {
      final (run, boss) = facing('cloud0');
      run.player.position = boss.position + const Vec2(1.5, 0);
      final spot = boss.position;
      run.step();
      expect(boss.isWindingUp, isTrue);
      expect(boss.isAttacking, isTrue);
      expect(run.clouds, isEmpty);
      runFor(run, 1.05);
      expect(run.clouds, hasLength(1));
      expect(run.clouds.single.reach, lessThan(0.2));
      final hp = run.player.hp;
      runFor(run, 2.85);
      expect(run.player.hp, lessThan(hp));
      expect(boss.position, spot, reason: 'it stood where it spewed');
      runFor(run, 0.2);
      expect(run.clouds, isEmpty);
      expect(boss.holdLeft, 0);
    });

    test('gas ahead spreads out as a fan toward the target, not behind', () {
      final (run, boss) = facing('cloud1');
      final spot = boss.position;
      run.step();
      runFor(run, 2.0);
      final cloud = run.clouds.single;
      expect(cloud.fan, greaterThan(0));
      final toward = (run.player.position - spot).normalized();
      expect(cloud.covers(spot + toward * 0.9, 0.1), isTrue);
      expect(cloud.covers(spot - toward * 0.9, 0.1), isFalse);
      expect(boss.position, spot);
    });

    test('kicked sand goes behind the way it moved, only at one behind it '
        '(2026-11-03)', () {
      final (run, boss) = facing('cloud2');
      final spot = boss.position;
      boss.heading = const Vec2(1, 0);
      run.player.position = spot + const Vec2(1.5, 0);
      run.step();
      expect(boss.isWindingUp, isFalse, reason: 'the target is ahead of it');
      boss
        ..position = spot
        ..heading = const Vec2(1, 0);
      run.player.position = spot - const Vec2(1.5, 0);
      run.step();
      expect(boss.isWindingUp, isTrue);
      runFor(run, 1.3);
      final cloud = run.clouds.single;
      expect(cloud.covers(spot - const Vec2(0.9, 0), 0.1), isTrue);
      expect(cloud.covers(spot + const Vec2(0.9, 0), 0.1), isFalse);
    });

    test(
      'charges in a row: three, each warned and aimed anew (2026-11-03)',
      () {
        final (run, boss) = facing('chain');
        run.player.position = boss.position + const Vec2(2, 0);
        run.step();
        expect(boss.isTelegraphing, isTrue);
        expect(boss.chargeChainLeft, 2);
        expect(boss.chargeDirection.x, greaterThan(0.99));
        runFor(run, 0.55 + 1 / 6);
        expect(boss.isTelegraphing, isTrue, reason: 'the second warning');
        expect(boss.chargeChainLeft, 1);
        run.player.position = boss.position + const Vec2(0, 2);
        runFor(run, 0.55 + 1 / 6);
        expect(boss.chargeChainLeft, 0);
        expect(boss.isTelegraphing, isTrue, reason: 'the third warning');
        expect(boss.chargeDirection.y, greaterThan(0.8));
        runFor(run, 0.55 + 1 / 6);
        expect(boss.isTelegraphing || boss.isCharging, isFalse);
        expect(boss.cooldowns['gap'], greaterThan(0));
      },
    );

    test('every boss swings at whoever is next to it', () {
      final (run, boss) = facing('none');
      run.player.position = boss.position + const Vec2(0.7, 0);
      run.step();
      expect(boss.swingLeft, greaterThan(0));
      expect(boss.swingAt, run.player.position);
    });

    test('shots go out as a fan toward the target', () {
      final (run, boss) = facing('shot0');
      run.step();
      final shots = run.bullets.where((b) => b.owner == boss.id).toList();
      expect(shots, hasLength(5));
      expect(boss.isAttacking, isTrue);
    });

    test('the pattern overdue the longest goes first, so none starves '
        '(2026-11-02)', () {
      final (run, boss) = facing('jump');
      boss.cooldowns
        ..['jump'] = -1
        ..['shot0'] = -5;
      run.step();
      expect(boss.isJumping, isFalse);
      expect(run.bullets.where((b) => b.owner == boss.id), hasLength(5));
    });

    test('notices a body just outside its area, not one farther off '
        '(2026-11-02)', () {
      final (run, boss) = facing('none');
      // Clear of its own swing and with no pattern coming.
      final inside = [...run.bossArea]..sort((a, b) => b.x.compareTo(a.x));
      final edge = inside.first;
      boss.position = Vec2(edge.x - 2.5, edge.y + 0.5);
      run.player.position = Vec2(edge.x + 1.2, edge.y + 0.5);
      run.step();
      expect(boss.target, run.player.id);
      run.player.position = Vec2(edge.x + 1.9, edge.y + 0.5);
      run.step();
      expect(boss.target, isNull);
    });

    test('its fall is counted for those in the run, however it ends '
        '(2026-11-02)', () {
      final (run, boss) = facing('none');
      boss.hp = 0;
      run.step();
      run.apply(const GoHome());
      final result = run.result!;
      expect(result.bossKilled, isTrue);
      expect(RaidResult.fromJson(result.toJson()).bossKilled, isTrue);
      final command = result.homecoming(catalog) as ReturnHome;
      expect(command.bossKilledIn, 'zone_boss_open');
    });

    test('a run with gas about saves and comes back the same', () {
      final (run, _) = facing('cloud0');
      run.step();
      runFor(run, 1.05);
      expect(run.boss!.holdLeft, greaterThan(0));
      final restored = RaidSimulation.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
        catalog,
      );
      expect(jsonEncode(restored.toJson()), jsonEncode(run.toJson()));
      expect(restored.clouds, hasLength(1));
    });
  });

  group('boss rework (2026-12-07)', () {
    (RaidSimulation, RaidEnemy) facing(String pattern) {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'zone_boss_open',
        seed: 1,
        food: 100,
      );
      run.player
        ..weapon = 'blank'
        ..position = const Vec2(12.5, 12.5);
      final boss = run.boss!;
      for (final key in boss.cooldowns.keys) {
        boss.cooldowns[key] = key == pattern ? 0 : 100;
      }
      return (run, boss);
    }

    void runFor(RaidSimulation run, double seconds) {
      final steps = (seconds / run.stepSeconds).round();
      for (var i = 0; i < steps && run.outcome == null; i++) {
        run.step();
      }
    }

    test('a spinning charge twice, hitting as wide as its arms', () {
      final (run, boss) = facing('spin');
      run.player.position = boss.position + const Vec2(2, 0);
      run.step();
      expect(boss.isTelegraphing, isTrue);
      expect(boss.chargeSpin, isTrue);
      expect(boss.chargeChainLeft, 1);
      // Off to the side of its path, but inside the arms' band.
      run.player.position = boss.position + const Vec2(0.6, 1.4);
      final hp = run.player.hp;
      runFor(run, 0.75);
      expect(run.player.hp, lessThan(hp), reason: 'swept by the arms');
      expect(boss.isTelegraphing, isTrue, reason: 'the second warning');
      expect(boss.chargeChainLeft, 0);
      runFor(run, 0.75);
      expect(boss.isTelegraphing || boss.isCharging, isFalse);
      expect(boss.chargeSpin, isFalse);
    });

    test('a plain charge only hits what its body runs into', () {
      final (run, boss) = facing('chain');
      run.player.position = boss.position + const Vec2(2, 0);
      run.step();
      expect(boss.chargeSpin, isFalse);
      run.player.position = boss.position + const Vec2(0.6, 1.4);
      final hp = run.player.hp;
      runFor(run, 0.5 + 1 / 6);
      expect(run.player.hp, hp);
    });

    test('jumps in a row: up again from each landing', () {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'zone_boss_open',
        seed: 1,
        food: 100,
      );
      run.player
        ..weapon = 'blank'
        ..position = const Vec2(12.5, 12.5);
      final boss = run.boss!;
      for (final key in boss.cooldowns.keys) {
        boss.cooldowns[key] = 100;
      }
      boss
        ..jumpLeft = 2
        ..jumpAt = boss.position
        ..jumpChainLeft = 1;
      runFor(run, 2.05);
      expect(boss.isJumping, isTrue, reason: 'the second jump');
      expect(boss.jumpChainLeft, 0);
      runFor(run, 2.05);
      expect(boss.isJumping, isFalse);
      expect(boss.cooldowns['gap'], greaterThan(0));
    });

    test('a spiral of gas: puffs further out and further round', () {
      final (run, boss) = facing('spiral');
      run
        ..step()
        ..step();
      expect(boss.isSpiralling, isTrue);
      expect(boss.isAttacking, isTrue);
      final first = run.clouds.length;
      expect(first, 3, reason: 'a puff per arm at once');
      final spot = boss.position;
      while (boss.isSpiralling) {
        run.step();
      }
      expect(boss.position, spot, reason: 'it spins in place');
      final far = run.clouds
          .map((c) => c.position.distanceTo(spot))
          .reduce(math.max);
      expect(far, greaterThan(2));
      expect(boss.cooldowns['gap'], greaterThan(0));
    });

    test('shaking out little ones: after a shudder, all round, for its '
        'target, no more than it may keep, leaving no loot', () {
      final (run, boss) = facing('summon');
      final before = run.enemies.length;
      run.step();
      expect(boss.isWindingUp, isTrue);
      expect(boss.windupCloud, RaidSimulation.summonWindup);
      runFor(run, 1.05);
      final little = run.enemies.where((e) => e.summoner == boss.id).toList();
      expect(little, hasLength(4));
      expect(run.enemies.length, before + 4);
      for (final one in little) {
        expect(one.target, run.player.id);
      }
      // Two more fit under the cap of six.
      boss.cooldowns['summon'] = 0;
      boss.cooldowns['gap'] = 0;
      run.step();
      runFor(run, 1.05);
      expect(run.enemies.where((e) => e.summoner == boss.id), hasLength(6));
      // At the cap it does not try.
      boss.cooldowns['summon'] = 0;
      boss.cooldowns['gap'] = 0;
      run.step();
      expect(boss.isWindingUp, isFalse);
      // Its little ones leave nothing.
      final piles = run.piles.length;
      final floor = run.floorItems.length;
      for (final one in little) {
        one.hp = 0;
      }
      run.step();
      expect(run.piles.length, piles);
      expect(run.floorItems.length, floor);
      // And they come back from a save.
      final restored = RaidSimulation.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
        catalog,
      );
      expect(
        restored.enemies.where((e) => e.summoner == boss.id),
        hasLength(2),
      );
    });
  });

  group('active skills (2026-11-10)', () {
    const zapper = CompanionStart(
      potatoId: 1,
      type: PotatoType.combat,
      grade: Grade.legendary,
      abilities: ['combat.zap'],
      style: CombatStyle.melee,
    );

    test('lightning hurts and stuns every enemy round the potato', () {
      final run = openRun(team: [zapper]);
      final potato = run.companions.single;
      final near = addEnemy(run, 'brute', potato.position + const Vec2(1.5, 0));
      final far = addEnemy(run, 'brute', potato.position + const Vec2(6, 0));
      expect(run.canUseSkill(potato), isTrue);

      expect(run.apply(UseSkill(potato.id)), isNull);
      expect(near.hp, lessThan(near.maxHp));
      expect(near.isStunned, isTrue);
      expect(far.hp, far.maxHp);
      expect(potato.skillLeft, 20);
      final cast = run.takeEvents().whereType<CompanionSkill>().single;
      expect(cast.skill, RaidSkill.lightning);
      expect(cast.targets, [near.id]);

      // A stunned enemy stands still, then moves again.
      final at = near.position;
      near.target = run.player.id;
      runFor(run, 0.5);
      expect(near.position, at);
      runFor(run, 1);
      expect(near.isStunned, isFalse);
      expect(run.apply(UseSkill(potato.id)), RaidRejection.skillNotReady);
    });

    test('with nothing in reach, lightning is refused and stays ready', () {
      final run = openRun(team: [zapper]);
      final potato = run.companions.single;
      expect(run.apply(UseSkill(potato.id)), RaidRejection.noSkillTarget);
      expect(potato.skillLeft, 0);
    });

    test('a heal mends the player and their standing potatoes by half their '
        'health, never a fallen one (2026-11-11)', () {
      final run = openRun(
        team: const [
          CompanionStart(
            potatoId: 1,
            type: PotatoType.buff,
            grade: Grade.legendary,
            abilities: ['buff.raise'],
          ),
          CompanionStart(
            potatoId: 2,
            type: PotatoType.food,
            grade: Grade.normal,
          ),
          CompanionStart(
            potatoId: 3,
            type: PotatoType.food,
            grade: Grade.normal,
          ),
        ],
      );
      final [healer, a, b] = run.companions;
      final player = run.player;
      expect(run.apply(UseSkill(healer.id)), RaidRejection.noSkillTarget);
      player.hp = player.maxHp * 0.2;
      a.hp = a.maxHp * 0.8;
      b.hp = 0;
      expect(run.apply(UseSkill(healer.id)), isNull);
      expect(player.hp, closeTo(player.maxHp * 0.7, 1e-9));
      expect(a.hp, a.maxHp, reason: 'never above its most health');
      expect(b.hp, 0, reason: 'a fallen potato stays down');
      expect(run.apply(UseSkill(healer.id)), RaidRejection.skillNotReady);
    });

    test('a burst scatters baby potatoes for anyone to pick up', () {
      final run = openRun(
        food: 0,
        team: const [
          CompanionStart(
            potatoId: 1,
            type: PotatoType.food,
            grade: Grade.normal,
            level: 23,
            abilities: ['food.pop'],
          ),
        ],
      );
      final potato = run.companions.single;
      expect(run.apply(UseSkill(potato.id)), isNull);
      // Five, and one more for each ten levels.
      expect(run.floorItems, hasLength(7));
      for (final item in run.floorItems) {
        expect(item.stack.item, catalog.rules.raid.food.item);
        expect(
          item.position.distanceTo(potato.position),
          lessThanOrEqualTo(catalog.rules.raid.companion.skills.burstRadius),
        );
      }
    });

    test('a clone\'s lightning warns first, then stuns the player', () {
      final run = RaidSimulation.start(
        catalog: catalog,
        zone: 'clone_open',
        seed: 1,
        food: 100,
      )..step();
      final clone = run.clones.single;
      final potato = RaidCompanion(
        id: 9000,
        position: run.player.position + const Vec2(1, 0),
        radius: 0.3,
        maxHp: 50,
        potatoId: 0,
        type: PotatoType.combat,
        grade: Grade.legendary,
        level: 0,
        abilities: const ['combat.zap'],
        slot: 0,
        lifeLeft: 1,
        style: CombatStyle.melee,
        team: clone.id,
      );
      clone.companions.add(potato);
      run
        ..takeEvents()
        ..step();
      final warned = run.takeEvents().whereType<CompanionSkill>().single;
      expect(warned.warning, greaterThan(0));
      expect(warned.targets, isEmpty);
      final hp = run.player.hp;
      runFor(run, catalog.rules.raid.companion.skills.warningSeconds + 0.05);
      final landed = run.takeEvents().whereType<CompanionSkill>().single;
      expect(landed.targets, contains(run.player.id));
      expect(run.player.hp, lessThan(hp));
      expect(run.player.isStunned, isTrue);

      // Stunned, the stick does nothing.
      final at = run.player.position;
      run.setMove(const Vec2(1, 0));
      runFor(run, 0.3);
      expect(run.player.position, at);
    });

    test('a save keeps stuns and cooldowns', () {
      final run = openRun(team: [zapper]);
      final potato = run.companions.single;
      final rat = addEnemy(run, 'brute', potato.position + const Vec2(1, 0));
      run.apply(UseSkill(potato.id));
      final restored = RaidSimulation.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
        catalog,
      );
      expect(restored.companions.single.skillLeft, potato.skillLeft);
      expect(
        restored.enemies.singleWhere((e) => e.id == rat.id).stunLeft,
        rat.stunLeft,
      );
    });
  });

  group('story script orders (2026-11-14)', () {
    test('a held enemy stays put and does not attack', () {
      final run = openRun();
      final biter = addEnemy(
        run,
        'biter',
        run.player.position + const Vec2(1, 0),
      );
      run.holdByScript(biter.id, held: true);
      final at = biter.position;
      final hp = run.player.hp;
      runFor(run, 2);
      expect(biter.position, at);
      expect(run.player.hp, hp);

      run.holdByScript(biter.id, held: false);
      runFor(run, 2);
      expect(run.player.hp, lessThan(hp), reason: 'its own again');
    });

    test('the script ends the run: everyone gets out (2026-11-16)', () {
      final run = openRun();
      run.scriptEnd();
      expect(run.outcome, RaidOutcome.extracted);
    });

    test("an enemy's ordered attack shows and hurts nobody", () {
      final run = openRun();
      final spitter = addEnemy(
        run,
        'spitter',
        run.player.position + const Vec2(2, 0),
      );
      run.holdByScript(spitter.id, held: true);
      final hp = run.player.hp;
      expect(
        run.scriptAttack(spitter.id, 'ranged', run.player.position),
        isTrue,
      );
      expect(spitter.attackCooldown, greaterThan(0), reason: 'the pose');
      expect(run.bullets.where((b) => b.owner == spitter.id), isNotEmpty);
      runFor(run, 1.5);
      expect(run.player.hp, hp);
      expect(
        run.scriptAttack(spitter.id, 'jump', run.player.position),
        isFalse,
      );
    });

    group('a boss', () {
      (RaidSimulation, RaidEnemy) held() {
        final run = RaidSimulation.start(
          catalog: catalog,
          zone: 'zone_boss_open',
          seed: 1,
          food: 100,
        );
        run.player
          ..weapon = 'blank'
          ..position = const Vec2(12.5, 12.5);
        final boss = run.boss!;
        run.holdByScript(boss.id, held: true);
        return (run, boss);
      }

      test('held, it starts no pattern of its own', () {
        final (run, boss) = held();
        for (final key in boss.cooldowns.keys) {
          boss.cooldowns[key] = 0;
        }
        final hp = run.player.hp;
        runFor(run, 3);
        expect(boss.isHidden || boss.isWindingUp || boss.isCharging, isFalse);
        expect(run.player.hp, hp);
      });

      for (final attack in [
        'charge',
        'charge_chain',
        'jump',
        'burrow',
        'cloud:1',
        'shot:1',
      ]) {
        test('$attack plays through and hurts nobody', () {
          final (run, boss) = held();
          final hp = run.player.hp;
          expect(
            run.scriptAttack(
              boss.id,
              attack,
              run.player.position,
              targetId: run.player.id,
            ),
            isTrue,
          );
          expect(run.scriptHolds(boss.id), isTrue);
          var shown = false;
          for (var i = 0; i < (8 / run.stepSeconds).round(); i++) {
            run.step();
            shown |=
                boss.isHidden ||
                boss.isWindingUp ||
                boss.isCharging ||
                boss.isTelegraphing ||
                boss.poseLeft > 0 ||
                run.clouds.isNotEmpty;
          }
          expect(shown, isTrue);
          expect(run.player.hp, hp);
          expect(run.scriptHolds(boss.id), isTrue, reason: 'still walked');
          run.holdByScript(boss.id, held: false);
          expect(run.scriptHolds(boss.id), isFalse);
        });
      }

      test('a pattern it lacks is refused', () {
        final (run, boss) = held();
        expect(
          run.scriptAttack(boss.id, 'shot:2', run.player.position),
          isFalse,
        );
        expect(
          run.scriptAttack(boss.id, 'melee', run.player.position),
          isFalse,
        );
        expect(run.scriptHolds(boss.id), isTrue);
      });
    });

    test('the farmer shoots at a spot for show, then auto-aims again', () {
      final run = openRun();
      final brute = addEnemy(
        run,
        'brute',
        run.player.position + const Vec2(2, 0),
      );
      final hp = brute.hp;
      final spot = run.player.position + const Vec2(0, -3);
      run.scriptShoot(run.members.single, spot, 1);
      final shots = <RaidBullet>{};
      for (var i = 0; i < (1 / run.stepSeconds).round(); i++) {
        run.step();
        shots.addAll(run.bullets.where((b) => b.owner == run.player.id));
      }
      expect(shots, isNotEmpty);
      expect(shots.every((b) => b.velocity.y < 0), isTrue, reason: 'upward');
      expect(brute.hp, hp);
      runFor(run, 2);
      expect(brute.hp, lessThan(hp), reason: 'auto-aim again');
    });

    test('the farmer dashes where told, ready or not', () {
      final run = openRun();
      run.player.dashCooldown = 5;
      final from = run.player.position;
      run.scriptDash(run.members.single, from + const Vec2(-3, 0));
      expect(run.player.isDashing, isTrue);
      runFor(run, 0.5);
      expect(run.player.position.x, lessThan(from.x - 0.5));
    });
  });

  test('a watched run: the player is no one there (2026-11-14)', () {
    final run = openRun()..watching = true;
    final biter = addEnemy(
      run,
      'biter',
      run.player.position + const Vec2(1, 0),
    );
    final food = run.bag.countOf('food');
    runFor(run, 3);
    expect(biter.target, isNull);
    expect(run.player.hp, run.player.maxHp);
    expect(run.bag.countOf('food'), food);
    expect(run.bullets, isEmpty);
  });
}
