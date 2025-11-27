// Define los tipos de personajes posibles.
enum CharacterType { robot, scientist }


class Character {
  final String id; // Identificador único (ej. "robot_1")
  final CharacterType type; // Si es robot o científico
  final int originalIndex; // (No se usa actualmente en la lógica, pero útil para ordenar)
  
  Character({required this.id, required this.type, required this.originalIndex});

  // Función 'copyWith' para el personaje (misma lógica que arriba)
  Character copyWith({String? id, CharacterType? type, int? originalIndex}) {
    return Character(
      id: id ?? this.id,
      type: type ?? this.type,
      originalIndex: originalIndex ?? this.originalIndex,
    );
  }
}