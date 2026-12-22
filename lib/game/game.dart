import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:memory_game/game/game_logic.dart';
import 'package:memory_game/game/widgets/board.dart';
import 'package:memory_game/shared/utils.dart' as utils;
import 'package:memory_game/game/widgets/dialoag.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Game extends StatefulWidget {
  Game({Key? key}) : super(key: key);

  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  final GameLogic _game = GameLogic();

  var levelForCardCount = 0;
  var tries = 0;
  var score = 0;
  var axisNumber = 4;
  late Timer timer;
  int startTime = 60;
  String level = '';
  var complete = 0;
  bool _gameEnded = false;
  bool _initialized = false;

  final AudioPlayer _player = AudioPlayer();

  final ConfettiController _confetti =
  ConfettiController(duration: const Duration(seconds: 3));

  Future<void> _endGame(String title) async {
    if (_gameEnded) return;
    _gameEnded = true;
    timer.cancel();

    int best = 0;
    bool isRecord = false;

    try {
      final prefs = await SharedPreferences.getInstance();
      final levelKey =
      _game.level.toString().isEmpty ? 'default' : '${_game.level}';
      final key = 'highscore_$levelKey';
      best = prefs.getInt(key) ?? 0;
      isRecord = score > best;
      if (isRecord) {
        await prefs.setInt(key, score);
        best = score;
      }
    } catch (e, st) {
      log('Error guardant high score: $e', stackTrace: st);
    }

    if (!mounted) return;
    _showDialog(
      title,
      'Tu puntuación fue de: $score\n${isRecord ? '¡Nuevo récord!' : 'Récord: $best'}',
    );
    if (isRecord) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _confetti.play();
      });
    }
  }

  @override
  void dispose() {
    _player.dispose();
    _confetti.dispose();
    timer.cancel();
    super.dispose();
  }

  void startTimer(BuildContext context) {
    const oneSecond = Duration(seconds: 1);
    timer = Timer.periodic(oneSecond, (timer) {
      if (_gameEnded) {
        timer.cancel();
        return;
      }
      if (startTime <= 1) {
        setState(() {
          startTime = 0;
        });
        timer.cancel();
        _endGame('Game Over');
      } else {
        setState(() {
          startTime--;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();

    startTimer(context);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;
    _initialized = true;
    _game.initGame(context);
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return WillPopScope(
      onWillPop: () async {
        bool willLeave = false;
        timer.cancel();
        await showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Seguro que quiere salir de la partida?'),
              actions: [
                ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: utils.redColor),
                    onPressed: () {
                      willLeave = true;
                      Navigator.of(context).pop();
                    },
                    child: const Text('Yes')),
                TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      startTimer(context);
                    },
                    child: const Text(
                      'No',
                      style: TextStyle(color: utils.blueColor),
                    ))
              ],
            ));
        return willLeave;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: utils.redColor,
        ),
        backgroundColor: utils.redColor,
        body: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              board('Time', '$startTime'),
              board('Score', '$score'),
              board('Moves', '$tries')
            ],
          ),
          SizedBox(
            height: screenWidth,
            width: screenWidth,
            child: GridView.builder(
                itemCount: _game.cardsImg!.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _game.axiCount,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  return GestureDetector(
                      onTap: () {
                        if (_gameEnded || startTime <= 0) return;
                        if (_game.cardsImg![index] != _game.hiddenCard ||
                            _game.matchCheck.length == 2) return;

                        setState(() {
                          tries++;

                          _game.cardsImg![index] = _game.card_list[index];

                          _game.matchCheck
                              .add({index: _game.card_list[index]});

                          if (_game.matchCheck.length == 2) {
                            if (_game.matchCheck[0].values.first ==
                                _game.matchCheck[1].values.first) {
                              score += 100;
                              complete += 1;
                              _player.play(
                                  AssetSource('sounds/match_synth_1.wav'));

                              _game.matchCheck.clear();
                              if (complete * 2 == _game.cardCount) {
                                score += startTime * 10;
                                _endGame('Ganaste');
                              }
                            } else {
                              Future.delayed(
                                  const Duration(milliseconds: 500), () {
                                if (!mounted || _gameEnded) return;
                                setState(() {
                                  _game.cardsImg![_game.matchCheck[0].keys
                                      .first] = _game.hiddenCard;
                                  _game.cardsImg![_game.matchCheck[1].keys
                                      .first] = _game.hiddenCard;

                                  _game.matchCheck.clear();
                                });
                              });
                            }
                          }
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                            color: utils.whiteColor,
                            borderRadius: BorderRadius.circular(10),
                            image: DecorationImage(
                                image: AssetImage(_game.cardsImg![index]),
                                fit: BoxFit.cover)),
                      ));
                }),
          ),
        ]),
      ),
    );
  }

  void _showDialog(String title, String info) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Stack(
          children: [
            AlertDialog(
              title: Text(title),
              content: Text(info),
              actions: [
                TextButton(
                  child: const Text('Ir a inicio'),
                  onPressed: () {
                    Navigator.of(dialogContext)
                        .pushNamedAndRemoveUntil('home', (route) => false);
                  },
                ),
              ],
            ),
            Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}