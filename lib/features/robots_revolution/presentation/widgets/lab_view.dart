// Propósito del Archivo:
// Este widget define el aspecto visual de UN LABORATORIO (Alpha o Beta).
// ... (resto de comentarios)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/character.dart';
import '../controllers/game_controller.dart';
import 'character_widget.dart';

class LabView extends StatelessWidget {
  final String labName;
  final List<Character> characters;
  final String labAsset;

  const LabView({super.key, required this.labName, required this.characters, required this.labAsset});

  static const List<List<double>> hexPositions = [
    [0.42, 0.28], // Arriba izquierda
    [0.58, 0.28], // Arriba derecha
    [0.42, 0.49], // Centro izquierda
    [0.58, 0.49], // Centro derecha
    [0.42, 0.70], // Abajo izquierda
    [0.58, 0.70], // Abajo derecha
  ];

  @override
  Widget build(BuildContext context) {
    final Color textColor = labName == 'ALPHA' 
        ? const Color(0xFFC800FF) // Morado para ALPHA
        : const Color(0xFF00B0FF); // Azul para BETA

    return LayoutBuilder(builder: (context, constraints) {
      final labW = constraints.maxWidth;
      final labH = constraints.maxHeight;
      
      final charW = labW * 0.13; 
      final charH = charW * 1.2; 

      return Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none, 
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.9,
              child: Image.asset(labAsset, fit: BoxFit.contain), 
            ),
          ),
          
          // --- CAMBIOS: Posición y Estilo del Título ---
          Positioned(
            // Pegamos las etiquetas al tablero moviéndolas "hacia adentro"
            left: labName == 'ALPHA' ? 15 : null, // 15px desde la izquierda
            right: labName == 'BETA' ? 15 : null, // 15px desde la derecha
            
            // Posición vertical
            top: labH * 0.3, 
            
            child: RotatedBox(
              // Rotación (ALPHA lee arriba-abajo, BETA lee abajo-arriba)
              quarterTurns: labName == 'ALPHA' ? 3 : 1, 
              child: Text(
                labName,
                style: TextStyle(
                  color: textColor, // Color morado o azul
                  fontSize: 22, 
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 1.5,
                  // Estilo de "glow" (resplandor) como en StartPage
                  shadows: [
                    Shadow(blurRadius: 10.0, color: textColor.withOpacity(0.7), offset: Offset(0, 0)),
                    Shadow(blurRadius: 20.0, color: textColor.withOpacity(0.7), offset: Offset(0, 0)),
                  ],
                ),
              ),
            ),
          ),
          // --- FIN DE LOS CAMBIOS ---
          
          Consumer<GameController>(builder: (context, ctrl, _) {
            return Stack(
              children: [
                for (int i = 0; i < characters.length; i++)
                  Positioned(
                    left: hexPositions[i][0] * labW - (charW / 2),
                    top:  hexPositions[i][1] * labH - (charH / 2),
                    child: CharacterWidget(
                      character: characters[i],
                      width: charW,
                      height: charH,
                      selected: ctrl.selectedIds.contains(characters[i].id),
                      onTap: () => ctrl.toggleSelect(characters[i]),
                    ),
                  ),
              ],
            );
          }),
        ],
      );
    });
  }
}