import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'mini_game_result.dart';

class RunnerGameScreen extends StatefulWidget {
  const RunnerGameScreen({super.key});

  @override
  State<RunnerGameScreen> createState() => _RunnerGameScreenState();
}

class _RunnerGameScreenState extends State<RunnerGameScreen> {
  final Random _random = Random();
  final List<_RunnerObject> _objects = [];
  Timer? _timer;
  int _lane = 1;
  int _score = 0;
  int _botScore = 0;
  int _botCoins = 0;
  int _botLives = 3;
  int _ticks = 0;
  int _coins = 0;
  int _lives = 3;
  double _speed = 0.012;
  bool _running = true;
  bool _botAlive = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 32), (_) => _tick());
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
      _score++;
      _advanceBot();
      _speed = min(0.026, _speed + 0.000015);
      if (_random.nextDouble() < 0.035) {
        _objects.add(
          _RunnerObject(
            lane: _random.nextInt(3),
            x: 1.05,
            coin: _random.nextDouble() < 0.42,
          ),
        );
      }

      for (final object in _objects) {
        object.x -= _speed;
      }

      final hits = _objects
          .where(
            (object) =>
                object.lane == _lane && object.x < 0.18 && object.x > 0.05,
          )
          .toList();
      for (final object in hits) {
        if (object.coin) {
          _coins++;
          _score += 25;
        } else {
          _lives--;
        }
        object.collected = true;
      }
      _objects.removeWhere((object) => object.x < -0.08 || object.collected);
      if (_lives <= 0) {
        _finish(false);
      }
    });
  }

  void _advanceBot() {
    if (!_botAlive) return;
    _botScore++;
    final coinChance = min(0.022, 0.010 + _ticks * 0.000012);
    if (_random.nextDouble() < coinChance) {
      _botCoins++;
      _botScore += 25;
    }
    final botRiskStarts = _ticks > 120;
    final hitChance = min(0.030, 0.004 + _ticks * 0.000015);
    if (botRiskStarts && _random.nextDouble() < hitChance) {
      _botLives--;
    }
    if (_botLives <= 0) {
      _botAlive = false;
    }
  }

  void _finish(bool playerWon) {
    _running = false;
    _timer?.cancel();
  }

  void _move(int delta) {
    if (!_running) return;
    setState(() => _lane = (_lane + delta).clamp(0, 2));
  }

  MiniGameResult _result() {
    final total = _score + (_coins * 40);
    final won = total >= _botScore;
    return MiniGameResult(
      title: "Runner",
      score: total,
      money: won ? 70 + total ~/ 5 : -max(30, _botScore ~/ 8),
      followers: won ? max(2, total ~/ 55) : -max(2, _botScore ~/ 120),
      hype: won ? min(0.22, total / 1500) : -0.10,
      energy: -0.12,
      heat: 3.0 + total / 260,
      load: 3.5 + total / 230,
      message: won
          ? "Runner yarışını kazandın. Rakip $_botScore puanda elendi."
          : "Runner yarışını kaybettin. Rakip $_botScore puana ulaştı.",
    );
  }

  @override
  Widget build(BuildContext context) {
    return MiniGameShell(
      title: "Runner",
      subtitle: "Üç şeritte engellerden kaç, coinleri topla.",
      onClose: () => Navigator.pop(context),
      child: Column(
        children: [
          Row(
            children: [
              _Chip("SKOR", _score.toString()),
              const SizedBox(width: 8),
              _Chip(
                _botAlive ? "RAKİP" : "RAKİP ELENDİ",
                "$_botScore / $_botCoins coin / $_botLives can",
              ),
              const SizedBox(width: 8),
              _Chip("COIN", _coins.toString()),
              const SizedBox(width: 8),
              _Chip("CAN", _lives.toString()),
              const Spacer(),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, _result()),
                child: Text(_running ? "SKORU AL" : "BİTİR"),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity < 0) _move(-1);
                if (velocity > 0) _move(1);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0B1220),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.purpleAccent.withValues(alpha: 0.35),
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final laneHeight = constraints.maxHeight / 3;
                    return Stack(
                      children: [
                        for (var i = 1; i < 3; i++)
                          Positioned(
                            top: laneHeight * i,
                            left: 0,
                            right: 0,
                            child: Container(height: 1, color: Colors.white12),
                          ),
                        ..._objects.map((object) {
                          return Positioned(
                            left: constraints.maxWidth * object.x,
                            top: object.lane * laneHeight + laneHeight * 0.28,
                            child: Icon(
                              object.coin
                                  ? Icons.monetization_on_rounded
                                  : Icons.warning_rounded,
                              color: object.coin
                                  ? Colors.amberAccent
                                  : Colors.redAccent,
                              size: laneHeight * 0.44,
                            ),
                          );
                        }),
                        Positioned(
                          left: constraints.maxWidth * 0.08,
                          top: _lane * laneHeight + laneHeight * 0.18,
                          child: Container(
                            width: laneHeight * 0.64,
                            height: laneHeight * 0.64,
                            decoration: BoxDecoration(
                              color: Colors.cyanAccent,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.cyanAccent.withValues(
                                    alpha: 0.45,
                                  ),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.directions_run_rounded,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        if (!_running)
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _score + (_coins * 40) >= _botScore
                                        ? "KAZANDIN"
                                        : "YENİLDİN",
                                    style: TextStyle(
                                      color: _score + (_coins * 40) >= _botScore
                                          ? Colors.greenAccent
                                          : Colors.redAccent,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Sen ${_score + (_coins * 40)} • Rakip $_botScore",
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => _move(-1),
                icon: const Icon(Icons.keyboard_arrow_up_rounded),
                label: const Text("YUKARI"),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => _move(1),
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                label: const Text("AŞAĞI"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RunnerObject {
  final int lane;
  final bool coin;
  double x;
  bool collected = false;

  _RunnerObject({required this.lane, required this.x, required this.coin});
}

class _Chip extends StatelessWidget {
  final String label;
  final String value;

  const _Chip(this.label, this.value);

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
