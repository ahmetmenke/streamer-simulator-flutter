import 'package:flutter/material.dart';
import 'dart:ui';

class StreamerData {
  final String name;
  final int followers;
  final bool isPlayer;
  final bool isTurkish;
  final int worldRank;

  StreamerData({
    required this.name,
    required this.followers,
    this.isPlayer = false,
    this.isTurkish = false,
    this.worldRank = 0,
  });
}

class SiralamaSayfasi extends StatefulWidget {
  final int playerFollowers;
  final String playerName;
  final int currentRank;

  const SiralamaSayfasi({
    super.key,
    required this.playerFollowers,
    required this.playerName,
    required this.currentRank,
  });

  @override
  State<SiralamaSayfasi> createState() => _SiralamaSayfasiState();
}

class _SiralamaSayfasiState extends State<SiralamaSayfasi> {
  int activeTab = 0; // 0: Dünya, 1: Türkiye

  late List<StreamerData> worldTop100;
  late List<StreamerData> turkeyTop100;

  @override
  void initState() {
    super.initState();
    _generateData();
  }

  void _generateData() {
    // Dünya İlk 100
    List<StreamerData> worldTemp = [];
    for (int i = 0; i < 100; i++) {
      worldTemp.add(
        StreamerData(
          name: "Global_Star_${i + 1}",
          followers: 5000000 - (i * 40000),
          worldRank: i + 1,
          isTurkish: i == 14, // Sadece TR 1.si dünya 15. olsun
        ),
      );
    }

    // Türkiye İlk 100
    List<StreamerData> trTemp = [];
    for (int i = 0; i < 100; i++) {
      // TR 1.si dünyada 15.
      // TR 100.sü dünyada yaklaşık 15 + (100 * 8) = 815. olsun
      int wRank = 15 + (i * 8);
      trTemp.add(
        StreamerData(
          name: i == 0 ? "Kaptan_TR" : "Oyuncu_TR_${i + 1}",
          followers: 4400000 - (i * 35000),
          isTurkish: true,
          worldRank: wRank,
        ),
      );
    }

    // Oyuncuyu listelere uygunsa ekle
    StreamerData player = StreamerData(
      name: "SEN (${widget.playerName})",
      followers: widget.playerFollowers,
      isPlayer: true,
      isTurkish: true,
      worldRank: widget.currentRank,
    );

    // Listeleri hazırla
    worldTop100 = worldTemp;
    if (widget.currentRank <= 100) {
      worldTop100.add(player);
      worldTop100.sort((a, b) => b.followers.compareTo(a.followers));
      worldTop100 = worldTop100.take(100).toList();
    }

    turkeyTop100 = trTemp;
    int playerTrRank = widget.currentRank ~/ 5; // Dünya 5000 = TR 1000
    if (playerTrRank <= 100) {
      turkeyTop100.add(player);
      turkeyTop100.sort((a, b) => b.followers.compareTo(a.followers));
      turkeyTop100 = turkeyTop100.take(100).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayList = activeTab == 0 ? worldTop100 : turkeyTop100;
    bool playerInDisplay = displayList.any((s) => s.isPlayer);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.black54),
            ),
          ),
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.75,
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white10, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orangeAccent.withValues(alpha: 0.1),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(25, 20, 25, 15),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          color: Colors.orangeAccent,
                          size: 28,
                        ),
                        const SizedBox(width: 15),
                        const Text(
                          "SIRALAMA",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        _tabButton("DÜNYA", 0),
                        const SizedBox(width: 10),
                        _tabButton("TÜRKİYE", 1),
                        const SizedBox(width: 25),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),

                  // Table Header
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 40,
                          child: Text(
                            "SIRA",
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            "YAYINCI",
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 60,
                          child: Text(
                            "DÜNYA",
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          "TAKİPÇİ",
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.white10, height: 1),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      itemCount: displayList.length,
                      itemBuilder: (context, index) {
                        final streamer = displayList[index];
                        return _buildStreamerItem(streamer, index + 1);
                      },
                    ),
                  ),

                  // Footer
                  if (!playerInDisplay) _buildPlayerRankFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    bool isActive = activeTab == index;
    return GestureDetector(
      onTap: () => setState(() => activeTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.orangeAccent.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isActive
                ? Colors.orangeAccent.withValues(alpha: 0.5)
                : Colors.white10,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.orangeAccent : Colors.white54,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStreamerItem(StreamerData streamer, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: streamer.isPlayer
            ? Colors.greenAccent.withValues(alpha: 0.1)
            : Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: streamer.isPlayer
              ? Colors.greenAccent.withValues(alpha: 0.3)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              "$rank.",
              style: TextStyle(
                color: rank <= 3 ? Colors.orangeAccent : Colors.white38,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          Expanded(
            child: Text(
              streamer.name,
              style: TextStyle(
                color: streamer.isPlayer ? Colors.greenAccent : Colors.white,
                fontWeight: streamer.isPlayer
                    ? FontWeight.bold
                    : FontWeight.normal,
                fontSize: 15,
              ),
            ),
          ),
          SizedBox(
            width: 60,
            child: Text(
              "#${streamer.worldRank}",
              style: const TextStyle(color: Colors.white24, fontSize: 12),
            ),
          ),
          Text(
            _formatFollowers(streamer.followers),
            style: const TextStyle(
              color: Colors.blueAccent,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerRankFooter() {
    int currentTRRank = widget.currentRank ~/ 5;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.leaderboard, color: Colors.orangeAccent, size: 18),
          const SizedBox(width: 15),
          Text(
            "${activeTab == 0 ? "DÜNYA" : "TÜRKİYE"} SIRALAMASINDA ",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            "${activeTab == 0 ? widget.currentRank : currentTRRank}. ",
            style: const TextStyle(
              color: Colors.orangeAccent,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const Text(
            "SIRADASIN",
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatFollowers(int count) {
    if (count >= 1000000) return "${(count / 1000000).toStringAsFixed(1)}M";
    if (count >= 1000) return "${(count / 1000).toStringAsFixed(1)}K";
    return count.toString();
  }
}
