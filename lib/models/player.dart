import 'package:flutter/material.dart';

class Player {
  final String id;
  String name;
  Color color;
  int score;

  Player({
    required this.id,
    required this.name,
    required this.color,
    this.score = 0,
  });
}
