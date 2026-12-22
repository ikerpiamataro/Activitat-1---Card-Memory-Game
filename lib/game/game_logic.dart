import 'dart:async';
import 'package:flutter/material.dart';

class GameLogic {
    String hiddenCard = 'assets/images/videojocs/box.png';
  List<String>? cardsImg;
  String level = '';

  late List<String> card_list = [];

  var axiCount = 0;
  var cardCount = 0;
  List<Map<int, String>> matchCheck = [];

  static const Map<String, List<String>> themes = {
    'fruites': [
      'Apple', 'Blueberry', 'Cherry', 'Grape', 'Kiwi', 'Lemon',
      'Orange', 'Pineapple', 'Strawberry', 'Watermelon', 'Carrot', 'Eggplant',
    ],
    'objectes': [
      'Alarm_Clock', 'Backpack', 'Bell', 'Camera', 'Crown', 'Guitar',
      'Heart', 'House', 'Key', 'Robot', 'Log', 'Trophy',
    ],
  };

  void initGame(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final difficult = args?['level'] as String? ?? 'easy';
    final theme = args?['theme'] as String? ?? 'unknown';
    level = difficult;

    debugPrint('Game init -> theme: $theme, level: $difficult');
    if (difficult == 'medium') {
      cardCount = 24;
      axiCount = 6;
      card_list = [
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/bomberman.png',
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/gamepad.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/game-pad.png',
        'assets/images/videojocs/game-pad.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/gamepad.png',
        'assets/images/videojocs/minecraft.png',
        'assets/images/videojocs/minecraft.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/bomberman.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/game-console.png',
      ];
    } else if (difficult == 'hard') {
      cardCount = 30;
      axiCount = 6;
      card_list = [
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/bomberman.png',
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/gamepad.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/game-pad.png',
        'assets/images/videojocs/game-pad.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/gamepad.png',
        'assets/images/videojocs/minecraft.png',
        'assets/images/videojocs/minecraft.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/bomberman.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/bomberman.png',
        'assets/images/videojocs/bomberman.png',
        'assets/images/videojocs/minecraft.png',
        'assets/images/videojocs/minecraft.png',
      ];
    } else {
      cardCount = 16;
      axiCount = 4;
      card_list = [
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/bomberman.png',
        'assets/images/videojocs/angry-birds.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/gamepad.png',
        'assets/images/videojocs/carnivorous-plant.png',
        'assets/images/videojocs/game-console.png',
        'assets/images/videojocs/game-pad.png',
        'assets/images/videojocs/game-pad.png',
        'assets/images/videojocs/gamepad.png',
        'assets/images/videojocs/minecraft.png',
        'assets/images/videojocs/minecraft.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/pick.png',
        'assets/images/videojocs/bomberman.png',
      ];
    }

    final images = themes[theme];
    if (images != null) {
      final picked = List<String>.of(images)..shuffle();
      final originals = card_list.toSet().toList();
      card_list = card_list
          .map((card) =>
      'assets/images/$theme/${picked[originals.indexOf(card)]}.png')
          .toList();
    }

    card_list.shuffle();
    if (theme == 'fruites') {
      hiddenCard = 'assets/images/fruites/Banana.png';
    } else if (theme == 'objectes') {
      hiddenCard = 'assets/images/objectes/Star.png';
    }

    cardsImg = List<String>.generate(cardCount, (index) {
      return hiddenCard;
    });
  }
}