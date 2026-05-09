import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/services/game_balance.dart';

class HardwareShopDialog extends StatefulWidget {
  final String title;
  final int Function() money;
  final Map<String, int> hardwareLevels;
  final void Function(String part) onUpgrade;

  const HardwareShopDialog({
    super.key,
    required this.title,
    required this.money,
    required this.hardwareLevels,
    required this.onUpgrade,
  });

  @override
  State<HardwareShopDialog> createState() => _HardwareShopDialogState();
}

class _HardwareShopDialogState extends State<HardwareShopDialog> {
  String selectedPart = 'cooler';

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final compact = size.width < 920 || size.height < 560;
    final stacked = size.width < 700 && size.height >= size.width;
    final parts = GameBalance.hardwareNames.keys.toList();

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.62),
      body: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: SafeArea(
          child: Center(
            child: Container(
              width: size.width * (compact ? 0.98 : 0.90),
              height: size.height * (compact ? 0.94 : 0.86),
              constraints: const BoxConstraints(maxWidth: 1180, maxHeight: 700),
              padding: EdgeInsets.all(compact ? 10 : 18),
              decoration: BoxDecoration(
                color: const Color(0xFF07111F).withValues(alpha: 0.97),
                borderRadius: BorderRadius.circular(compact ? 18 : 24),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.24),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.16),
                    blurRadius: 34,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _shopHeader(compact: compact),
                  SizedBox(height: compact ? 10 : 14),
                  Expanded(
                    child: stacked
                        ? Column(
                            children: [
                              Expanded(
                                child: _hardwareTileGrid(
                                  parts: parts,
                                  compact: true,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: (size.height * 0.25).clamp(
                                  140.0,
                                  190.0,
                                ),
                                child: _hardwareDetailPanel(
                                  selectedPart,
                                  compact: true,
                                  onUpgrade: () => _upgradePart(selectedPart),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                flex: 9,
                                child: _hardwareTileGrid(
                                  parts: parts,
                                  compact: compact,
                                ),
                              ),
                              SizedBox(width: compact ? 10 : 18),
                              Expanded(
                                flex: 11,
                                child: _hardwareDetailPanel(
                                  selectedPart,
                                  compact: compact,
                                  forceWide: true,
                                  onUpgrade: () => _upgradePart(selectedPart),
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _upgradePart(String part) {
    widget.onUpgrade(part);
    setState(() {});
  }

  Widget _shopHeader({required bool compact}) {
    return Row(
      children: [
        _shopLogo(compact: compact),
        SizedBox(width: compact ? 9 : 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 17 : 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              if (!compact)
                const Text(
                  "Yayın performansını güçlendir, sıcaklık ve PC yükünü kontrol altında tut.",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        _shopMoneyPill(),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            foregroundColor: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _shopMoneyPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
      ),
      child: Text(
        "${_formatNumber(widget.money())}₺",
        style: const TextStyle(
          color: Colors.amber,
          fontWeight: FontWeight.w900,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _shopLogo({required bool compact}) {
    return Container(
      width: compact ? 34 : 44,
      height: compact ? 34 : 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(compact ? 12 : 15),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF22C55E), Color(0xFF38BDF8), Color(0xFFA855F7)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.greenAccent.withValues(alpha: 0.28),
            blurRadius: 18,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -7,
            top: -7,
            child: Container(
              width: compact ? 24 : 30,
              height: compact ? 24 : 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
          ),
          Center(
            child: Icon(
              Icons.shopping_bag_rounded,
              color: Colors.black.withValues(alpha: 0.78),
              size: compact ? 20 : 26,
            ),
          ),
        ],
      ),
    );
  }

  Widget _shopWarningBanner(String warning) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.orangeAccent.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.36)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.orangeAccent,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              warning,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hardwareTileGrid({
    required List<String> parts,
    required bool compact,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: compact ? 8 : 12),
          child: Row(
            children: [
              const Icon(
                Icons.memory_rounded,
                color: Color(0xFF38BDF8),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                "PC PARÇALARI",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 13 : 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: compact ? 8 : 12),
            itemCount: parts.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: compact ? 8 : 12,
              mainAxisSpacing: compact ? 8 : 12,
              childAspectRatio: compact ? 0.98 : 0.86,
            ),
            itemBuilder: (context, index) {
              final part = parts[index];
              return _hardwareShopCard(
                part: part,
                selected: selectedPart == part,
                compact: compact,
                onSelect: () => setState(() => selectedPart = part),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _hardwareShopCard({
    required String part,
    required bool selected,
    required bool compact,
    required VoidCallback onSelect,
  }) {
    final name = GameBalance.hardwareNames[part] ?? part;
    final level = widget.hardwareLevels[part] ?? 1;
    final cost = GameBalance.upgradeCost(part, level);
    final isMax = level >= GameBalance.maxHardwareLevel;
    final canBuy = !isMax && widget.money() >= cost;
    final accent = _hardwareAccent(part);

    return InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.all(compact ? 10 : 14),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent.withValues(alpha: 0.65) : Colors.white12,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Spacer(),
                Container(
                  width: compact ? 7 : 8,
                  height: compact ? 7 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? accent
                        : Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 7 : 9,
                    vertical: compact ? 4 : 5,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accent.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    "SV $level",
                    style: TextStyle(
                      color: accent,
                      fontSize: compact ? 10 : 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: _hardwareProductArt(part, size: compact ? 74 : 126),
              ),
            ),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 14 : 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: compact ? 4 : 6),
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 14,
                  vertical: compact ? 3 : 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A1B32).withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withValues(alpha: 0.36)),
                ),
                child: Text(
                  "Seviye $level",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: compact ? 11 : 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            SizedBox(height: compact ? 7 : 12),
            Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
            SizedBox(height: compact ? 6 : 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.monetization_on_rounded,
                  color: canBuy || isMax ? Colors.greenAccent : Colors.white38,
                  size: compact ? 16 : 20,
                ),
                SizedBox(width: compact ? 5 : 8),
                Flexible(
                  child: Text(
                    isMax ? "MAKSIMUM" : _formatNumber(cost),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: canBuy || isMax
                          ? Colors.greenAccent
                          : Colors.white38,
                      fontSize: compact ? 13 : 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _hardwareDetailPanel(
    String part, {
    required bool compact,
    bool forceWide = false,
    required VoidCallback onUpgrade,
  }) {
    final name = GameBalance.hardwareNames[part] ?? part;
    final level = widget.hardwareLevels[part] ?? 1;
    final cost = GameBalance.upgradeCost(part, level);
    final isMax = level >= GameBalance.maxHardwareLevel;
    final canBuy = !isMax && widget.money() >= cost;
    final accent = _hardwareAccent(part);
    final warnings = _hardwareWarningsForPart(part);

    if (!compact || forceWide) {
      return _desktopDetailPanel(
        part: part,
        name: name,
        level: level,
        cost: cost,
        isMax: isMax,
        canBuy: canBuy,
        accent: accent,
        warnings: warnings,
        compact: compact,
        onUpgrade: onUpgrade,
      );
    }

    return Container(
      padding: EdgeInsets.all(compact ? 14 : 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.13),
            Colors.white.withValues(alpha: 0.052),
            Colors.black.withValues(alpha: 0.16),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.36)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.13),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _hardwareBadge(part, size: compact ? 54 : 96),
                      SizedBox(width: compact ? 12 : 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "SEÇİLİ PARÇA",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: compact ? 9 : 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.7,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 18 : 26,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: level / GameBalance.maxHardwareLevel,
                                minHeight: compact ? 7 : 9,
                                backgroundColor: Colors.white10,
                                color: accent,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Seviye $level / ${GameBalance.maxHardwareLevel}",
                              style: TextStyle(
                                color: accent,
                                fontSize: compact ? 11 : 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 12 : 18),
                  Text(
                    _hardwareRole(part),
                    maxLines: compact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: compact ? 11 : 13,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 18),
                  _detailMetricGrid(
                    accent: accent,
                    compact: compact,
                    children: [
                      _detailMetric(
                        "Etki",
                        _hardwareEffectValue(part, level),
                        Icons.trending_up_rounded,
                        accent,
                        compact: compact,
                      ),
                      _detailMetric(
                        "Sonraki",
                        _hardwareEffectValue(
                          part,
                          min(level + 1, GameBalance.maxHardwareLevel),
                        ),
                        Icons.arrow_upward_rounded,
                        accent,
                        compact: compact,
                      ),
                      _detailMetric(
                        "Maliyet",
                        isMax ? "MAX" : "${_formatNumber(cost)}₺",
                        Icons.monetization_on_rounded,
                        accent,
                        compact: compact,
                      ),
                      _detailMetric(
                        "Durum",
                        isMax
                            ? "Tamam"
                            : canBuy
                            ? "Alınır"
                            : "Para yok",
                        canBuy || isMax
                            ? Icons.check_circle_rounded
                            : Icons.lock_rounded,
                        canBuy || isMax ? accent : Colors.white38,
                        compact: compact,
                      ),
                    ],
                  ),
                  if (warnings.isNotEmpty) ...[
                    SizedBox(height: compact ? 10 : 14),
                    _shopWarningBanner(warnings.first),
                  ] else ...[
                    SizedBox(height: compact ? 10 : 14),
                    _shopInfoBanner(_hardwareBenefit(part), accent),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: compact ? 10 : 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: canBuy ? onUpgrade : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.white12,
                disabledForegroundColor: Colors.white38,
                padding: EdgeInsets.symmetric(vertical: compact ? 11 : 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                isMax ? "MAKSIMUM SEVİYE" : "YÜKSELT ${_formatNumber(cost)}₺",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: compact ? 12 : 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _desktopDetailPanel({
    required String part,
    required String name,
    required int level,
    required int cost,
    required bool isMax,
    required bool canBuy,
    required Color accent,
    required List<String> warnings,
    required bool compact,
    required VoidCallback onUpgrade,
  }) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFF071326).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.36), width: 1.5),
        boxShadow: [
          BoxShadow(color: accent.withValues(alpha: 0.14), blurRadius: 28),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: compact ? 4 : 5,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: compact ? 128 : 250,
                        height: compact ? 128 : 250,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: accent.withValues(alpha: 0.10),
                          ),
                        ),
                      ),
                      Container(
                        width: compact ? 98 : 185,
                        height: compact ? 98 : 185,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent.withValues(alpha: 0.05),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.18),
                              blurRadius: 42,
                            ),
                          ],
                        ),
                      ),
                      _hardwareProductArt(part, size: compact ? 128 : 230),
                    ],
                  ),
                ),
                SizedBox(width: compact ? 10 : 24),
                Expanded(
                  flex: compact ? 5 : 4,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 24 : 42,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: compact ? 8 : 18),
                        Text(
                          "Seviye",
                          style: TextStyle(
                            color: accent,
                            fontSize: compact ? 11 : 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: compact ? 5 : 8),
                        Row(
                          children: [
                            _levelHex(
                              level.toString(),
                              accent,
                              active: true,
                              compact: compact,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 8 : 18,
                              ),
                              child: Icon(
                                Icons.keyboard_double_arrow_right_rounded,
                                color: accent.withValues(alpha: 0.45),
                                size: compact ? 22 : 32,
                              ),
                            ),
                            _levelHex(
                              isMax
                                  ? "MAX"
                                  : min(
                                      level + 1,
                                      GameBalance.maxHardwareLevel,
                                    ).toString(),
                              Colors.white54,
                              active: false,
                              compact: compact,
                            ),
                          ],
                        ),
                        SizedBox(height: compact ? 8 : 18),
                        _mockStatRow(
                          icon: _hardwareIcon(part),
                          label: _hardwareBenefit(part),
                          now: _hardwareEffectValue(part, level),
                          next: _hardwareEffectValue(
                            part,
                            min(level + 1, GameBalance.maxHardwareLevel),
                          ),
                          accent: accent,
                          compact: compact,
                        ),
                        _mockStatRow(
                          icon: Icons.speed_rounded,
                          label: "Yayın Stabilitesi",
                          now: "+%${min(60, level)}",
                          next: "+%${min(60, level + 2)}",
                          accent: Colors.greenAccent,
                          compact: compact,
                        ),
                        _mockStatRow(
                          icon: Icons.thermostat_rounded,
                          label: "Risk Kontrolü",
                          now: warnings.isEmpty ? "Dengeli" : "Riskli",
                          next: "Daha iyi",
                          accent: warnings.isEmpty
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                          compact: compact,
                        ),
                        SizedBox(height: compact ? 8 : 14),
                        if (warnings.isNotEmpty)
                          _shopWarningBanner(warnings.first)
                        else
                          _shopInfoBanner(_hardwareBenefit(part), accent),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
          SizedBox(height: compact ? 10 : 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Maliyet",
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: compact ? 2 : 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: Colors.greenAccent,
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isMax ? "MAX" : _formatNumber(cost),
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: compact ? 18 : 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: compact ? 156 : 300,
                height: compact ? 44 : 58,
                child: ElevatedButton.icon(
                  onPressed: canBuy ? onUpgrade : null,
                  icon: const Icon(Icons.keyboard_double_arrow_up_rounded),
                  label: Text(isMax ? "Maksimum" : "Yükselt"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22D3EE),
                    foregroundColor: const Color(0xFF04111D),
                    disabledBackgroundColor: Colors.white12,
                    disabledForegroundColor: Colors.white38,
                    textStyle: TextStyle(
                      fontSize: compact ? 17 : 26,
                      fontWeight: FontWeight.w900,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _levelHex(
    String value,
    Color color, {
    required bool active,
    required bool compact,
  }) {
    return Container(
      width: compact ? 36 : 56,
      height: compact ? 36 : 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: active ? 0.9 : 0.55),
          width: 2,
        ),
      ),
      child: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: active ? color : Colors.white70,
          fontSize: value == "MAX" ? (compact ? 10 : 15) : (compact ? 16 : 24),
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _mockStatRow({
    required IconData icon,
    required String label,
    required String now,
    required String next,
    required Color accent,
    required bool compact,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 6 : 11),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: compact ? 17 : 24),
          SizedBox(width: compact ? 7 : 12),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 11 : 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            now,
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 11 : 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(width: compact ? 9 : 18),
          Text(
            next,
            style: TextStyle(
              color: accent,
              fontSize: compact ? 11 : 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailMetricGrid({
    required Color accent,
    required bool compact,
    required List<Widget> children,
  }) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: compact ? 8 : 10,
      crossAxisSpacing: compact ? 8 : 10,
      childAspectRatio: compact ? 2.5 : 2.35,
      children: children,
    );
  }

  Widget _shopInfoBanner(String text, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: accent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailMetric(
    String label,
    String value,
    IconData icon,
    Color accent, {
    required bool compact,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 12,
        vertical: compact ? 7 : 10,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: compact ? 16 : 18),
          SizedBox(width: compact ? 6 : 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: compact ? 9 : 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 11 : 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hardwareBadge(String part, {required double size}) {
    final accent = _hardwareAccent(part);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -size * 0.10,
            top: -size * 0.10,
            child: Container(
              width: size * 0.48,
              height: size * 0.48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.18),
              ),
            ),
          ),
          Positioned(
            left: size * 0.16,
            bottom: size * 0.16,
            child: Container(
              width: size * 0.13,
              height: size * 0.13,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
          ),
          Center(
            child: _hardwareVisual(part, size: size, accent: accent),
          ),
        ],
      ),
    );
  }

  Widget _hardwareProductArt(String part, {required double size}) {
    final accent = _hardwareAccent(part);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: 0.20),
                    accent.withValues(alpha: 0.045),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Transform.rotate(
            angle: part == 'gpu'
                ? -0.16
                : part == 'ram'
                ? -0.10
                : 0,
            child: _hardwareVisual(part, size: size * 0.82, accent: accent),
          ),
        ],
      ),
    );
  }

  Widget _hardwareVisual(
    String part, {
    required double size,
    required Color accent,
  }) {
    switch (part) {
      case 'cpu':
        return _cpuVisual(size, accent);
      case 'gpu':
        return _gpuVisual(size, accent);
      case 'ram':
        return _ramVisual(size, accent);
      case 'cooler':
        return _coolerVisual(size, accent);
      default:
        return Icon(_hardwareIcon(part), color: accent, size: size * 0.48);
    }
  }

  Widget _cpuVisual(double size, Color accent) {
    final chip = size * 0.46;
    final pin = size * 0.055;
    return SizedBox(
      width: size * 0.72,
      height: size * 0.72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < 5; i++) ...[
            Positioned(
              left: size * 0.08 + i * size * 0.115,
              top: size * 0.06,
              child: _pin(pin, accent),
            ),
            Positioned(
              left: size * 0.08 + i * size * 0.115,
              bottom: size * 0.06,
              child: _pin(pin, accent),
            ),
            Positioned(
              top: size * 0.08 + i * size * 0.115,
              left: size * 0.06,
              child: _pin(pin, accent),
            ),
            Positioned(
              top: size * 0.08 + i * size * 0.115,
              right: size * 0.06,
              child: _pin(pin, accent),
            ),
          ],
          Container(
            width: chip,
            height: chip,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.11),
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.95),
                  accent.withValues(alpha: 0.36),
                ],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            ),
            child: Center(
              child: Container(
                width: chip * 0.48,
                height: chip * 0.48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size * 0.055),
                  color: Colors.black.withValues(alpha: 0.38),
                  border: Border.all(color: Colors.white24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gpuVisual(double size, Color accent) {
    return SizedBox(
      width: size * 0.74,
      height: size * 0.58,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.09),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accent.withValues(alpha: 0.9),
                    const Color(0xFF111827),
                  ],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
              ),
            ),
          ),
          Positioned(
            left: size * 0.10,
            top: size * 0.11,
            child: _fan(size * 0.18, accent),
          ),
          Positioned(
            left: size * 0.33,
            top: size * 0.11,
            child: _fan(size * 0.18, accent),
          ),
          Positioned(
            right: size * 0.06,
            top: size * 0.13,
            bottom: size * 0.13,
            child: Container(
              width: size * 0.055,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          Positioned(
            left: size * 0.12,
            right: size * 0.16,
            bottom: -1,
            child: Container(
              height: size * 0.06,
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ramVisual(double size, Color accent) {
    return SizedBox(
      width: size * 0.72,
      height: size * 0.36,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.08),
                gradient: LinearGradient(
                  colors: [
                    accent.withValues(alpha: 0.92),
                    const Color(0xFF0F172A),
                  ],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
              ),
            ),
          ),
          for (var i = 0; i < 4; i++)
            Positioned(
              left: size * (0.10 + i * 0.14),
              top: size * 0.085,
              child: Container(
                width: size * 0.095,
                height: size * 0.13,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.38),
                  borderRadius: BorderRadius.circular(size * 0.025),
                  border: Border.all(color: Colors.white12),
                ),
              ),
            ),
          Positioned(
            left: size * 0.08,
            right: size * 0.08,
            bottom: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                9,
                (_) => Container(
                  width: size * 0.035,
                  height: size * 0.04,
                  color: Colors.amber,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _coolerVisual(double size, Color accent) {
    return SizedBox(
      width: size * 0.64,
      height: size * 0.64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.56,
            height: size * 0.56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.5),
                  accent.withValues(alpha: 0.55),
                  accent.withValues(alpha: 0.12),
                ],
              ),
              border: Border.all(color: accent.withValues(alpha: 0.7)),
            ),
          ),
          for (var i = 0; i < 4; i++)
            Transform.rotate(
              angle: i * pi / 2,
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: size * 0.13,
                  height: size * 0.27,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: accent.withValues(alpha: 0.55)),
                  ),
                ),
              ),
            ),
          Container(
            width: size * 0.15,
            height: size * 0.15,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent,
              boxShadow: [
                BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pin(double size, Color accent) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _fan(double size, Color accent) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withValues(alpha: 0.36),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Center(
        child: Icon(Icons.blur_on_rounded, color: accent, size: size * 0.72),
      ),
    );
  }

  IconData _hardwareIcon(String part) {
    switch (part) {
      case 'cpu':
        return Icons.developer_board_rounded;
      case 'gpu':
        return Icons.videogame_asset_rounded;
      case 'ram':
        return Icons.memory_rounded;
      case 'cooler':
        return Icons.ac_unit_rounded;
      default:
        return Icons.build_rounded;
    }
  }

  Color _hardwareAccent(String part) {
    switch (part) {
      case 'cpu':
        return const Color(0xFF38BDF8);
      case 'gpu':
        return const Color(0xFFA855F7);
      case 'ram':
        return const Color(0xFF22C55E);
      case 'cooler':
        return const Color(0xFF67E8F9);
      default:
        return Colors.greenAccent;
    }
  }

  String _hardwareBenefit(String part) {
    switch (part) {
      case 'cpu':
        return "PC yükü daha yavaş artar";
      case 'gpu':
        return "Yayın kalitesi ve izleyici etkisi artar";
      case 'ram':
        return "Uzun yayında çökme riski azalır";
      case 'cooler':
        return "Sıcaklık daha yavaş yükselir";
      default:
        return "Yayın performansını artırır";
    }
  }

  String _hardwareRole(String part) {
    switch (part) {
      case 'cpu':
        return "İşlemci yayın sırasında PC yükünü kontrol eder. Zayıf kalırsa yayın uzadıkça sistem çökmeye yaklaşır.";
      case 'gpu':
        return "Ekran kartı yayın kalitesini ve yüksek izleyici baskısını taşır. Güçlü GPU daha stabil yayın sağlar.";
      case 'ram':
        return "RAM uzun yayınlarda sistemi rahatlatır. Düşük RAM, PC yükünün daha hızlı yükselmesine neden olur.";
      case 'cooler':
        return "Soğutucu sıcaklığı kontrol eder. İşlemci veya ekran kartı güçlenirken soğutucu geride kalırsa yayın kapanabilir.";
      default:
        return "Bu parça yayın performansını etkiler.";
    }
  }

  String _hardwareEffectValue(String part, int level) {
    switch (part) {
      case 'cpu':
        return "Yük -%${min(60, level * 2)}";
      case 'gpu':
        return "Kalite +%${min(75, level * 2)}";
      case 'ram':
        return "Stabilite +%${min(70, level * 2)}";
      case 'cooler':
        return "Sıcaklık -%${min(65, level * 2)}";
      default:
        return "+$level";
    }
  }

  List<String> _hardwareWarnings() {
    final cpu = widget.hardwareLevels['cpu'] ?? 1;
    final gpu = widget.hardwareLevels['gpu'] ?? 1;
    final ram = widget.hardwareLevels['ram'] ?? 1;
    final cooler = widget.hardwareLevels['cooler'] ?? 1;
    final highestPower = max(cpu, gpu);
    final warnings = <String>[];

    if (highestPower - cooler >= 4) {
      warnings.add(
        "Soğutucu düşük: İşlemci/ekran kartı seviyen yüksek ama soğutucu geride. Yayında sıcaklık hızlı artar.",
      );
    }
    if (cpu - ram >= 5 || gpu - ram >= 5) {
      warnings.add(
        "RAM düşük: Güçlü parçalar RAM'i zorluyor. Uzun yayınlarda PC yükü daha hızlı yükselir.",
      );
    }
    if (cooler - highestPower >= 8) {
      warnings.add(
        "Soğutucu fazla önde: Şimdilik sorun değil ama para verimini artırmak için işlemci veya ekran kartı yükselt.",
      );
    }
    return warnings;
  }

  List<String> _hardwareWarningsForPart(String part) {
    final warnings = _hardwareWarnings();
    if (part == 'cooler') {
      return warnings.where((warning) => warning.contains("Soğutucu")).toList();
    }
    if (part == 'ram') {
      return warnings.where((warning) => warning.contains("RAM")).toList();
    }
    if (part == 'cpu' || part == 'gpu') {
      return warnings
          .where(
            (warning) =>
                warning.contains("Soğutucu") || warning.contains("RAM"),
          )
          .toList();
    }
    return warnings;
  }

  String _formatNumber(int value) {
    final raw = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      buffer.write(raw[i]);
      final remaining = raw.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }
}
