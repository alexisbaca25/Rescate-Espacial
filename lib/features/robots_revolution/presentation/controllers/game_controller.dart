// Propósito del Archivo:
// Este es el "Cerebro" o "Motor" del juego.
// ... (resto de comentarios)
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:robots_revolution/features/robots_revolution/domain/entities/character.dart';

enum GameState { playing, win, lose }
enum ShipLocation { atA, atB, traveling, atStart } 

class GameController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  List<Character> labA = [];
  List<Character> labB = [];
  List<Character> capsule = [];
  List<String> selectedIds = [];

  GameState gameState = GameState.playing;
  ShipLocation shipLocation = ShipLocation.atStart; 
  int moves = 0;
  String message = '';
  
  // --- Posiciones de la nave (un poco más arriba) ---
  final Offset _posStart = const Offset(0.5, 0.16); 
  final Offset _posLabA = const Offset(0.26, 0.27); 
  final Offset _posLabB = const Offset(0.74, 0.27); 

  Offset shipPosition = const Offset(0.5, 0.18); 
  bool isBusy = false;

  GameController() { _initGame(); }

  void restart() { _initGame(); notifyListeners(); }

  void _initGame() {
    labA.clear(); labB.clear(); capsule.clear(); selectedIds.clear();
    gameState = GameState.playing;
    shipLocation = ShipLocation.atStart;
    moves = 0;
    message = '';
    shipPosition = _posStart; 
    isBusy = false;

    for (int i = 0; i < 6; i++) {
      if (i < 3) {
        labA.add(Character(id: 'robot_${i+1}', type: CharacterType.robot, originalIndex: i));
      } else {
        labA.add(Character(id: 'scientist_${i-2}', type: CharacterType.scientist, originalIndex: i));
      }
    }
  }

  Future<void> executeSequence() async {
    if (gameState != GameState.playing || isBusy) return;

    isBusy = true;
    notifyListeners();

    try {
      if (shipLocation == ShipLocation.atStart) {
          shipLocation = ShipLocation.traveling;
          await _travelTo(_posLabA);
          shipLocation = ShipLocation.atA;
          return;
      }

      if (shipLocation == ShipLocation.atA) {
        if (selectedIds.length != 2) {
          _showMessage("Debes enviar exactamente a 2 desde Alpha");
          return;
        }
        bool boarded = await _boardSequence(labA);
        if (!boarded) return;

        shipLocation = ShipLocation.traveling;
        await _travelTo(_posLabB);
        shipLocation = ShipLocation.atB;

        await _releaseSequence(labB);
        moves++;
        _checkGameState();

      } else if (shipLocation == ShipLocation.atB) {
        if (selectedIds.isEmpty) {
          _showMessage("Selecciona al menos 1 para regresar");
          return;
        }
        bool boarded = await _boardSequence(labB);
        if (!boarded) return;

        shipLocation = ShipLocation.traveling;
        await _travelTo(_posLabA);
        shipLocation = ShipLocation.atA;

        await _releaseSequence(labA);
        _checkGameState();
      }
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  void toggleSelect(Character c) {
    if (gameState != GameState.playing || isBusy) return;
    bool charIsInA = labA.any((char) => char.id == c.id);
    bool charIsInB = labB.any((char) => char.id == c.id);

    if (shipLocation == ShipLocation.atStart) {
        _showMessage("Mueve la nave a una base primero");
        return;
    }
    if (shipLocation == ShipLocation.atA && !charIsInA) { _showMessage("La nave está en Base Alpha"); return; }
    if (shipLocation == ShipLocation.atB && !charIsInB) { _showMessage("La nave está en Base Beta"); return; }

    if (selectedIds.contains(c.id)) { selectedIds.remove(c.id); }
    else { if (selectedIds.length < 2) selectedIds.add(c.id); else _showMessage("Máximo 2 pasajeros"); }
    notifyListeners();
  }

  Future<bool> _boardSequence(List<Character> sourceLab) async {
    if (!sourceLab.any((c) => selectedIds.contains(c.id))) { _showMessage("Error de selección"); return false; }
    List<String> idsToBoard = List.from(selectedIds);
    selectedIds.clear(); notifyListeners();
    for (String id in idsToBoard) {
      int index = sourceLab.indexWhere((c) => c.id == id);
      if (index == -1) continue;
      await Future.delayed(const Duration(milliseconds: 400));
      capsule.add(sourceLab.removeAt(index));
      notifyListeners();
    }
    await Future.delayed(const Duration(milliseconds: 300));
    return true;
  }

  Future<void> _travelTo(Offset target) async {
    final start = shipPosition;
    const int steps = 50;
    for (int i = 1; i <= steps; i++) {
      await Future.delayed(const Duration(milliseconds: 16));
      double t = i / steps;
      double curve = t * t * (3 - 2 * t);
      shipPosition = Offset(start.dx + (target.dx - start.dx) * curve, start.dy + (target.dy - start.dy) * curve);
      notifyListeners();
    }
    shipPosition = target;
  }

  Future<void> _releaseSequence(List<Character> targetLab) async {
    await Future.delayed(const Duration(milliseconds: 300));
    while (capsule.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 400));
      targetLab.add(capsule.removeAt(0));
      notifyListeners();
    }
  }

  void _checkGameState() {
    if (!_checkSafe(labA) || !_checkSafe(labB)) { gameState = GameState.lose; _playSound('sounds/quack.wav'); }
    else if (labB.length == 6 && capsule.isEmpty && shipLocation == ShipLocation.atB) { gameState = GameState.win; _playSound('sounds/victory.wav'); }
  }

  bool _checkSafe(List<Character> side) {
    final robots = side.where((c) => c.type == CharacterType.robot).length;
    final scientists = side.where((c) => c.type == CharacterType.scientist).length;
    return scientists == 0 || robots <= scientists;
  }

  void _showMessage(String msg) {
    message = msg; notifyListeners();
    Future.delayed(const Duration(seconds: 2), () { if (message == msg) { message = ''; notifyListeners(); } });
  }

  Future<void> _playSound(String path) async { try { await _player.stop(); await _player.play(AssetSource(path)); } catch (_) {} }
}