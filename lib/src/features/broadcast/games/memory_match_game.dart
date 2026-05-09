import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'mini_game_result.dart';

class MemoryMatchGameScreen extends StatefulWidget {
  const MemoryMatchGameScreen({super.key});

  @override
  State<MemoryMatchGameScreen> createState() => _MemoryMatchGameScreenState();
}

class _MemoryMatchGameScreenState extends State<MemoryMatchGameScreen> {
  final List<String> _symbols = ["★", "◆", "●", "▲", "☀", "☂", "♣", "♛"];
  late final List<_MemoryCard> _cards;
  final List<int> _open = [];
  final Set<int> _botSeen = {};
  final Random _random = Random();
  int _moves = 0;
  int _playerPairs = 0;
  int _botPairs = 0;
  bool _locked = false;
  bool _finished = false;
  bool _botTurn = false;
  String _turnMessage = "Sıra sende";

  @override
  void initState() {
    super.initState();
    final deck = [..._symbols, ..._symbols]..shuffle(Random());
    _cards = [
      for (var i = 0; i < deck.length; i++) _MemoryCard(symbol: deck[i]),
    ];
  }

  void _tapCard(int index) {
    if (_locked || _finished || _botTurn) return;
    final card = _cards[index];
    if (card.matched || card.open) return;
    setState(() {
      card.open = true;
      _open.add(index);
    });
    if (_open.length == 2) {
      _moves++;
      final first = _cards[_open[0]];
      final second = _cards[_open[1]];
      if (first.symbol == second.symbol) {
        setState(() {
          first.matched = true;
          second.matched = true;
          _playerPairs++;
          _turnMessage = "Doğru eşleşme. Sıra yine sende";
          _open.clear();
          _finishIfNeeded();
        });
      } else {
        _locked = true;
        Timer(const Duration(milliseconds: 650), () {
          if (!mounted) return;
          setState(() {
            first.open = false;
            second.open = false;
            _open.clear();
            _locked = false;
            _botTurn = true;
            _turnMessage = "Yanlış eşleşme. Sıra botta";
          });
          _playBotTurn();
        });
      }
    }
  }

  Future<void> _playBotTurn() async {
    if (_finished || !mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 520));
    if (!mounted || _finished) return;

    final picks = _botPickCards();
    for (final index in picks) {
      if (!mounted || _finished) return;
      setState(() {
        _cards[index].open = true;
        _open.add(index);
        _botSeen.add(index);
        _turnMessage = "Bot kart açıyor...";
      });
      await Future<void>.delayed(const Duration(milliseconds: 520));
    }

    if (!mounted || _open.length < 2) return;
    _moves++;
    final first = _cards[_open[0]];
    final second = _cards[_open[1]];
    final matched = first.symbol == second.symbol;
    await Future<void>.delayed(const Duration(milliseconds: 520));
    if (!mounted) return;
    setState(() {
      if (matched) {
        first.matched = true;
        second.matched = true;
        _botPairs++;
        _turnMessage = "Bot eşleşme buldu. Sıra yine botta";
        _open.clear();
        _finishIfNeeded();
      } else {
        first.open = false;
        second.open = false;
        _open.clear();
        _botTurn = false;
        _turnMessage = "Bot bulamadı. Sıra sende";
      }
      _locked = false;
    });
    if (matched && !_finished) _playBotTurn();
  }

  List<int> _botPickCards() {
    final available = [
      for (var i = 0; i < _cards.length; i++)
        if (!_cards[i].matched && !_cards[i].open) i,
    ];
    final known = <String, List<int>>{};
    for (final index in _botSeen) {
      if (available.contains(index)) {
        known.putIfAbsent(_cards[index].symbol, () => []).add(index);
      }
    }
    final knownPairs = known.values
        .where((items) => items.length >= 2)
        .toList();
    if (knownPairs.isNotEmpty && _random.nextDouble() < 0.72) {
      knownPairs.shuffle(_random);
      return knownPairs.first.take(2).toList();
    }
    available.shuffle(_random);
    return available.take(2).toList();
  }

  void _finishIfNeeded() {
    _finished = _cards.every((card) => card.matched);
    if (_finished) {
      _turnMessage = _playerPairs > _botPairs
          ? "Kazandın. Chat bu seriyi sevdi"
          : _playerPairs == _botPairs
          ? "Berabere bitti"
          : "Bot kazandı. Chat rövanş istiyor";
    }
  }

  MiniGameResult _result() {
    final efficiency = max(0, 24 - _moves);
    final won = _playerPairs > _botPairs;
    final draw = _playerPairs == _botPairs;
    final score = _playerPairs * 120 + efficiency * 12 - _botPairs * 35;
    return MiniGameResult(
      title: "Blok Eşleştirme",
      score: score,
      money: won
          ? 90 + score ~/ 3
          : draw
          ? 20
          : -55,
      followers: won
          ? max(2, score ~/ 55)
          : draw
          ? 1
          : -3,
      hype: won
          ? min(0.22, score / 1200)
          : draw
          ? 0.02
          : -0.08,
      energy: -0.06,
      heat: 1.5 + score / 360,
      load: 1.8 + score / 330,
      message: won
          ? "Botu $_playerPairs-$_botPairs yendin. Chat oyunu taşıdığını düşünüyor."
          : draw
          ? "Botla berabere kaldın. Chat rövanş bekliyor."
          : "Bot $_botPairs-$_playerPairs kazandı. Chat performansa takıldı.",
    );
  }

  Widget _memoryResultOverlay() {
    final won = _playerPairs > _botPairs;
    final draw = _playerPairs == _botPairs;
    final title = draw
        ? "BERABERE"
        : won
        ? "KAZANDIN"
        : "YENİLDİN";
    final color = draw
        ? Colors.amberAccent
        : won
        ? Colors.greenAccent
        : Colors.redAccent;
    return Center(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.76),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Sen $_playerPairs • Bot $_botPairs",
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, _result()),
              child: const Text("SONUCU AL"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matched = _cards.where((card) => card.matched).length ~/ 2;
    return MiniGameShell(
      title: "Blok Eşleştirme",
      subtitle:
          "Yanlış eşleşmede sıra bota geçer. Botun açtığı kartları takip et.",
      onClose: () => Navigator.pop(context),
      child: Column(
        children: [
          Row(
            children: [
              _Chip("HAMLE", _moves.toString()),
              const SizedBox(width: 8),
              _Chip("SEN", "$_playerPairs"),
              const SizedBox(width: 8),
              _Chip("BOT", "$_botPairs"),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "$_turnMessage • Toplam eşleşme $matched / 8",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _botTurn ? Colors.orangeAccent : Colors.greenAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, _result()),
                child: Text(_finished ? "BİTİR" : "SKORU AL"),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final gap = constraints.maxHeight < 360 ? 6.0 : 10.0;
                      final columns =
                          constraints.maxWidth > constraints.maxHeight * 1.35
                          ? 8
                          : 4;
                      final rows = (_cards.length / columns).ceil();
                      final cardSize = min(
                        (constraints.maxWidth - gap * (columns - 1)) / columns,
                        (constraints.maxHeight - gap * (rows - 1)) / rows,
                      );
                      final boardWidth =
                          cardSize * columns + gap * (columns - 1);
                      final boardHeight = cardSize * rows + gap * (rows - 1);
                      final compact = cardSize < 92;
                      return Center(
                        child: SizedBox(
                          width: boardWidth,
                          height: boardHeight,
                          child: GridView.builder(
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _cards.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  mainAxisSpacing: gap,
                                  crossAxisSpacing: gap,
                                ),
                            itemBuilder: (context, index) {
                              final card = _cards[index];
                              return GestureDetector(
                                onTap: () => _tapCard(index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: card.open || card.matched
                                        ? Colors.amberAccent
                                        : const Color(0xFF0B1220),
                                    borderRadius: BorderRadius.circular(
                                      compact ? 10 : 16,
                                    ),
                                    border: Border.all(
                                      color: card.matched
                                          ? Colors.greenAccent
                                          : Colors.white.withValues(
                                              alpha: 0.18,
                                            ),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            (card.matched
                                                    ? Colors.greenAccent
                                                    : Colors.black)
                                                .withValues(alpha: 0.25),
                                        blurRadius: compact ? 8 : 14,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    card.open || card.matched
                                        ? card.symbol
                                        : "?",
                                    style: TextStyle(
                                      color: card.open || card.matched
                                          ? Colors.black
                                          : Colors.white54,
                                      fontSize: compact
                                          ? cardSize * 0.34
                                          : cardSize * 0.42,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (_finished) _memoryResultOverlay(),
              ],
            ),
          ),
          if (_finished)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                "TÜM KARTLAR AÇILDI",
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MemoryCard {
  final String symbol;
  bool open = false;
  bool matched = false;

  _MemoryCard({required this.symbol});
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
