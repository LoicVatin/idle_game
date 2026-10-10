import 'package:flutter/material.dart';
import 'package:idle_game/data/models/resource_model.dart';
import 'package:idle_game/data/models/scene_model.dart';
import 'package:idle_game/core/styles/app_colors.dart';

class RestSceneModel extends SceneModel {
  final double healthRegenPerSecond;
  final double staminaRegenPerSecond;

  RestSceneModel({
    required super.id,
    required super.playgroundId,
    super.name = 'Resting Spot',
    super.icon = Icons.fireplace_outlined,
    super.backgroundColor = AppColors.lightBlue,
    super.spriteSheet,
    super.generationRateUpgradeCostType = ResourceType.food,
    super.active,
    super.generationRateLevel = 1,
    super.generationRateMaxLevel = 10,
    this.healthRegenPerSecond = 5,
    this.staminaRegenPerSecond = 10,
  }) : super(generationRatePerSecond: 0.1, generationRateUpgradeAmount: 0.1);
}
