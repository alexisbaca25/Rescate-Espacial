// Propósito del Archivo:
// Este archivo define la PANTALLA PRINCIPAL donde ocurre el juego.
// ... (resto de comentarios)



import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:robots_revolution/features/robots_revolution/presentation/controllers/game_controller.dart';
import 'package:robots_revolution/features/robots_revolution/presentation/widgets/lab_view.dart';
import 'package:robots_revolution/features/robots_revolution/presentation/widgets/ship_widget.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    if (size.shortestSide == 0) return const ColoredBox(color: Colors.black);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/space_bg_realistic.png', fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: const Color(0xFF0A0A2A))),

          Positioned.fill(
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly, 
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: size.width * 0.45, 
                          child: Consumer<GameController>(builder: (context, ctrl, _) =>
                              LabView(labName: 'ALPHA', characters: ctrl.labA, labAsset: 'assets/images/labA_realistic.png')),
                        ),
                        SizedBox(
                          width: size.width * 0.45,
                          child: Consumer<GameController>(builder: (context, ctrl, _) =>
                              LabView(labName: 'BETA' , characters: ctrl.labB, labAsset: 'assets/images/labB_realistic.png')),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 4), 
                ],
              ),
            ),
          ),

           ShipWidget(screenSize: size),

          Positioned(
            bottom: 10, left: 0, right: 0, 
            child: Consumer<GameController>(builder: (context, ctrl, _) {
              String label = "ESPERANDO...";
              IconData? icon = Icons.hourglass_empty; 
              Color btnColor = Colors.cyanAccent;
              double labelFontSize = 16.0; 

              if (!ctrl.isBusy) {
                switch (ctrl.shipLocation) {
                  case ShipLocation.atStart:
                    label = "INICIAR MISIÓN"; 
                    icon = Icons.power_settings_new; 
                    btnColor = Colors.greenAccent;
                    labelFontSize = 16.0; 
                    break;
                  case ShipLocation.atA:
                    label = "ENVIAR A BETA ➔"; 
                    icon = null; 
                    labelFontSize = 13.0; 
                    break;
                  case ShipLocation.atB:
                    label = "⬅ REGRESAR A ALPHA"; 
                    icon = null; 
                    btnColor = Colors.orangeAccent;
                    labelFontSize = 13.0; 
                    break;
                  case ShipLocation.traveling:
                    label = "VIAJANDO..."; 
                    icon = Icons.hourglass_empty; 
                    btnColor = Colors.grey;
                    labelFontSize = 16.0;
                    break;
                }
              } else {
                btnColor = Colors.grey.shade700; 
                label = "EN PROCESO...";
                icon = Icons.hourglass_empty; 
                labelFontSize = 16.0;
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ctrl.message.isNotEmpty)
                    Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(ctrl.message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.orangeAccent, fontSize: 18, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 8, color: Colors.black)]))),
                  
                  Transform.scale(
                    scale: 0.75, 
                    child: FloatingActionButton.extended(
                      onPressed: (ctrl.isBusy || ctrl.gameState != GameState.playing) ? null : ctrl.executeSequence,
                      backgroundColor: btnColor,
                      label: Text(
                        label, 
                        style: TextStyle(
                          color: ctrl.isBusy ? Colors.white54 : Colors.black87, 
                          fontWeight: FontWeight.bold, 
                          fontSize: labelFontSize 
                        )
                      ),
                      icon: icon != null 
                          ? Icon(icon, color: ctrl.isBusy ? Colors.white54 : Colors.black87) 
                          : null,
                    ),
                  ),
                ],
              );
            }),
          ),

          Consumer<GameController>(builder: (context, ctrl, _) {
            if (ctrl.gameState == GameState.playing) return const SizedBox.shrink();
            return Container(color: Colors.black87, alignment: Alignment.center, child: Column(mainAxisSize: MainAxisSize.min, children: [Text(ctrl.gameState == GameState.win ? '¡VICTORIA!' : '¡DERROTA!', style: TextStyle(color: ctrl.gameState == GameState.win ? Colors.greenAccent : Colors.redAccent, fontSize: 36, fontWeight: FontWeight.bold)), const SizedBox(height: 30), ElevatedButton(onPressed: ctrl.restart, child: const Text("REINICIAR"))]));
          }),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext ctx) { 
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8), 
      color: Colors.black54, 
      child: Row(children: [
        const Icon(Icons.rocket, color:Colors.cyanAccent), 
        const SizedBox(width:3), 
        const Text('Rescate Espacial', style:TextStyle(color:Colors.white, fontSize: 12, fontWeight:FontWeight.bold)), 
        const Spacer(), 
        Consumer<GameController>(builder:(_, c, __)=>Text('MOVS: ${c.moves}', style:const TextStyle(color:Colors.white70))), 
        IconButton(icon:const Icon(Icons.refresh, color:Colors.white), onPressed:Provider.of<GameController>(ctx, listen:false).restart)
      ])
    ); 
  }
}