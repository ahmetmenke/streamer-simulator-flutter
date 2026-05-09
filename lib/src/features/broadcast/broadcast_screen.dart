import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/game_balance.dart';
import 'games/memory_match_game.dart';
import 'games/mini_game_result.dart';
import 'games/runner_game.dart';
import 'games/snake_game.dart';

class YayinEkrani extends StatefulWidget {
  final String playerName;
  final int dunyaSiralamasi;
  final List<Map<String, dynamic>> activeSponsors;
  final int totalFollowers;
  final List<Map<String, dynamic>> sponsorTasks;
  final Map<String, int> hardwareLevels;

  const YayinEkrani({
    super.key,
    required this.playerName,
    required this.dunyaSiralamasi,
    required this.activeSponsors,
    required this.totalFollowers,
    required this.sponsorTasks,
    required this.hardwareLevels,
  });

  @override
  State<YayinEkrani> createState() => _YayinEkraniState();
}

class ChatMessage {
  final String user;
  final String message;
  final Color color;
  final String? badge;

  ChatMessage(this.user, this.message, this.color, {this.badge});
}

class BroadcastChoice {
  final String label;
  final String resultText;
  final int followers;
  final int money;
  final double hype;
  final List<String> chatReactions;

  const BroadcastChoice({
    required this.label,
    required this.resultText,
    required this.followers,
    required this.money,
    required this.hype,
    required this.chatReactions,
  });
}

class BroadcastEvent {
  final String title;
  final String description;
  final List<BroadcastChoice> choices;

  const BroadcastEvent({
    required this.title,
    required this.description,
    required this.choices,
  });
}

class _YayinEkraniState extends State<YayinEkrani> {
  // Stats
  late int _viewers;
  late int _peakViewers;
  int _money = 0;
  int _newFollowers = 0;
  int _durationSeconds = 0;
  double _hype = 0.85;
  double _energy = 0.78;
  late double _temp;
  late double _pcLoad;
  String? _endReason;
  bool _isClosing = false;
  final Random _random = Random();
  double _moneyBuffer = 0;
  double _followerBuffer = 0;
  MiniGameResult? _lastMiniGameResult;
  BroadcastEvent? _activeBroadcastEvent;

  // Bottom Bar Stats
  String _lastDonationUser = "emirhan35";
  int _lastDonationAmount = 50;
  String _lastFollower = "melisssa";

  Timer? _streamTimer;
  Timer? _chatTimer;

  final ScrollController _chatScrollController = ScrollController();
  final List<ChatMessage> _chatMessages = [
    ChatMessage("legolas_34", "OYYYYYYYYYY 🔥🔥🔥", Colors.orangeAccent),
    ChatMessage("berkcan_", "VUR VUR VUR!", Colors.purpleAccent),
    ChatMessage(
      "emirhan35",
      "₺50 bağış gönderdi!",
      Colors.greenAccent,
      badge: "💰",
    ),
    ChatMessage("zeynepx", "Bu maç çok iyi gidiyor 💪", Colors.blueAccent),
  ];

  final List<String> _users = [
    "GamerPro",
    "NoobSlayer",
    "Xx_Sniper_xX",
    "Ali_123",
    "Veli_456",
    "SponsorBot",
    "Troll_King",
    "CilekKiz",
    "DarkKnight",
    "ProPlayer",
  ];

  late List<Map<String, dynamic>> _localSponsorTasks;

  @override
  void initState() {
    super.initState();
    _viewers =
        GameBalance.baseViewers(widget.totalFollowers, widget.hardwareLevels) +
        _random.nextInt(3);
    _peakViewers = _viewers;
    _temp = GameBalance.initialTemperature(widget.hardwareLevels);
    _pcLoad = GameBalance.initialPcLoad(widget.hardwareLevels);
    _localSponsorTasks = widget.sponsorTasks
        .map((task) => Map<String, dynamic>.from(task))
        .toList();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _startTimers();
  }

  @override
  void dispose() {
    _streamTimer?.cancel();
    _chatTimer?.cancel();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _startTimers() {
    _streamTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _durationSeconds++;
          _temp += GameBalance.heatIncrease(widget.hardwareLevels, _viewers);
          _pcLoad += GameBalance.loadIncrease(widget.hardwareLevels, _viewers);
          _energy -= 0.0005;
          if (_energy < 0) _energy = 0;

          double growthFactor = (widget.totalFollowers / 1000) + 1.2;
          int fluctuation =
              (_random.nextDouble() * growthFactor * (_hype + 0.5) * 6).toInt();

          if (_random.nextDouble() > 0.6) {
            if (_random.nextBool() && _hype > 0.3) {
              _viewers += fluctuation;
              if (_random.nextDouble() > 0.7) {
                _newFollowers += max(1, fluctuation ~/ 2);
              }
            } else if (_viewers > (widget.totalFollowers ~/ 100 + 1)) {
              _viewers -= (fluctuation * 0.4).toInt();
            }
          }
          _peakViewers = max(_peakViewers, _viewers);
          _hype -= 0.001;
          if (_hype < 0) _hype = 0;
          _moneyBuffer += GameBalance.moneyGrowthPerSecond(
            viewers: _viewers,
            hype: _hype,
          );
          final wholeMoney = _moneyBuffer.floor();
          if (wholeMoney > 0) {
            _money += wholeMoney;
            _moneyBuffer -= wholeMoney;
          }

          _followerBuffer += GameBalance.followerGrowthPerSecond(
            viewers: _viewers,
            hype: _hype,
          );
          final wholeFollowers = _followerBuffer.floor();
          if (wholeFollowers > 0) {
            _newFollowers += wholeFollowers;
            _followerBuffer -= wholeFollowers;
            _lastFollower = _users[_random.nextInt(_users.length)];
          }
          if (_durationSeconds > 0 &&
              _durationSeconds % 15 == 0 &&
              _activeBroadcastEvent == null) {
            _activeBroadcastEvent = _randomBroadcastEvent();
          }
        });
        _checkHardwareShutdown();
      }
    });

    _chatTimer = Timer.periodic(const Duration(milliseconds: 2000), (timer) {
      if (mounted && _random.nextDouble() > 0.4) {
        _addRandomChat(_random.nextDouble() > 0.9);
      }
    });
  }

  void _checkHardwareShutdown() {
    if (_endReason != null || _isClosing) return;
    final reason = GameBalance.hardwareShutdownReason(
      temperature: _temp,
      pcLoad: _pcLoad,
    );
    if (reason != null) _showShutdownAlertAndFinish(reason);
  }

  void _finishStream({String? reason}) {
    _endReason = reason;
    _streamTimer?.cancel();
    _chatTimer?.cancel();
    _popStreamResult(reason: reason);
  }

  Future<void> _showShutdownAlertAndFinish(String reason) async {
    _isClosing = true;
    _endReason = reason;
    _streamTimer?.cancel();
    _chatTimer?.cancel();
    if (!mounted) return;

    final isHeat = reason.contains("ısındı");
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Yayın kapandı",
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, _, _) {
        final media = MediaQuery.of(context).size;
        final compact = media.height < 520 || media.width < 900;
        return SafeArea(
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: min(media.width * 0.86, 430),
                  maxHeight: media.height * 0.86,
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Container(
                    padding: EdgeInsets.all(compact ? 16 : 22),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B1220).withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(compact ? 20 : 26),
                      border: Border.all(
                        color: (isHeat ? Colors.redAccent : Colors.orangeAccent)
                            .withValues(alpha: 0.55),
                        width: 1.6,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              (isHeat ? Colors.redAccent : Colors.orangeAccent)
                                  .withValues(alpha: 0.24),
                          blurRadius: 34,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: compact ? 48 : 68,
                          height: compact ? 48 : 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                (isHeat
                                        ? Colors.redAccent
                                        : Colors.orangeAccent)
                                    .withValues(alpha: 0.16),
                            border: Border.all(
                              color: isHeat
                                  ? Colors.redAccent
                                  : Colors.orangeAccent,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            isHeat
                                ? Icons.thermostat_rounded
                                : Icons.memory_rounded,
                            color: isHeat
                                ? Colors.redAccent
                                : Colors.orangeAccent,
                            size: compact ? 28 : 36,
                          ),
                        ),
                        SizedBox(height: compact ? 10 : 16),
                        Text(
                          "YAYIN KAPANDI",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 18 : 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                        SizedBox(height: compact ? 6 : 8),
                        Text(
                          reason,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isHeat
                                ? Colors.redAccent
                                : Colors.orangeAccent,
                            fontSize: compact ? 13 : 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: compact ? 10 : 14),
                        Container(
                          padding: EdgeInsets.all(compact ? 9 : 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.055),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _ShutdownMetric(
                                  icon: Icons.thermostat_rounded,
                                  label: "SICAKLIK",
                                  value: "${_temp.round()}°C",
                                  color: _temp >= GameBalance.warningTemperature
                                      ? Colors.redAccent
                                      : Colors.lightBlueAccent,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _ShutdownMetric(
                                  icon: Icons.speed_rounded,
                                  label: "PC YÜKÜ",
                                  value: "%${_pcLoad.round()}",
                                  color: _pcLoad >= GameBalance.warningPcLoad
                                      ? Colors.orangeAccent
                                      : Colors.greenAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: compact ? 10 : 14),
                        Text(
                          isHeat
                              ? "Soğutucu yükseltmeden uzun yayınlar riskli."
                              : "CPU, GPU veya RAM yükseltmesi yayını daha stabil yapar.",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: compact ? 12 : 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isHeat
                                  ? Colors.redAccent
                                  : Colors.orangeAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: const Text(
                              "ANA SAYFAYA DÖN",
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            ),
            child: child,
          ),
        );
      },
    );

    if (mounted && Navigator.canPop(context)) _popStreamResult(reason: reason);
  }

  void _popStreamResult({String? reason}) {
    final sponsorPenalty = _sponsorPenalty();
    Navigator.of(context, rootNavigator: true).pop({
      "kazanilanTakipci": _newFollowers,
      "kazanilanPara": _money - sponsorPenalty,
      "sponsorPenalty": sponsorPenalty,
      "updatedSponsorTasks": _localSponsorTasks,
      "updatedSponsors": _updatedSponsors(),
      "endReason": reason,
      "finalTemp": _temp.round(),
      "finalPcLoad": _pcLoad.round(),
      "miniGameTitle": _lastMiniGameResult?.title,
      "miniGameScore": _lastMiniGameResult?.score,
    });
  }

  int _sponsorPenalty() {
    final incompleteIds = _localSponsorTasks
        .where((task) => task['isSponsor'] == true && task['done'] != true)
        .map((task) => task['id'].toString().replaceFirst('s_', ''))
        .toSet();
    var total = 0;
    for (final sponsor in widget.activeSponsors) {
      if (incompleteIds.contains(sponsor['id'])) {
        total += (sponsor['penaltyAmount'] as num?)?.toInt() ?? 0;
      }
    }
    return total;
  }

  List<Map<String, dynamic>> _updatedSponsors() {
    final sponsorDone = _localSponsorTasks
        .where((task) => task['isSponsor'] == true && task['done'] == true)
        .map((task) => task['id'].toString().replaceFirst('s_', ''))
        .toSet();

    return widget.activeSponsors.map((sponsor) {
      final copy = Map<String, dynamic>.from(sponsor);
      if (sponsorDone.contains(copy['id'])) {
        final required = (copy['requiredStreams'] as num?)?.toInt() ?? 1;
        final current = (copy['completedStreams'] as num?)?.toInt() ?? 0;
        copy['completedStreams'] = min(required, current + 1);
      }
      copy.remove('icon');
      copy.remove('color');
      copy.remove('details');
      copy.remove('progress');
      return copy;
    }).toList();
  }

  void _addRandomChat(bool isDonation) {
    if (isDonation) {
      final user = _users[_random.nextInt(_users.length)];
      final amount = GameBalance.donationAmount(_random, widget.totalFollowers);
      setState(() {
        _chatMessages.add(
          ChatMessage(
            user,
            "₺$amount bağış gönderdi!",
            Colors.greenAccent,
            badge: "💰",
          ),
        );
        _money += amount;
        _lastDonationUser = user;
        _lastDonationAmount = amount;
        _hype = min(1.0, _hype + 0.1);
      });
    } else {
      final posMessages = [
        "Harika yayın!",
        "EFSANE!",
        "Chat coşuyor",
        "Yayın akıyor",
        "Oooo kral!",
        "Fena oynuyor",
      ];
      final user = _users[_random.nextInt(_users.length)];
      final msg = posMessages[_random.nextInt(posMessages.length)];
      setState(() {
        _chatMessages.add(ChatMessage(user, msg, Colors.cyanAccent));
      });
    }
    if (_chatMessages.length > 50) _chatMessages.removeAt(0);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatDuration(int seconds) {
    int h = seconds ~/ 3600;
    int m = (seconds % 3600) ~/ 60;
    int s = seconds % 60;
    return "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  int get _liveFollowers => widget.totalFollowers + _newFollowers;

  int get _streamerLevel => GameBalance.levelFromFollowers(_liveFollowers);

  double get _streamerLevelProgress {
    final level = _streamerLevel;
    final currentLevelStart = pow(level - 1, 2) * 120;
    final nextLevelStart = pow(level, 2) * 120;
    final span = max(1, nextLevelStart - currentLevelStart);
    return ((_liveFollowers - currentLevelStart) / span).clamp(0.0, 1.0);
  }

  String _formatNumber(int value) {
    final raw = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      buffer.write(raw[i]);
      final remaining = raw.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
    }
    return buffer.toString();
  }

  String _streamQualityLabel() {
    final gpu = widget.hardwareLevels['gpu'] ?? 1;
    final cpu = widget.hardwareLevels['cpu'] ?? 1;
    final ram = widget.hardwareLevels['ram'] ?? 1;
    final score = (gpu * 0.50 + cpu * 0.30 + ram * 0.20).round();
    if (score >= 30) return "4K60";
    if (score >= 18) return "1440p60";
    if (score >= 8) return "1080p60";
    if (score >= 4) return "720p60";
    return "720p30";
  }

  String _streamQualityStatus() {
    if (_temp >= GameBalance.warningTemperature ||
        _pcLoad >= GameBalance.warningPcLoad) {
      return "Riskli";
    }
    if (_hype >= 0.75) return "Mük";
    if (_hype >= 0.45) return "İyi";
    return "Düşük";
  }

  Color _streamQualityColor() {
    if (_temp >= GameBalance.warningTemperature ||
        _pcLoad >= GameBalance.warningPcLoad) {
      return Colors.orangeAccent;
    }
    if (_hype >= 0.45) return Colors.greenAccent;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final compact = size.width < 900 || size.height < 520;
    return Scaffold(
      backgroundColor: const Color(0xFF070B19), // Deep dark background
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [Color(0xFF130B29), Color(0xFF070B19)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(compact ? 8.0 : 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Sol Sütun (İstatistikler)
                Expanded(flex: compact ? 28 : 3, child: _buildLeftColumn()),
                SizedBox(width: compact ? 8 : 12),
                // Orta Sütun (Yayın ve Aksiyonlar)
                Expanded(
                  flex: compact ? 44 : 5,
                  child: _buildCenterColumn(compact: compact),
                ),
                SizedBox(width: compact ? 8 : 12),
                // Sağ Sütun (Chat)
                Expanded(
                  flex: compact ? 28 : 3,
                  child: _buildRightColumn(compact: compact),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- SOL SÜTUN ---
  Widget _buildLeftColumn() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Minimalist Profil Kartı
          _buildGlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.blueAccent,
                  child: ClipOval(
                    child: Image.asset(
                      "assets/streamer.png",
                      errorBuilder: (c, e, s) => const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.playerName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _streamerLevel.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildProgressBar(
                              _streamerLevelProgress,
                              Colors.blueAccent,
                              height: 4,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Yayın Durumu Paneli
          _buildGlassContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        "YAYIN DURUMU",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          "CANLI",
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildStatRow(
                  Icons.schedule_rounded,
                  "Yayın Süresi",
                  _formatDuration(_durationSeconds),
                ),
                const SizedBox(height: 8),
                _buildStatRow(
                  Icons.person,
                  "Şu Anki İzleyici",
                  _formatNumber(_viewers),
                  valueColor: Colors.white,
                ),
                const SizedBox(height: 8),
                _buildStatRow(
                  Icons.people_alt,
                  "Maks. İzleyici",
                  _formatNumber(_peakViewers),
                  valueColor: Colors.white,
                ),
                const SizedBox(height: 8),
                _buildStatRow(
                  Icons.star,
                  "Toplam Takipçi",
                  _formatNumber(_liveFollowers),
                  valueColor: Colors.white,
                  subValue: _newFollowers > 0
                      ? "+${_formatNumber(_newFollowers)}"
                      : null,
                ),
                const SizedBox(height: 8),
                _buildStatRow(
                  Icons.hd,
                  "Yayın Kalitesi",
                  _streamQualityLabel(),
                  valueColor: Colors.white,
                  subValue: _streamQualityStatus(),
                  subValueColor: _streamQualityColor(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Hype Seviyesi
          _buildGlassContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        "HYPE SEVİYESİ",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        "+2 / dk",
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: Colors.deepOrangeAccent,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${(_hype * 100).toInt()}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      " / 100",
                      style: TextStyle(color: Colors.white54, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildProgressBar(_hype, Colors.pinkAccent),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildGlassContainer(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "YAYIN SICAKLIĞI",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.thermostat,
                            color: Colors.lightBlueAccent,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              "${_temp.round()}°C",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _buildProgressBar(
                        (_temp / 100).clamp(0.0, 1.0),
                        _temp > 85 ? Colors.redAccent : Colors.lightBlueAccent,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGlassContainer(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "PC YÜKÜ",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.speed,
                            color: Colors.greenAccent,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              "${_pcLoad.round()}%",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _buildProgressBar(
                        (_pcLoad / 100).clamp(0.0, 1.0),
                        _pcLoad > 85 ? Colors.redAccent : Colors.greenAccent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    IconData icon,
    String label,
    String value, {
    Color valueColor = Colors.white70,
    String? subValue,
    Color subValueColor = Colors.greenAccent,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 2,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.purpleAccent, size: 14),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Flexible(
          flex: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    color: valueColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (subValue != null) ...[
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    subValue,
                    style: TextStyle(
                      color: subValueColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // --- ORTA SÜTUN ---
  Widget _buildCenterColumn({bool compact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Yayın Önizlemesi
        Expanded(
          flex: 7,
          child: _buildGlassContainer(
            padding: EdgeInsets.zero,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    "assets/oda.png",
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(color: Colors.black),
                  ),
                ),
                // YENİ EKLENTİ: Sağ Üst Son İşlemler (Mini Haplar)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildMiniTopStatPill(
                        Icons.alarm,
                        "Son Bağış: $_lastDonationUser - ₺$_lastDonationAmount",
                      ),
                      const SizedBox(height: 6),
                      _buildMiniTopStatPill(
                        Icons.person_add,
                        "Son Takipçi: $_lastFollower",
                        iconColor: Colors.greenAccent,
                      ),
                    ],
                  ),
                ),
                // Orta Üst ON AIR
                Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.pinkAccent),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pinkAccent.withValues(alpha: 0.6),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const Text(
                        "ON AIR",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_activeBroadcastEvent != null)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.36),
                      alignment: Alignment.center,
                      padding: EdgeInsets.all(compact ? 12 : 20),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: compact ? 520 : 640,
                          maxHeight: compact ? 230 : 310,
                        ),
                        child: _broadcastEventCard(
                          _activeBroadcastEvent!,
                          compact: compact,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: compact ? 8 : 12),
        // Aksiyonlar Kısmı - YAYINDA YAPILACAKLAR
        Expanded(
          flex: compact ? 4 : 3,
          child: _buildGlassContainer(
            padding: EdgeInsets.all(compact ? 8 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "YAYINDA YAPILACAKLAR",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: compact ? 8 : 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: compact ? 4 : 8),
                Expanded(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _ActionButton(
                        "OYUNU OYNA",
                        Icons.videogame_asset,
                        "Snake, Runner veya Blok Eşleştirme seç.",
                        "OYUN",
                        "+SKOR",
                        Colors.purpleAccent,
                        compact: compact,
                        onTap: _openMiniGamePicker,
                      ),
                      _ActionButton(
                        "MOLA",
                        Icons.coffee_outlined,
                        "Chat sakinleşsin, yayın temposu dengelensin.",
                        "DENGE",
                        "-5",
                        Colors.white70,
                        compact: compact,
                        onTap: () => _applyAction(hype: -0.06),
                      ),
                      ..._localSponsorTasks
                          .where(
                            (task) =>
                                task['isSponsor'] == true &&
                                task['done'] != true,
                          )
                          .map(
                            (task) => _ActionButton(
                              task['title']?.toString() ?? "SPONSOR",
                              Icons.handshake_rounded,
                              task['title']?.toString() ??
                                  "Sponsor gorevini tamamla",
                              null,
                              null,
                              Colors.greenAccent,
                              compact: compact,
                              label: "TAMAMLA",
                              logoText: task['logoText']?.toString(),
                              logoColor: Color(
                                (task['colorValue'] as num?)?.toInt() ??
                                    0xFF22C55E,
                              ),
                              onTap: () =>
                                  _completeSponsorTask(task['id'].toString()),
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _applyAction({
    double energy = 0,
    double hype = 0,
    int followers = 0,
    int money = 0,
  }) {
    setState(() {
      _energy = (_energy + energy).clamp(0.0, 1.0);
      _hype = (_hype + hype).clamp(0.0, 1.0);
      _newFollowers += followers;
      _money += money;
    });
  }

  BroadcastEvent _randomBroadcastEvent() {
    final events = <BroadcastEvent>[
      const BroadcastEvent(
        title: "Eski bir klip gündeme geldi",
        description:
            "Chat, daha önceki yayında yaptığın komik hatayı tekrar paylaşıyor. Konuyu nasıl yönetirsin?",
        choices: [
          BroadcastChoice(
            label: "Kendinle dalga geç",
            resultText:
                "Samimi davrandın. Chat bunu iyi karşıladı ve klip yeniden paylaşıldı.",
            followers: 9,
            money: 28,
            hype: 0.08,
            chatReactions: [
              "kendine gülebilmesi iyi ya",
              "klip tekrar patlar bu arada",
            ],
          ),
          BroadcastChoice(
            label: "Konuyu sert kapat",
            resultText: "Gergin cevap verdin. Chatin bir kısmı yayından çıktı.",
            followers: -6,
            money: -12,
            hype: -0.07,
            chatReactions: ["niye bu kadar gerildi", "chat buz kesti"],
          ),
        ],
      ),
      const BroadcastEvent(
        title: "Yeni izleyici teknik yardım istedi",
        description:
            "Bir izleyici yayın ayarlarını soruyor. Cevabın yeni başlayanlara örnek olacak.",
        choices: [
          BroadcastChoice(
            label: "Kısa ve net anlat",
            resultText:
                "Anlaşılır konuştun. Yeni izleyiciler yayını takip etmeye başladı.",
            followers: 12,
            money: 18,
            hype: 0.05,
            chatReactions: ["işte aradığım cevap", "adam düzgün anlatıyor"],
          ),
          BroadcastChoice(
            label: "Geçiştir",
            resultText:
                "Soruyu boş bıraktın. Chat ilgisiz göründüğünü söyledi.",
            followers: -4,
            money: 0,
            hype: -0.04,
            chatReactions: ["cevap verse iyiydi", "yeni geleni kaçırdı"],
          ),
        ],
      ),
      const BroadcastEvent(
        title: "Sponsor ürünüyle ilgili soru geldi",
        description:
            "Chat ürünün gerçekten iyi olup olmadığını soruyor. Güven kaybetmeden cevap vermen gerekiyor.",
        choices: [
          BroadcastChoice(
            label: "Artı ve eksisini söyle",
            resultText:
                "Dürüst cevap verdin. Chat reklamı daha güvenilir buldu.",
            followers: 8,
            money: 42,
            hype: 0.06,
            chatReactions: ["reklam ama dürüst anlattı", "güven verdi"],
          ),
          BroadcastChoice(
            label: "Abartılı öv",
            resultText: "Fazla reklam koktu. İzleyiciler samimiyetsiz buldu.",
            followers: -7,
            money: 15,
            hype: -0.06,
            chatReactions: ["bu kadar da övülmez", "reklam modu açıldı"],
          ),
        ],
      ),
      const BroadcastEvent(
        title: "Oyunda kritik an yakalandı",
        description:
            "Chat senden sakin kalmanı bekliyor. Bir hata yayının havasını bozabilir.",
        choices: [
          BroadcastChoice(
            label: "Odaklan ve anlat",
            resultText:
                "Pozisyonu iyi yönettin. İzleyiciler oyunu daha rahat takip etti.",
            followers: 10,
            money: 30,
            hype: 0.07,
            chatReactions: ["çok temiz anlattı", "bu an klip olur"],
          ),
          BroadcastChoice(
            label: "Suçu oyuna at",
            resultText: "Bahane gibi duyuldu. Chat performansı eleştirdi.",
            followers: -5,
            money: -8,
            hype: -0.05,
            chatReactions: ["bahane başladı", "oyuna suç atma abi"],
          ),
        ],
      ),
      const BroadcastEvent(
        title: "Chat moderasyon istiyor",
        description:
            "Yorumlarda tartışma büyüyor. Yayının kalitesini koruman gerekiyor.",
        choices: [
          BroadcastChoice(
            label: "Kuralları sakin hatırlat",
            resultText:
                "Yayının kontrolünü aldın. Chat daha rahat akmaya başladı.",
            followers: 7,
            money: 12,
            hype: 0.04,
            chatReactions: ["iyi toparladı", "modlar da rahatladı"],
          ),
          BroadcastChoice(
            label: "Tartışmaya gir",
            resultText: "Tartışma büyüdü. Bazı izleyiciler yayından çıktı.",
            followers: -8,
            money: -10,
            hype: -0.08,
            chatReactions: ["yayın kavgaya döndü", "ben çıkıyorum"],
          ),
        ],
      ),
    ];
    return events[_random.nextInt(events.length)];
  }

  void _chooseBroadcastEvent(BroadcastChoice choice) {
    setState(() {
      _activeBroadcastEvent = null;
      _newFollowers += choice.followers;
      _money += choice.money;
      _hype = (_hype + choice.hype).clamp(0.0, 1.0);
      _chatMessages.add(
        ChatMessage("Yayın", choice.resultText, Colors.lightBlueAccent),
      );
      for (final reaction in choice.chatReactions) {
        _chatMessages.add(
          ChatMessage(
            _users[_random.nextInt(_users.length)],
            reaction,
            choice.followers >= 0 ? Colors.greenAccent : Colors.redAccent,
          ),
        );
      }
      if (_chatMessages.length > 50) {
        _chatMessages.removeRange(0, _chatMessages.length - 50);
      }
    });
    _scrollToBottom();
  }

  Future<void> _openMiniGamePicker() async {
    final selected = await showModalBottomSheet<Widget>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0B1220),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final media = MediaQuery.of(context);
        final compact = media.size.height < 560 || media.size.width < 900;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: media.size.height * 0.84),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                compact ? 12 : 16,
                compact ? 10 : 16,
                compact ? 12 : 16,
                compact ? 10 : 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "OYUN SEÇ",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 16 : 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: compact ? 8 : 12),
                  _MiniGameTile(
                    title: "Snake",
                    desc: "Yemi topla, çarpmadan büyü.",
                    icon: Icons.grid_4x4_rounded,
                    color: Colors.greenAccent,
                    game: const SnakeGameScreen(),
                    compact: compact,
                  ),
                  _MiniGameTile(
                    title: "Runner",
                    desc: "Üç şeritte kaç, coinleri topla.",
                    icon: Icons.directions_run_rounded,
                    color: Colors.cyanAccent,
                    game: const RunnerGameScreen(),
                    compact: compact,
                  ),
                  _MiniGameTile(
                    title: "Blok Eşleştirme",
                    desc: "Kapalı kartları aç, çiftleri bul.",
                    icon: Icons.style_rounded,
                    color: Colors.amberAccent,
                    game: const MemoryMatchGameScreen(),
                    compact: compact,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (selected == null || !mounted) return;
    final result = await Navigator.push<MiniGameResult>(
      context,
      MaterialPageRoute(builder: (_) => selected),
    );
    if (result != null && mounted) {
      _applyMiniGameResult(result);
    }
  }

  void _applyMiniGameResult(MiniGameResult result) {
    setState(() {
      _lastMiniGameResult = result;
      _money += result.money;
      _newFollowers += result.followers;
      _hype = (_hype + result.hype).clamp(0.0, 1.0);
      _energy = (_energy + result.energy).clamp(0.0, 1.0);
      _temp += result.heat;
      _pcLoad += result.load;
      _chatMessages.add(
        ChatMessage(
          "GameBot",
          "${result.title}: ${result.score} puan, ${_signed(result.followers)} takipçi, ${_signed(result.money)}₺",
          result.money >= 0 ? Colors.amberAccent : Colors.redAccent,
          badge: "🎮",
        ),
      );
      if (_chatMessages.length > 50) _chatMessages.removeAt(0);
    });
    _scrollToBottom();
    _checkHardwareShutdown();
  }

  String _signed(int value) => value >= 0 ? "+$value" : value.toString();

  void _completeSponsorTask(String taskId) {
    setState(() {
      final index = _localSponsorTasks.indexWhere(
        (task) => task['id'] == taskId,
      );
      if (index == -1) return;
      _localSponsorTasks[index]['done'] = true;
      _money += (_localSponsorTasks[index]['reward'] as num?)?.toInt() ?? 0;
      _hype = min(1.0, _hype + 0.16);
    });
  }

  Widget _broadcastEventCard(BroadcastEvent event, {required bool compact}) {
    return _buildGlassContainer(
      padding: EdgeInsets.all(compact ? 10 : 14),
      borderColor: Colors.amberAccent.withValues(alpha: 0.32),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: compact ? 40 : 52,
                  height: compact ? 40 : 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(compact ? 12 : 16),
                    color: Colors.amberAccent.withValues(alpha: 0.14),
                    border: Border.all(
                      color: Colors.amberAccent.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Icon(
                    Icons.campaign_rounded,
                    color: Colors.amberAccent,
                    size: compact ? 22 : 30,
                  ),
                ),
                SizedBox(width: compact ? 10 : 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 14 : 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: compact ? 4 : 7),
                      Text(
                        event.description,
                        maxLines: compact ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: compact ? 10 : 13,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 10 : 14),
            Row(
              children: [
                for (var i = 0; i < event.choices.length; i++) ...[
                  Expanded(
                    child: SizedBox(
                      height: compact ? 36 : 46,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () =>
                              _chooseBroadcastEvent(event.choices[i]),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: i == 0
                                ? Colors.greenAccent
                                : Colors.orangeAccent,
                            foregroundColor: const Color(0xFF07111F),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            event.choices[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: compact ? 10 : 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (i != event.choices.length - 1)
                    SizedBox(width: compact ? 8 : 10),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniTopStatPill(
    IconData icon,
    String text, {
    Color iconColor = Colors.white70,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 12),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // --- SAĞ SÜTUN ---
  Widget _buildRightColumn({bool compact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // CANLI SOHBET
        Expanded(
          flex: 8,
          child: _buildGlassContainer(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        "CANLI SOHBET",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.person,
                          color: Colors.white54,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "$_viewers",
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    controller: _chatScrollController,
                    itemCount: _chatMessages.length,
                    itemBuilder: (context, index) {
                      final msg = _chatMessages[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (msg.badge != null)
                              Text(
                                msg.badge!,
                                style: const TextStyle(fontSize: 10),
                              ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "${msg.user}: ",
                                      style: TextStyle(
                                        color: msg.color,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                    TextSpan(
                                      text: msg.message,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Mesajını yaz...",
                          style: TextStyle(color: Colors.white24, fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.emoji_emotions_outlined,
                        color: Colors.white54,
                        size: 16,
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.send, color: Colors.blueAccent, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // YAYINI BİTİR Butonu
        SizedBox(
          height: compact ? 52 : 70,
          child: GestureDetector(
            onTap: () => _finishStream(),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.redAccent, Colors.red.shade900],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.redAccent.withValues(alpha: 0.5),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.power_settings_new, color: Colors.white, size: 24),
                  SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      "YAYINI BİTİR",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        letterSpacing: 1.2,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- ORTAK BİLEŞENLER ---
  Widget _buildGlassContainer({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(12),
    double borderRadius = 16,
    Color? borderColor,
    double? width,
    double? height,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? Colors.blueAccent.withValues(alpha: 0.2),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: padding,
            color: Colors.white.withValues(alpha: 0.03),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(
    double value,
    Color color, {
    double width = double.infinity,
    double height = 6,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(height / 2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.6),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final String desc;
  final String? cost;
  final String? gain;
  final Color color;
  final String? label;
  final VoidCallback? onTap;
  final bool compact;
  final String? logoText;
  final Color? logoColor;

  const _ActionButton(
    this.title,
    this.icon,
    this.desc,
    this.cost,
    this.gain,
    this.color, {
    this.label,
    this.onTap,
    this.compact = false,
    this.logoText,
    this.logoColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: compact ? 100 : 130,
        margin: EdgeInsets.only(right: compact ? 6 : 12),
        padding: EdgeInsets.all(compact ? 6 : 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.02),
          borderRadius: BorderRadius.circular(compact ? 12 : 16),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final hideDesc = compact || constraints.maxHeight < 78;
            final content = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (logoText != null)
                  CircleAvatar(
                    radius: compact ? 10 : 15,
                    backgroundColor: (logoColor ?? color).withValues(
                      alpha: 0.16,
                    ),
                    child: Text(
                      logoText!,
                      style: TextStyle(
                        color: logoColor ?? color,
                        fontWeight: FontWeight.w900,
                        fontSize: compact ? 7 : 10,
                      ),
                    ),
                  )
                else
                  Icon(icon, color: color, size: compact ? 16 : 26),
                SizedBox(height: compact ? 2 : 5),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: compact ? 8 : 10,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!hideDesc) ...[
                  const SizedBox(height: 3),
                  Text(
                    desc,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 8,
                      height: 1.05,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                SizedBox(height: compact ? 2 : 4),
                if (cost != null)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bolt,
                          color: Colors.yellowAccent,
                          size: compact ? 8 : 12,
                        ),
                        Text(
                          cost!,
                          style: TextStyle(
                            color: Colors.yellowAccent,
                            fontSize: compact ? 7 : 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: compact ? 3 : 8),
                        Icon(
                          Icons.local_fire_department,
                          color: Colors.redAccent,
                          size: compact ? 8 : 12,
                        ),
                        Text(
                          gain!,
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: compact ? 7 : 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (label != null)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 5 : 8,
                      vertical: compact ? 1 : 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      label!,
                      style: TextStyle(
                        color: color,
                        fontSize: compact ? 7 : 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            );

            return Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(width: constraints.maxWidth, child: content),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MiniGameTile extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final Widget game;
  final bool compact;

  const _MiniGameTile({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
    required this.game,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 7 : 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(compact ? 13 : 16),
        onTap: () => Navigator.pop(context, game),
        child: Container(
          padding: EdgeInsets.all(compact ? 9 : 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.055),
            borderRadius: BorderRadius.circular(compact ? 13 : 16),
            border: Border.all(color: color.withValues(alpha: 0.32)),
          ),
          child: Row(
            children: [
              Container(
                width: compact ? 34 : 44,
                height: compact ? 34 : 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(compact ? 11 : 14),
                ),
                child: Icon(icon, color: color, size: compact ? 19 : 24),
              ),
              SizedBox(width: compact ? 9 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: compact ? 13 : 14,
                      ),
                    ),
                    SizedBox(height: compact ? 1 : 3),
                    Text(
                      desc,
                      maxLines: compact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: compact ? 10 : 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white54),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShutdownMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ShutdownMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
