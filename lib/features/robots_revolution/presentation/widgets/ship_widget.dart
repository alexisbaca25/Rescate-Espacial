// Propósito del Archivo:
// Este widget dibuja la NAVE ESPACIAL y sus animaciones.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart'; 

class ShipWidget extends StatelessWidget {
  final Size screenSize;
  
  // Constructor con 'const' (esta era la corrección)
  const ShipWidget({super.key, required this.screenSize});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameController>(builder: (context, ctrl, _) {
      final shipSize = screenSize.width * 0.22;
      final left = ctrl.shipPosition.dx * screenSize.width - (shipSize / 2);
      final top = ctrl.shipPosition.dy * screenSize.height - (shipSize / 2);

      final showBeam = ctrl.isBusy && ctrl.shipLocation != ShipLocation.traveling;

      return AnimatedPositioned(
        duration: const Duration(milliseconds: 16),
        left: left, top: top,
        child: SizedBox(
          width: shipSize, height: shipSize * 3,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              if (showBeam)
                Positioned(
                  top: shipSize * 0.5,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(ctrl.shipLocation),
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 500),
                    builder: (context, val, child) => Container(
                      width: shipSize * 0.5,
                      height: shipSize * 1.8 * val,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [Colors.cyanAccent.withOpacity(0.5), Colors.cyanAccent.withOpacity(0.0)],
                        ),
                      ),
                    ),
                  ),
                ),
              SizedBox(
                width: shipSize, height: shipSize,
                child: Stack(
                  children: [
                    Image.asset('assets/images/ship_glow.png', opacity: const AlwaysStoppedAnimation(0.8)),
                    Image.asset('assets/images/ship_realistic_1.png', fit: BoxFit.contain),
                    if (ctrl.capsule.isNotEmpty)
                      Positioned(
                        right: 5, top: 5,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle),
                          child: Text('${ctrl.capsule.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      )
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}