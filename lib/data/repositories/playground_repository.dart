import 'package:flutter/material.dart';
import 'package:idle_game/core/styles/app_icons.dart';
import 'package:idle_game/data/models/creature/encounter_model.dart';
import 'package:idle_game/data/models/creature/worker_model.dart';
import 'package:idle_game/data/models/encounter_scene_model.dart';
import 'package:idle_game/data/models/playground_model.dart';
import 'package:idle_game/data/models/resource_model.dart';
import 'package:idle_game/data/models/rest_scene_model.dart';
import 'package:idle_game/data/models/scene_model.dart';
import 'package:idle_game/utils/weighted_list.dart';
import 'package:sqflite/sqflite.dart';

class PlaygroundRepository {
  PlaygroundRepository(this._db);

  final Database _db;

  Future<Set<PlaygroundModel>> getPlaygrounds() async {
    final rows = await _db.rawQuery('''
      SELECT p.id, p.name, p.worker_id,
             pa.active_scene,
             pa.first_scene_level, pa.second_scene_level, pa.third_scene_level,
             a.first_scene_id, a.second_scene_id, a.third_scene_id
      FROM playground p
      JOIN playground_adventure pa ON pa.playground_id = p.id
      JOIN adventure_referential a ON a.id = pa.adventure_id
      ORDER BY p.position
    ''');

    final playgrounds = <PlaygroundModel>{};
    for (final row in rows) {
      playgrounds.add(await _toPlayground(row));
    }
    return playgrounds;
  }

  Future<PlaygroundModel> _toPlayground(Map<String, Object?> row) async {
    final id = row['id'] as int;
    final activeScene = row['active_scene'] as int;

    // Scene model ids are unique across playgrounds: playground id + position
    Future<SceneModel> scene(int position, String prefix) => _getScene(
      referentialId: row['${prefix}_scene_id'] as int,
      id: id + position,
      playgroundId: id,
      level: row['${prefix}_scene_level'] as int,
      active: activeScene == position,
    );

    return PlaygroundModel(
      id: id,
      name: row['name'] as String,
      worker: await _getWorker(row['worker_id'] as int),
      firstScene: await scene(0, 'first') as EncounterSceneModel,
      secondScene: await scene(1, 'second') as EncounterSceneModel,
      thirdScene: await scene(2, 'third') as RestSceneModel,
    );
  }

  Future<WorkerModel> _getWorker(int id) async {
    final rows = await _db.rawQuery(
      '''
      SELECT w.level, w.experience, w.health, w.stamina, c.*
      FROM worker w
      JOIN creature_referential c ON c.id = w.creature_id
      WHERE w.id = ?
      ''',
      [id],
    );
    final row = rows.single;
    final level = row['level'] as int;
    final levelsGained = level - 1;

    return WorkerModel(
      name: row['name'] as String,
      primaryIcon: AppIcons.of(row['primary_icon'] as String),
      secondaryIcon: AppIcons.of(row['secondary_icon'] as String),
      spriteSheet: row['sprite_sheet'] as String?,
      level: level,
      maxLevel: row['max_level'] as int,
      experience: _double(row['experience']),
      maxHealth:
          _double(row['default_health']) +
          _double(row['health_increment']) * levelsGained,
      health: _double(row['health']),
      healthIncreasePerLevel: _double(row['health_increment']),
      maxStamina:
          _double(row['default_stamina']) +
          _double(row['stamina_increment']) * levelsGained,
      stamina: _double(row['stamina']),
      staminaIncreasePerLevel: _double(row['stamina_increment']),
      damage:
          _double(row['default_damage']) +
          _double(row['damage_increment']) * levelsGained,
      damageIncreasePerLevel: _double(row['damage_increment']),
      staminaCostPerAttack: _double(row['stamina_cost']),
    );
  }

  Future<SceneModel> _getScene({
    required int referentialId,
    required int id,
    required int playgroundId,
    required int level,
    required bool active,
  }) async {
    final rows = await _db.rawQuery(
      '''
      SELECT s.*, rt.name AS upgrade_cost_type
      FROM scene_referential s
      JOIN resource_type_referential rt
        ON rt.id = s.upgrade_cost_resource_type_id
      WHERE s.id = ?
      ''',
      [referentialId],
    );
    final row = rows.single;

    final name = row['name'] as String;
    final icon = AppIcons.of(row['icon'] as String);
    final backgroundColor = Color(row['background_color'] as int);
    final spriteSheet = row['sprite_sheet'] as String?;
    final upgradeCostType = ResourceType.values.byName(
      row['upgrade_cost_type'] as String,
    );
    final maxLevel = row['generation_rate_max_level'] as int;

    if (row['type'] == 'rest') {
      return RestSceneModel(
        id: id,
        playgroundId: playgroundId,
        name: name,
        icon: icon,
        backgroundColor: backgroundColor,
        spriteSheet: spriteSheet,
        generationRateUpgradeCostType: upgradeCostType,
        generationRateLevel: level,
        generationRateMaxLevel: maxLevel,
        active: active,
        healthRegenPerSecond: _double(row['health_regen_per_second']),
        staminaRegenPerSecond: _double(row['stamina_regen_per_second']),
      );
    }

    return EncounterSceneModel(
      id: id,
      playgroundId: playgroundId,
      name: name,
      icon: icon,
      backgroundColor: backgroundColor,
      spriteSheet: spriteSheet,
      generationRateUpgradeCostType: upgradeCostType,
      generationRateLevel: level,
      generationRateMaxLevel: maxLevel,
      active: active,
      encounters: await _getEncounters(referentialId),
    );
  }

  Future<WeightedList<EncounterModel>> _getEncounters(int sceneId) async {
    // EncounterModel holds a single loot entry: one loot_pool row per creature
    final rows = await _db.rawQuery(
      '''
      SELECT c.*, se.encounter_rate, lp.amount, rt.name AS loot_type
      FROM scene_encounters_referential se
      JOIN creature_referential c ON c.id = se.creature_id
      JOIN loot_pool_referential lp ON lp.creature_id = c.id
      JOIN resource_type_referential rt ON rt.id = lp.resource_type_id
      WHERE se.scene_id = ?
      ''',
      [sceneId],
    );

    return WeightedList({
      for (final row in rows)
        EncounterModel(
          name: row['name'] as String,
          type: ResourceType.values.byName(row['loot_type'] as String),
          reward: _double(row['amount']),
          primaryIcon: AppIcons.of(row['primary_icon'] as String),
          secondaryIcon: AppIcons.of(row['secondary_icon'] as String),
          spriteSheet: row['sprite_sheet'] as String?,
          maxLevel: row['max_level'] as int,
          maxHealth: _double(row['default_health']),
          healthIncreasePerLevel: _double(row['health_increment']),
          maxStamina: _double(row['default_stamina']),
          staminaIncreasePerLevel: _double(row['stamina_increment']),
          damage: _double(row['default_damage']),
          damageIncreasePerLevel: _double(row['damage_increment']),
          staminaCostPerAttack: _double(row['stamina_cost']),
        ): _double(
          row['encounter_rate'],
        ),
    });
  }

  static double _double(Object? value) => (value as num).toDouble();
}
