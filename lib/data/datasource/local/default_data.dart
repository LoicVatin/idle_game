import 'package:flutter/material.dart';
import 'package:idle_game/core/styles/app_colors.dart';
import 'package:sqflite/sqflite.dart';

// Resource type ids
const int _food = 1;
const int _wood = 2;
const int _stone = 3;

// Creature ids
const int _explorer = 1;
const int _tree = 2;
const int _trees = 3;
const int _pebbles = 4;
const int _wolf = 5;
const int _goblin = 6;
const int _deadTree = 7;
const int _rock = 8;
const int _hobgoblin = 9;
const int _stockpile = 10;

// Scene ids
const int _edgeOfTheWoods = 1;
const int _deepForest = 2;
const int _campFire = 3;

const int _forestAdventure = 1;

/// Inserts the default referential data and the first playground.
/// Called once, when the database is created.
Future<void> insertDefaultData(Database db) async {
  final batch = db.batch();

  // Referential
  batch.insert('resource_type_referential', {
    'id': _food,
    'name': 'food',
    'icon': 'grass_outlined',
    'color': AppColors.red.toARGB32(),
  });
  batch.insert('resource_type_referential', {
    'id': _wood,
    'name': 'wood',
    'icon': 'forest_outlined',
    'color': AppColors.darkBrown.toARGB32(),
  });
  batch.insert('resource_type_referential', {
    'id': _stone,
    'name': 'stone',
    'icon': 'landscape_outlined',
    'color': AppColors.lightGrey.toARGB32(),
  });

  void creature(
    int id,
    String name,
    String primaryIcon,
    String secondaryIcon,
    String? spriteSheet, {
    required double health,
    required double damage,
  }) {
    batch.insert('creature_referential', {
      'id': id,
      'name': name,
      'primary_icon': primaryIcon,
      'secondary_icon': secondaryIcon,
      'sprite_sheet': spriteSheet,
      'max_level': 100,
      'default_health': health,
      'health_increment': 25,
      'default_stamina': 50,
      'stamina_increment': 10,
      'default_damage': damage,
      'damage_increment': 1,
      'stamina_cost': 1,
    });
  }

  creature(
    _explorer,
    "Explorer",
    'hiking_outlined',
    'gavel_sharp',
    "adventurer",
    health: 100,
    damage: 1,
  );
  creature(
    _tree,
    "Tree",
    'park',
    'forest_outlined',
    "tree",
    health: 3,
    damage: 0,
  );
  creature(
    _trees,
    "Trees",
    'forest',
    'forest_outlined',
    "tree",
    health: 12,
    damage: 0,
  );
  creature(
    _pebbles,
    "Pebbles",
    'scatter_plot',
    'landscape_outlined',
    "rock",
    health: 5,
    damage: 0,
  );
  creature(
    _wolf,
    "Wolf",
    'pest_control_rodent',
    'grass_outlined',
    "wolf",
    health: 3,
    damage: 1,
  );
  creature(
    _goblin,
    "Goblin",
    'pest_control_rodent',
    'grass_outlined',
    "goblin",
    health: 3,
    damage: 1,
  );
  creature(
    _deadTree,
    "Dead Tree",
    'park',
    'forest_outlined',
    "tree",
    health: 2,
    damage: 0,
  );
  creature(
    _rock,
    "Rock",
    'landslide',
    'landscape_outlined',
    "rock",
    health: 4,
    damage: 0,
  );
  creature(
    _hobgoblin,
    "Hobgoblin",
    'savings',
    'grass_outlined',
    "hobgoblin",
    health: 5,
    damage: 10,
  );
  creature(
    _stockpile,
    "Stockpile",
    'inventory',
    'forest_outlined',
    null,
    health: 25,
    damage: 0,
  );

  void loot(int creatureId, int resourceTypeId, double amount) {
    batch.insert('loot_pool_referential', {
      'creature_id': creatureId,
      'resource_type_id': resourceTypeId,
      'drop_rate': 1,
      'amount': amount,
    });
  }

  loot(_tree, _wood, 5);
  loot(_trees, _wood, 15);
  loot(_pebbles, _stone, 3);
  loot(_wolf, _food, 5);
  loot(_goblin, _food, 5);
  loot(_deadTree, _wood, 2);
  loot(_rock, _stone, 5);
  loot(_hobgoblin, _food, 4);
  loot(_stockpile, _wood, 10);

  batch.insert('scene_referential', {
    'id': _edgeOfTheWoods,
    'type': 'encounter',
    'name': "Edge of the Woods",
    'icon': 'forest_outlined',
    'background_color': Colors.green.toARGB32(),
    'sprite_sheet': "field",
    'generation_rate_max_level': 5,
    'generation_rate_default_level': 0,
    'upgrade_cost_resource_type_id': _wood,
  });
  batch.insert('scene_referential', {
    'id': _deepForest,
    'type': 'encounter',
    'name': "Deep Forest",
    'icon': 'forest',
    'background_color': Colors.green.shade900.toARGB32(),
    'sprite_sheet': "dark_forest",
    'generation_rate_max_level': 5,
    'generation_rate_default_level': 0,
    'upgrade_cost_resource_type_id': _stone,
  });
  batch.insert('scene_referential', {
    'id': _campFire,
    'type': 'rest',
    'name': "Camp fire",
    'icon': 'fireplace_outlined',
    'background_color': Colors.green.shade600.toARGB32(),
    'sprite_sheet': "campfire",
    'generation_rate_max_level': 10,
    'generation_rate_default_level': 1,
    'upgrade_cost_resource_type_id': _food,
    'health_regen_per_second': 5,
    'stamina_regen_per_second': 10,
  });

  void encounter(int sceneId, int creatureId, double rate) {
    batch.insert('scene_encounters_referential', {
      'scene_id': sceneId,
      'creature_id': creatureId,
      'encounter_rate': rate,
    });
  }

  encounter(_edgeOfTheWoods, _tree, 1);
  encounter(_edgeOfTheWoods, _trees, 0.1);
  encounter(_edgeOfTheWoods, _pebbles, 0.2);
  encounter(_edgeOfTheWoods, _wolf, 2);
  encounter(_edgeOfTheWoods, _goblin, 0.5);
  encounter(_deepForest, _deadTree, 1);
  encounter(_deepForest, _rock, 0.5);
  encounter(_deepForest, _goblin, 2);
  encounter(_deepForest, _hobgoblin, 2);
  encounter(_deepForest, _stockpile, 0.1);

  batch.insert('adventure_referential', {
    'id': _forestAdventure,
    'name': "Forest",
    'first_scene_id': _edgeOfTheWoods,
    'second_scene_id': _deepForest,
    'third_scene_id': _campFire,
  });

  // Dynamic: first playground
  batch.insert('worker', {
    'id': 1,
    'level': 1,
    'experience': 0,
    'health': 100,
    'stamina': 50,
    'creature_id': _explorer,
  });
  batch.insert('playground', {
    'id': 0,
    'position': 0,
    'name': "Playground",
    'worker_id': 1,
  });
  batch.insert('playground_adventure', {
    'playground_id': 0,
    'adventure_id': _forestAdventure,
    'active_scene': 0,
    'first_scene_level': 0,
    'second_scene_level': 0,
    'third_scene_level': 1,
  });

  await batch.commit(noResult: true);
}
