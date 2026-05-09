import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'mini_game_result.dart';

enum _Direction { up, down, left, right }

class SnakeGameScreen extends StatefulWidget {
  const SnakeGameScreen({super.key});

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen> {
  static const int gridSize = 16;
  final Random _random = Random();
  final List<Point<int>> _snake = [];
  _Direction _direction = _Direction.right;
  _Direction _nextDirection = _Direction.right;
  Point<int> _food = const Point(11, 8);
  Timer? _timer;
  int _score = 0;
  int _botScore = 0;
  int _botLength = 2;
  int _botFoodCountdown = 6;
  int _ticks = 0;
  bool _running = true;
  bool _botAlive = true;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!_running) return;
    setState(() {
      _ticks++;
      _direction = _nextDirection;
      final head = _snake.first;
      final next = switch (_direction) {
        _Direction.up => Point(head.x, head.y - 1),
        _Direction.down => Point(head.x, head.y + 1),
        _Direction.left => Point(head.x - 1, head.y),
        _Direction.right => Point(head.x + 1, head.y),
      };

      if (next.x < 0 ||
          next.x >= gridSize ||
          next.y < 0 ||
          next.y >= gridSize ||
          _snake.contains(next)) {
        _finish(false);
        return;
      }

      _snake.insert(0, next);
      if (next == _food) {
        _score += 10;
        _placeFood();
      } else {
        _snake.removeLast();
      }
      _advanceBot();
    });
  }

  void _advanceBot() {
    if (!_botAlive) return;
    _botFoodCountdown--;
    if (_botFoodCountdown <= 0) {
      _botScore += 10;
      _botLength++;
      final nextFoodDelay =
          4 + _random.nextInt(5) + min<int>(5, _botLength ~/ 4);
      _botFoodCountdown = nextFoodDelay;
    }
    final botRiskStarts = _ticks > 34;
    final crowdingRisk = max(0, _botLength - 7) * 0.004;
    final deathChance = min(0.055, 0.003 + crowdingRisk + _ticks * 0.00008);
    if (botRiskStarts && _random.nextDouble() < deathChance) {
      _botAlive = false;
    }
  }

  void _placeFood() {
    do {
      _food = Point(_random.nextInt(gridSize), _random.nextInt(gridSize));
    } while (_snake.contains(_food));
  }

  void _setDirection(_Direction direction) {
    final reverse =
        (_direction == _Direction.up && direction == _Direction.down) ||
        (_direction == _Direction.down && direction == _Direction.up) ||
        (_direction == _Direction.left && direction == _Direction.right) ||
        (_direction == _Direction.right && direction == _Direction.left);
    if (!reverse) _nextDirection = direction;
  }

  void _finish(bool playerWon) {
    _running = false;
    _timer?.cancel();
  }

  void _resetGame() {
    _timer?.cancel();
    _snake
      ..clear()
      ..addAll([const Point(7, 8), const Point(6, 8)]);
    _direction = _Direction.right;
    _nextDirection = _Direction.right;
    _score = 0;
    _botScore = 0;
    _botLength = 2;
    _botFoodCountdown = 5 + _random.nextInt(4);
    _ticks = 0;
    _running = true;
    _botAlive = true;
    _placeFood();
    _timer = Timer.periodic(const Duration(milliseconds: 220), (_) => _tick());
    if (mounted) setState(() {});
  }

  MiniGameResult _result() {
    final won = _score >= _botScore;
    final scoreDiff = _score - _botScore;
    final followers = won ? max(2, _score ~/ 18) : -max(1, _botScore ~/ 70);
    return MiniGameResult(
      title: "Snake",
      score: _score,
      money: won ? 60 + _score * 2 : -max(25, _botScore ~/ 5),
      followers: followers,
      hype: won ? min(0.20, _score / 650) : -0.10,
      energy: -0.08,
      heat: 2.0 + _score / 90,
      load: 2.5 + _score / 80,
      message: won
          ? "Snake düellosunu kazandın. Rakip $_botScore puanda kaldı."
          : "Snake düellosunu kaybettin. Rakip senden ${scoreDiff.abs()} puan önde kaldı.",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanUpdate: (details) {
              final delta = details.delta;
              if (delta.dx.abs() > delta.dy.abs()) {
                _setDirection(
                  delta.dx > 0 ? _Direction.right : _Direction.left,
                );
              } else {
                _setDirection(delta.dy > 0 ? _Direction.down : _Direction.up);
              }
            },
            child: Stack(
              children: [
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final boardSize = min(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      final cellGap = boardSize < 420 ? 1.0 : 1.8;
                      return Center(
                        child: SizedBox.square(
                          dimension: boardSize,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B1220),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: Colors.greenAccent.withValues(
                                  alpha: 0.45,
                                ),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.greenAccent.withValues(
                                    alpha: 0.16,
                                  ),
                                  blurRadius: 24,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: GridView.builder(
                                padding: const EdgeInsets.all(6),
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: gridSize * gridSize,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: gridSize,
                                    ),
                                itemBuilder: (context, index) {
                                  final point = Point(
                                    index % gridSize,
                                    index ~/ gridSize,
                                  );
                                  final isHead = point == _snake.first;
                                  final isSnake = _snake.contains(point);
                                  final isFood = point == _food;
                                  return Padding(
                                    padding: EdgeInsets.all(cellGap),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: isFood
                                            ? Colors.redAccent
                                            : isHead
                                            ? Colors.lightGreenAccent
                                            : isSnake
                                            ? Colors.greenAccent
                                            : Colors.white.withValues(
                                                alpha: 0.04,
                                              ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: _OverlayChip(label: "SKOR", value: _score.toString()),
                ),
                Positioned(
                  top: 54,
                  right: 10,
                  child: _OverlayChip(
                    label: _botAlive ? "RAKİP" : "RAKİP ELENDİ",
                    value: _botScore.toString(),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: _OverlayChip(
                    label: "UZUNLUK",
                    value: _snake.length.toString(),
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 10,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, _result()),
                    child: Text(_running ? "SKORU AL" : "BİTİR"),
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 80,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          _DirButton(
                            Icons.keyboard_arrow_up_rounded,
                            () => _setDirection(_Direction.up),
                          ),
                          const SizedBox(width: 8),
                          _DirButton(
                            Icons.keyboard_arrow_right_rounded,
                            () => _setDirection(_Direction.right),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _DirButton(
                            Icons.keyboard_arrow_left_rounded,
                            () => _setDirection(_Direction.left),
                          ),
                          const SizedBox(width: 8),
                          _DirButton(
                            Icons.keyboard_arrow_down_rounded,
                            () => _setDirection(_Direction.down),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!_running)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _score >= _botScore ? "KAZANDIN" : "YENİLDİN",
                            style: TextStyle(
                              color: _score >= _botScore
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Sen $_score • Rakip $_botScore",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton.icon(
                                onPressed: _resetGame,
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text("TEKRAR DENE"),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () =>
                                    Navigator.pop(context, _result()),
                                child: const Text("SKORU AL"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DirButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _DirButton(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: IconButton.filled(
        onPressed: onTap,
        icon: Icon(icon, size: 40),
        style: IconButton.styleFrom(
          backgroundColor: Colors.black.withValues(alpha: 0.58),
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
        ),
      ),
    );
  }
}

class _OverlayChip extends StatelessWidget {
  final String label;
  final String value;

  const _OverlayChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        "$label $value",
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
