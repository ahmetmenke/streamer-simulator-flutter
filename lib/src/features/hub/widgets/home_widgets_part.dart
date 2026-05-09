part of '../hub_screen.dart';

extension _AnaEkranHomeWidgets on _AnaEkranState {
  Widget _profileCard(double width, {double? height, bool compact = false}) {
    final tight = width < 124 || (height != null && height < 66);
    final avatarSize = tight
        ? 30.0
        : compact
        ? 38.0
        : 48.0;
    final padding = tight
        ? 7.0
        : compact
        ? 10.0
        : 12.0;
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(padding),
      decoration: _glassPanelDecoration(
        borderRadius: tight
            ? 16
            : compact
            ? 22
            : 26,
        fill: Colors.black.withValues(alpha: 0.48),
      ),
      child: Row(
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF29C6FF),
                  Color(0xFF3B82F6),
                  Color(0xFFA855F7),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.45),
                  blurRadius: tight
                      ? 8
                      : compact
                      ? 12
                      : 18,
                ),
              ],
            ),
            padding: EdgeInsets.all(tight ? 2 : 3),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF111827),
              ),
              child: Center(
                child: Text(
                  secilenAvatar,
                  style: TextStyle(
                    fontSize: tight
                        ? 17
                        : compact
                        ? 22
                        : 28,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: tight
                ? 6
                : compact
                ? 10
                : 12,
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: tight
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  yayinciAdi.isEmpty ? "redhydra" : yayinciAdi,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: tight
                        ? 10
                        : compact
                        ? 12
                        : 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (!tight) ...[
                  SizedBox(height: compact ? 4 : 6),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 8 : 10,
                          vertical: compact ? 3 : 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          seviye.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: compact ? 10 : 12,
                          ),
                        ),
                      ),
                      SizedBox(width: compact ? 6 : 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: _profileProgress(),
                            minHeight: compact ? 6 : 8,
                            backgroundColor: Colors.white10,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF42D6FF),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 3 : 4),
                  Text(
                    "${_formatNumber(takipci)} / ${_formatNumber(seviye * 300 + 300)}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: compact ? 9 : 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 2),
                  Text(
                    "Lv $seviye",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF93C5FD),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _glassPanelDecoration({
    required double borderRadius,
    required Color fill,
    Color border = Colors.white24,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: border, width: 1.6),
      boxShadow:
          shadows ??
          [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
    );
  }

  double _profileProgress() {
    final target = seviye * 300 + 300;
    if (target <= 0) return 0;
    return (takipci / target).clamp(0.0, 1.0);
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

  Widget _hudStatCard(
    IconData icon,
    String value,
    String label,
    Color accent, {
    Key? key,
    VoidCallback? onTap,
    double width = 154,
    bool compact = false,
    Widget? leading,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        key: key,
        width: width,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 14,
          vertical: compact ? 8 : 10,
        ),
        decoration: _glassPanelDecoration(
          borderRadius: compact ? 18 : 22,
          fill: Colors.black.withValues(alpha: 0.54),
          border: accent.withValues(alpha: 0.28),
          shadows: [
            BoxShadow(
              color: accent.withValues(alpha: 0.18),
              blurRadius: compact ? 12 : 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            leading ?? Icon(icon, color: accent, size: compact ? 18 : 24),
            SizedBox(width: compact ? 6 : 8),
            Expanded(
              child: Column(
                mainAxisAlignment: label.isEmpty
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: compact ? 11 : 13,
                    ),
                  ),
                  if (label.isNotEmpty) ...[
                    SizedBox(height: compact ? 1 : 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 9 : 11,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rankingMark({bool compact = false}) {
    final size = compact ? 24.0 : 32.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF38BDF8), Color(0xFF2563EB)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                  blurRadius: compact ? 10 : 14,
                ),
              ],
            ),
          ),
          Positioned(
            bottom: size * 0.22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _rankingBar(size * 0.16, size * 0.26, const Color(0xFFBAE6FD)),
                SizedBox(width: size * 0.05),
                _rankingBar(size * 0.17, size * 0.42, Colors.white),
                SizedBox(width: size * 0.05),
                _rankingBar(size * 0.16, size * 0.32, const Color(0xFF7DD3FC)),
              ],
            ),
          ),
          Positioned(
            top: size * 0.16,
            child: Icon(
              Icons.arrow_upward_rounded,
              color: const Color(0xFFECFEFF),
              size: size * 0.40,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rankingBar(double width, double height, Color color) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _roundTopIcon(
    IconData icon,
    VoidCallback onTap, {
    bool compact = false,
  }) {
    final media = MediaQuery.of(context).size;
    final size = compact
        ? (min(media.width, media.height) * 0.13).clamp(52.0, 62.0)
        : 66.0;
    return AnimatedButton(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0B1220).withValues(alpha: 0.76),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.30),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white.withValues(alpha: 0.86),
          size: size * 0.50,
        ),
      ),
    );
  }

  Widget _homeMenuButton({
    required IconData icon,
    required String label,
    required Color accent,
    required double width,
    required double height,
    required VoidCallback onTap,
    bool compact = false,
    bool badge = false,
    int? badgeCount,
  }) {
    final iconSize = (height * 0.38).clamp(30.0, 46.0);
    final labelSize = (height * 0.17).clamp(12.5, 17.0);
    final radius = (min(width, height) * 0.27).clamp(20.0, 30.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedButton(
          onTap: onTap,
          child: Container(
            width: width,
            height: height,
            padding: EdgeInsets.symmetric(
              horizontal: (width * 0.11).clamp(9.0, 14.0),
              vertical: (height * 0.11).clamp(8.0, 14.0),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.78),
                  accent.withValues(alpha: 0.32),
                  const Color(0xFF07111F).withValues(alpha: 0.72),
                ],
              ),
              border: Border.all(
                color: accent.withValues(alpha: 0.72),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: iconSize),
                    SizedBox(height: (height * 0.08).clamp(6.0, 10.0)),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: labelSize,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (badge)
          Positioned(
            right: -5,
            top: -7,
            child: Container(
              width: compact ? 24 : 30,
              height: compact ? 24 : 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFF3B30),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.redAccent.withValues(alpha: 0.45),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Text(
                (badgeCount ?? _homePreviewSponsorOffers().length)
                    .clamp(1, 9)
                    .toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 11 : 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _homeSponsorPanel({
    required double width,
    required double height,
    bool compact = false,
  }) {
    final activeList = aktifSponsorlar.take(3).toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 24 : 30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: width,
          height: height,
          padding: EdgeInsets.all(compact ? 12 : 16),
          decoration: BoxDecoration(
            color: const Color(0xFF071326).withValues(alpha: 0.84),
            borderRadius: BorderRadius.circular(compact ? 24 : 30),
            border: Border.all(
              color: const Color(0xFF93C5FD).withValues(alpha: 0.38),
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.diamond_rounded,
                    color: const Color(0xFF93C5FD),
                    size: compact ? 20 : 26,
                  ),
                  SizedBox(width: compact ? 8 : 12),
                  Expanded(
                    child: Text(
                      "SPONSOR",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 16 : 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 10 : 16),
              Expanded(
                child: activeList.isEmpty
                    ? _emptyHomeSponsorCard(compact: compact)
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: activeList.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: compact ? 8 : 10),
                        itemBuilder: (context, index) {
                          final sponsor = _decorateSponsor(activeList[index]);
                          return _homeSponsorMiniCard(
                            sponsor,
                            compact: compact,
                            onTap: () => _sponsorDetayiGoster(sponsor),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyHomeSponsorCard({bool compact = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Henüz aktif sponsor yok",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 13 : 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: compact ? 7 : 10),
          Text(
            "Posta kutusunu kontrol et.",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white70,
              fontSize: compact ? 10 : 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _homeSponsorMiniCard(
    Map<String, dynamic> sponsor, {
    required bool compact,
    required VoidCallback onTap,
  }) {
    final accent = sponsor['color'] as Color? ?? const Color(0xFF38BDF8);
    return AnimatedButton(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(compact ? 9 : 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.055),
          borderRadius: BorderRadius.circular(compact ? 14 : 18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 34 : 44,
              height: compact ? 34 : 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(compact ? 10 : 14),
              ),
              child: Text(
                sponsor['logoText']?.toString() ?? 'SP',
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  fontSize: compact ? 13 : 17,
                ),
              ),
            ),
            SizedBox(width: compact ? 9 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sponsor['brand']?.toString() ?? 'Sponsor',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 12 : 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: compact ? 3 : 5),
                  Text(
                    sponsor['duration']?.toString() ?? 'Yeni teklif',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: compact ? 9 : 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _homePreviewSponsorOffers() {
    final activeIds = aktifSponsorlar
        .map((sponsor) => sponsor['id'].toString())
        .toSet();
    return GameBalance.sponsorOffersForFollowers(takipci)
        .where((offer) => !activeIds.contains(offer['id'].toString()))
        .where(
          (offer) =>
              !sponsorOfferHiddenUntil.containsKey(offer['id'].toString()),
        )
        .take(3)
        .toList();
  }

  Widget _startBroadcastButton({bool compact = false}) {
    final media = MediaQuery.of(context).size;
    final shortSide = min(media.width, media.height);
    final iconSize = compact ? (shortSide * 0.078).clamp(30.0, 40.0) : 40.0;
    final fontSize = compact ? (shortSide * 0.047).clamp(18.0, 26.0) : 26.0;
    return AnimatedButton(
      onTap: _startBroadcast,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 18 : 24,
          vertical: compact ? 13 : 18,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(compact ? 28 : 34),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFFF3B8D), Color(0xFFFF7A18)],
          ),
          border: Border.all(color: Colors.white70, width: 2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF5A36).withValues(alpha: 0.5),
              blurRadius: 28,
              spreadRadius: 3,
            ),
            BoxShadow(
              color: const Color(0xFFFF5AD9).withValues(alpha: 0.25),
              blurRadius: 12,
              spreadRadius: 6,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.podcasts_rounded, color: Colors.white, size: iconSize),
            SizedBox(width: compact ? 10 : 16),
            Flexible(
              child: Text(
                "YAYINA BASLA",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _characterSpeechBubble({bool compact = false}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(18 * (1 - value), 12 * (1 - value)),
            child: Transform.scale(
              scale: value,
              alignment: Alignment.topLeft,
              child: child,
            ),
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -10,
            bottom: compact ? 16 : 20,
            child: Transform.rotate(
              angle: 0.78,
              child: Container(
                width: compact ? 18 : 22,
                height: compact ? 18 : 22,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.97),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
          Container(
            constraints: BoxConstraints(maxWidth: compact ? 230 : 310),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 18,
              vertical: compact ? 12 : 16,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.97),
              borderRadius: BorderRadius.circular(compact ? 20 : 26),
              border: Border.all(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.24),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.24),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.18),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: compact ? 20 : 24,
                      height: compact ? 20 : 24,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF38BDF8), Color(0xFFA855F7)],
                        ),
                      ),
                      child: Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: Colors.white,
                        size: compact ? 12 : 14,
                      ),
                    ),
                    SizedBox(width: compact ? 8 : 10),
                    Flexible(
                      child: Text(
                        yayinciAdi.isEmpty
                            ? "REDHYDRA"
                            : yayinciAdi.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF475569),
                          fontSize: compact ? 10 : 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 8 : 10),
                Text(
                  karakterMesaji,
                  maxLines: compact ? 3 : 4,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF1E293B),
                    fontSize: compact ? 13 : 16,
                    fontWeight: FontWeight.w800,
                    height: 1.30,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
