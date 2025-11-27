// Propósito del Archivo:
// 3. Hacerse "clickable" (con GestureDetector) para llamar a la función 'onTap'.
// 4. Dibujar un borde azul (feedback visual) si la variable 'selected' es verdadera.

import 'package:flutter/material.dart';
import '../../domain/entities/character.dart';

class CharacterWidget extends StatelessWidget {
  final Character character;
  final double width;
  final double height;
  final bool selected;
  final VoidCallback? onTap;
  const CharacterWidget({super.key, required this.character, required this.width, required this.height, this.selected = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    // CÓDIGO QUE DECIDE QUÉ IMAGEN MOSTRAR
    // Elige la imagen del robot o del científico.
    final base = character.type == CharacterType.robot 
        ? 'assets/images/robot_px_1.png' 
        : 'assets/images/scientist_px_1.png';
        
    // CÓDIGO QUE HACE AL PERSONAJE "CLICKEABLE"
    return GestureDetector(
      onTap: onTap, 
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          // CÓDIGO QUE MUESTRA EL BORDE DE SELECCIÓN
          // Si 'selected' es true, dibuja un borde azul.
          border: selected ? Border.all(color: Colors.blueAccent, width: 3) : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Image.asset(base, width: width, height: height),
      ),
    );
  }
}