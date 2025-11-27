// Propósito del Archivo:
// Este archivo define los MODELOS DE DATOS (las "plantillas" o "blueprints") del juego.
// No contiene lógica, solo define la ESTRUCTURA de los datos.

import '../../domain/entities/character.dart';

class GameStateModel {
  final List<Character> labA; // Quién está en Lab A
  final List<Character> labB; // Quién está en Lab B
  final List<Character> capsule; // Quién está en la nave
  final bool isCapsuleAtA; // Dónde está la nave
  final int moves; // Cuántos movimientos van
  final bool lost; // Estado de derrota
  final bool won; // Estado de victoria

  GameStateModel({
    required this.labA,
    required this.labB,
    required this.capsule,
    required this.isCapsuleAtA,
    required this.moves,
    required this.lost,
    required this.won,
  });

  // CÓDIGO 'copyWith'
  // Es una función de utilidad MUY común en Flutter.
  // Permite crear una COPIA EXACTA de este estado, pero cambiando
  // solo las propiedades que nos interesan (ej. `estadoActual.copyWith(moves: 5)`).
  // Es clave para la programación "inmutable".
  GameStateModel copyWith({
    List<Character>? labA,
    List<Character>? labB,
    List<Character>? capsule,
    bool? isCapsuleAtA,
    int? moves,
    bool? lost,
    bool? won,
  }) {
    return GameStateModel(
      labA: labA ?? List.from(this.labA),
      labB: labB ?? List.from(this.labB),
      capsule: capsule ?? List.from(this.capsule),
      isCapsuleAtA: isCapsuleAtA ?? this.isCapsuleAtA,
      moves: moves ?? this.moves,
      lost: lost ?? this.lost,
      won: won ?? this.won,
    );
  }
}