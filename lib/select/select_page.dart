import 'package:flutter/material.dart';
import 'package:memory_game/shared/utils.dart' as utils;

bool tematica_fruita = false;
bool tematica_videojocs = false;
bool tematica_objectes = false;

class SelectPage extends StatelessWidget {
  const SelectPage({super.key});

  void _selectTheme(
      BuildContext context, {
        required String theme,
      }) {
    tematica_fruita = theme == 'fruites';
    tematica_videojocs = theme == 'videojocs';
    tematica_objectes = theme == 'objectes';

    final args = ModalRoute.of(context)?.settings.arguments as Map?;

    Navigator.pushNamed(
      context,
      'game',
      arguments: {'theme': theme, 'level': args?['level']},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: utils.blueColor,
      appBar: AppBar(
        title: const Text("Selecciona la tematica"),
        foregroundColor: Colors.white,
        backgroundColor: utils.blueColor,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            TextButton(
              onPressed: () => _selectTheme(context, theme: 'fruites'),
              child: Text(
                'Fruita',
                style: TextStyle(
                  color: utils.whiteColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => _selectTheme(context, theme: 'videojocs'),
              child: Text(
                'Videojocs',
                style: TextStyle(
                  color: utils.whiteColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => _selectTheme(context, theme: 'objectes'),
              child: Text(
                'Objectes',
                style: TextStyle(
                  color: utils.whiteColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}